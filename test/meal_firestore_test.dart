import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'package:meal_khata/data/local/hive/hive_service.dart';
import 'package:meal_khata/data/models/group_model.dart';
import 'package:meal_khata/data/models/membership_model.dart';
import 'package:meal_khata/data/models/mess_models.dart';
import 'package:meal_khata/data/models/user_model.dart';
import 'package:meal_khata/data/remote/firebase/firebase_auth_error_mapper.dart';
import 'package:meal_khata/data/repositories/auth_repository.dart';
import 'package:meal_khata/data/repositories/meal_repository.dart';
import 'package:meal_khata/data/repositories/role_repository.dart';
import 'package:meal_khata/features/auth/view_models/auth_view_model.dart';
import 'package:meal_khata/features/mess/meal_entry_screen/controller/meal_entry_screen_controller.dart';
import 'package:meal_khata/features/mess/view_models/mess_view_model.dart';

class InMemoryMealDataSource implements MealDataSource {
  final Map<String, Map<String, MealEntry>> _store =
      <String, Map<String, MealEntry>>{};
  final Map<String, StreamController<List<MealEntry>>> _controllers =
      <String, StreamController<List<MealEntry>>>{};

  bool failNextWrite = false;
  bool failNextStream = false;

  @override
  bool get isAvailable => true;

  StreamController<List<MealEntry>> _controllerFor(String groupId) {
    return _controllers.putIfAbsent(
      groupId,
      () => StreamController<List<MealEntry>>.broadcast(),
    );
  }

  List<MealEntry> snapshotFor(String groupId) {
    return (_store[groupId]?.values.toList() ?? <MealEntry>[])
      ..sort((a, b) => a.recordId.compareTo(b.recordId));
  }

  void seed(String groupId, List<MealEntry> entries) {
    final map = _store.putIfAbsent(groupId, () => <String, MealEntry>{});
    for (final entry in entries) {
      map[entry.recordId] = entry;
    }
    _emit(groupId);
  }

  void _emit(String groupId) {
    final controller = _controllers[groupId];
    if (controller != null && !controller.isClosed) {
      controller.add(snapshotFor(groupId));
    }
  }

  @override
  Stream<List<MealEntry>> watchGroupMeals(String groupId) {
    if (failNextStream) {
      failNextStream = false;
      return Stream<List<MealEntry>>.error(Exception('network-request-failed'));
    }
    late final StreamController<List<MealEntry>> out;
    StreamSubscription<List<MealEntry>>? sub;
    out = StreamController<List<MealEntry>>(
      onListen: () {
        out.add(snapshotFor(groupId));
        sub = _controllerFor(groupId).stream.listen(
          out.add,
          onError: out.addError,
        );
      },
      onCancel: () => sub?.cancel(),
    );
    return out.stream;
  }

  @override
  Stream<List<MealEntry>> watchMonthMeals(String groupId, String monthKey) {
    return watchGroupMeals(groupId).map(
      (entries) => entries.where((e) => e.monthKey == monthKey).toList(),
    );
  }

  @override
  Stream<List<MealEntry>> watchDailyMeals(String groupId, String date) {
    return watchGroupMeals(groupId).map(
      (entries) => entries.where((e) => e.date == date).toList(),
    );
  }

  @override
  Stream<List<MealEntry>> watchMemberMeals(
    String groupId,
    String memberId, {
    String? monthKey,
  }) {
    return watchGroupMeals(groupId).map(
      (entries) => entries
          .where(
            (e) =>
                e.memberId == memberId &&
                (monthKey == null || e.monthKey == monthKey),
          )
          .toList(),
    );
  }

  @override
  Future<void> upsertMeal({
    required String groupId,
    required String recordedByUid,
    required MealEntry entry,
    required DateTime now,
  }) async {
    if (failNextWrite) {
      failNextWrite = false;
      throw Exception('unavailable');
    }
    final map = _store.putIfAbsent(groupId, () => <String, MealEntry>{});
    map[entry.recordId] = entry.copyWith(
      id: entry.recordId,
      groupId: groupId,
      recordedBy: recordedByUid,
      updatedAt: now,
    );
    _emit(groupId);
  }

  @override
  Future<void> deleteMeal({
    required String groupId,
    required String recordId,
  }) async {
    if (failNextWrite) {
      failNextWrite = false;
      throw Exception('unavailable');
    }
    _store[groupId]?.remove(recordId);
    _emit(groupId);
  }

  @override
  Future<void> commitDayMeals({
    required String groupId,
    required String recordedByUid,
    required List<MealEntry> upserts,
    required List<String> deleteIds,
    required DateTime now,
  }) async {
    if (failNextWrite) {
      failNextWrite = false;
      throw Exception('unavailable');
    }
    final map = _store.putIfAbsent(groupId, () => <String, MealEntry>{});
    for (final entry in upserts) {
      map[entry.recordId] = entry.copyWith(
        id: entry.recordId,
        groupId: groupId,
        recordedBy: recordedByUid,
        updatedAt: now,
      );
    }
    for (final id in deleteIds) {
      map.remove(id);
    }
    _emit(groupId);
  }

  Future<void> dispose() async {
    for (final controller in _controllers.values) {
      await controller.close();
    }
    _controllers.clear();
  }
}

void main() {
  late Directory tempDir;

  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    tempDir = await Directory.systemTemp.createTemp('meal_khata_step7_');
    Hive.init(tempDir.path);
    await HiveService.instance.init();
  });

  tearDownAll(() async {
    await Hive.close();
    if (tempDir.existsSync()) {
      await tempDir.delete(recursive: true);
    }
  });

  setUp(() {
    Get.testMode = true;
    Get.reset();
    HiveService.instance.rawMembers = <Member>[];
    HiveService.instance.rawMeals = <MealEntry>[];
    HiveService.instance.rawExpenses = <Expense>[];
    HiveService.instance.rawPayments = <Payment>[];
  });

  group('MealEntry Firestore serialization', () {
    test(
      'serializes and deserializes Firestore fields and preserves backward compatibility',
      () {
        final created = DateTime(2026, 12, 1, 8, 30);
        final updated = DateTime(2026, 12, 1, 12, 0);
        final entry = MealEntry(
          memberId: 'm1',
          date: '2026-12-01',
          meals: 2.5,
          createdAt: created,
          updatedAt: updated,
        );

        expect(entry.recordId, '2026-12-01_m1');
        expect(entry.monthKey, '2026-12');

        final map = entry.toFirestore(
          groupId: 'grp-1',
          recordedBy: 'mgr-1',
          now: updated,
        );
        expect(map['groupId'], 'grp-1');
        expect(map['userId'], 'm1');
        expect(map['date'], '2026-12-01');
        expect(map['monthKey'], '2026-12');
        expect(map['meals'], 2.5);
        expect(map['recordedBy'], 'mgr-1');

        final restored = MealEntry.fromJson(map);
        expect(restored.id, '2026-12-01_m1');
        expect(restored.groupId, 'grp-1');
        expect(restored.memberId, 'm1');
        expect(restored.date, '2026-12-01');
        expect(restored.meals, 2.5);
        expect(restored.recordedBy, 'mgr-1');
        expect(restored.createdAt, created);
        expect(restored.updatedAt, updated);

        // Backward-compatible local Hive JSON shape remains intact.
        final json = entry.toJson();
        expect(json, <String, dynamic>{
          'memberId': 'm1',
          'date': '2026-12-01',
          'meals': 2.5,
        });
      },
    );
  });

  group('MealRepository CRUD, streams, RBAC & error handling', () {
    late InMemoryMealDataSource dataSource;
    late MealRepository repository;

    setUp(() {
      dataSource = InMemoryMealDataSource();
      repository = MealRepository(dataSource: dataSource);
    });

    tearDown(() async {
      await dataSource.dispose();
    });

    test(
      'Manager can upsert, batch-save, edit (preserving createdAt), and delete meals',
      () async {
        await repository.upsertMeal(
          groupId: 'grp-1',
          recordedByUid: 'mgr-1',
          isAuthorizedManager: true,
          entry: const MealEntry(
            memberId: 'm1',
            date: '2026-12-10',
            meals: 2.0,
          ),
        );

        final afterInsert = dataSource.snapshotFor('grp-1');
        expect(afterInsert.length, 1);
        expect(afterInsert.first.recordId, '2026-12-10_m1');
        expect(afterInsert.first.meals, 2.0);
        final originalCreatedAt = afterInsert.first.createdAt;
        expect(originalCreatedAt, isNotNull);

        // Batch save edits m1, adds m2, and preserves createdAt for m1.
        await repository.saveDayMeals(
          groupId: 'grp-1',
          recordedByUid: 'mgr-1',
          isAuthorizedManager: true,
          date: '2026-12-10',
          mealsMap: {'m1': 3.5, 'm2': 1.5},
          existingDayMeals: afterInsert,
        );

        final afterBatch = dataSource.snapshotFor('grp-1');
        expect(afterBatch.length, 2);
        final editedM1 = afterBatch.firstWhere((e) => e.memberId == 'm1');
        expect(editedM1.meals, 3.5);
        expect(editedM1.createdAt, originalCreatedAt);

        // Setting m1 to 0 removes it from Firestore.
        await repository.saveDayMeals(
          groupId: 'grp-1',
          recordedByUid: 'mgr-1',
          isAuthorizedManager: true,
          date: '2026-12-10',
          mealsMap: {'m1': 0.0, 'm2': 1.5},
          existingDayMeals: afterBatch,
        );
        final afterZero = dataSource.snapshotFor('grp-1');
        expect(afterZero.map((e) => e.memberId).toList(), ['m2']);

        // Explicit delete removes remaining record.
        await repository.deleteMeal(
          groupId: 'grp-1',
          recordedByUid: 'mgr-1',
          isAuthorizedManager: true,
          date: '2026-12-10',
          memberId: 'm2',
        );
        expect(dataSource.snapshotFor('grp-1'), isEmpty);
      },
    );

    test(
      'Member (non-Manager) is blocked from add, edit, batch-save, and delete',
      () async {
        await expectLater(
          repository.upsertMeal(
            groupId: 'grp-1',
            recordedByUid: 'mem-1',
            isAuthorizedManager: false,
            entry: const MealEntry(
              memberId: 'mem-1',
              date: '2026-12-10',
              meals: 2,
            ),
          ),
          throwsA(isA<RoleAuthorizationException>()),
        );

        await expectLater(
          repository.saveDayMeals(
            groupId: 'grp-1',
            recordedByUid: 'mem-1',
            isAuthorizedManager: false,
            date: '2026-12-10',
            mealsMap: {'mem-1': 2},
          ),
          throwsA(isA<RoleAuthorizationException>()),
        );

        await expectLater(
          repository.deleteMeal(
            groupId: 'grp-1',
            recordedByUid: 'mem-1',
            isAuthorizedManager: false,
            date: '2026-12-10',
            memberId: 'mem-1',
          ),
          throwsA(isA<RoleAuthorizationException>()),
        );

        expect(dataSource.snapshotFor('grp-1'), isEmpty);
      },
    );

    test(
      'Streams isolate groups and filter by month, day, and member',
      () async {
        dataSource.seed('grp-a', const [
          MealEntry(memberId: 'm1', date: '2026-11-30', meals: 1.0),
          MealEntry(memberId: 'm1', date: '2026-12-01', meals: 2.0),
          MealEntry(memberId: 'm2', date: '2026-12-01', meals: 3.0),
        ]);
        dataSource.seed('grp-b', const [
          MealEntry(memberId: 'm9', date: '2026-12-01', meals: 5.0),
        ]);

        final groupAMonth = await repository
            .watchMonthMeals(groupId: 'grp-a', monthKey: '2026-12')
            .first;
        expect(groupAMonth.length, 2);
        expect(groupAMonth.every((e) => e.memberId != 'm9'), isTrue);

        final groupADay = await repository
            .watchDailyMeals(groupId: 'grp-a', date: '2026-12-01')
            .first;
        expect(groupADay.length, 2);

        final member1Dec = await repository
            .watchMemberMeals(
              groupId: 'grp-a',
              memberId: 'm1',
              monthKey: '2026-12',
            )
            .first;
        expect(member1Dec.length, 1);
        expect(member1Dec.first.meals, 2.0);
      },
    );

    test(
      'Network failure during write throws AppAuthException without silent loss',
      () async {
        dataSource.failNextWrite = true;
        await expectLater(
          repository.saveDayMeals(
            groupId: 'grp-1',
            recordedByUid: 'mgr-1',
            isAuthorizedManager: true,
            date: '2026-12-10',
            mealsMap: {'m1': 2.0},
          ),
          throwsA(isA<AppAuthException>()),
        );
        expect(dataSource.snapshotFor('grp-1'), isEmpty);
      },
    );
  });

  group('MessViewModel & MealEntryScreenController Firestore integration', () {
    late InMemoryMealDataSource mealDataSource;
    late AuthViewModel authVm;
    late MessViewModel messVm;

    setUp(() {
      mealDataSource = InMemoryMealDataSource();
      authVm = Get.put(AuthViewModel(repository: AuthRepository()));
      messVm = Get.put(
        MessViewModel(
          mealRepository: MealRepository(dataSource: mealDataSource),
        ),
      );
    });

    tearDown(() async {
      Get.reset();
      await mealDataSource.dispose();
    });

    void signInAs({
      required String uid,
      required MemberRole role,
      required String groupId,
    }) {
      final now = DateTime(2026, 12, 1);
      authVm.currentUser.value = AuthSessionUser(
        uid: uid,
        email: '$uid@example.com',
        displayName: uid,
      );
      authVm.userProfile.value = UserModel(
        uid: uid,
        displayName: uid,
        email: '$uid@example.com',
        role: role,
        activeGroupId: groupId,
        createdAt: now,
        updatedAt: now,
      );
      authVm.activeMembership.value = MembershipModel(
        id: uid,
        userId: uid,
        groupId: groupId,
        displayName: uid,
        role: role,
        status: MembershipStatus.active,
        joinedAt: now,
        updatedAt: now,
      );
      authVm.activeGroup.value = GroupModel(
        id: groupId,
        name: 'Mess Alpha',
        managerUid: 'mgr-1',
        createdBy: 'mgr-1',
        status: GroupStatus.active,
        createdAt: now,
        updatedAt: now,
      );
    }

    test(
      'Real-time stream syncs MessViewModel, calculations, and MealEntryScreenController without mutating Hive backup',
      () async {
        // Seed Hive backup with an old record to prove Firestore does not overwrite Hive.
        HiveService.instance.rawMeals = const [
          MealEntry(memberId: 'm1', date: '2026-12-01', meals: 9.0),
        ];
        messVm.members.assignAll(const [
          Member(id: 'm1', name: 'Alice'),
          Member(id: 'm2', name: 'Bob'),
        ]);
        messVm.setMonth('2026-12');
        messVm.expenses.assignAll(const [
          Expense(
            id: 'e1',
            date: '2026-12-02',
            category: 'Bazaar',
            amount: 500.0,
            note: 'Groceries',
          ),
        ]);

        signInAs(uid: 'mgr-1', role: MemberRole.manager, groupId: 'grp-1');
        await Future<void>.microtask(() {});

        expect(messVm.isUsingFirestoreMeals, isTrue);
        expect(messVm.activeMealsSource, 'Firestore');

        final controller = Get.put(MealEntryScreenController());
        controller.selectedDate.value = DateTime(2026, 12, 15);
        final m1Text = controller.controllerFor('m1');
        final m2Text = controller.controllerFor('m2');

        // Remote push from another device updates ViewModel + mealRate + TextEditingController.
        mealDataSource.seed('grp-1', const [
          MealEntry(memberId: 'm1', date: '2026-12-15', meals: 2.0),
          MealEntry(memberId: 'm2', date: '2026-12-15', meals: 3.0),
        ]);
        await Future<void>.delayed(Duration.zero);

        expect(messVm.totalMeals, 5.0);
        expect(messVm.mealRate, 100.0);
        expect(m1Text.text, '2');
        expect(m2Text.text, '3');

        // Manager edits via MealEntryScreenController and saves to Firestore.
        controller.increment('m1', 0.5);
        await controller.saveMeals();
        await Future<void>.delayed(Duration.zero);

        expect(messVm.getMeal('m1', '2026-12-15'), 2.5);
        expect(
          mealDataSource
              .snapshotFor('grp-1')
              .firstWhere((e) => e.memberId == 'm1')
              .meals,
          2.5,
        );

        // Original Hive backup remains completely untouched.
        expect(HiveService.instance.rawMeals.length, 1);
        expect(HiveService.instance.rawMeals.first.meals, 9.0);
      },
    );

    test(
      'Stream error surfaces mealsError and retryMealSync recovers cleanly',
      () async {
        mealDataSource.failNextStream = true;
        signInAs(uid: 'mgr-1', role: MemberRole.manager, groupId: 'grp-err');
        await Future<void>.microtask(() {});

        expect(messVm.mealsError.value, isNotNull);
        expect(messVm.isMealsLoading.value, isFalse);

        mealDataSource.seed('grp-err', const [
          MealEntry(memberId: 'm1', date: '2026-12-20', meals: 2.0),
        ]);
        messVm.retryMealSync();
        await Future<void>.microtask(() {});

        expect(messVm.mealsError.value, isNull);
        expect(messVm.mealEntries.length, 1);
        expect(messVm.mealEntries.first.meals, 2.0);
      },
    );

    test(
      'Member can view synced meals but cannot modify or save via controller',
      () async {
        mealDataSource.seed('grp-1', const [
          MealEntry(memberId: 'm1', date: '2026-12-15', meals: 2.0),
        ]);
        messVm.members.assignAll(const [Member(id: 'm1', name: 'Alice')]);

        signInAs(uid: 'mem-1', role: MemberRole.member, groupId: 'grp-1');
        await Future<void>.microtask(() {});

        final controller = Get.put(MealEntryScreenController());
        controller.selectedDate.value = DateTime(2026, 12, 15);
        final m1Text = controller.controllerFor('m1');
        expect(m1Text.text, '2');
        expect(controller.canManageMeals, isFalse);

        controller.increment('m1', 1.0);
        expect(m1Text.text, '2');

        m1Text.text = '9';
        await controller.saveMeals();
        await Future<void>.microtask(() {});

        expect(mealDataSource.snapshotFor('grp-1').first.meals, 2.0);
      },
    );
  });
}
