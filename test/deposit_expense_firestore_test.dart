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
import 'package:meal_khata/data/repositories/deposit_repository.dart';
import 'package:meal_khata/data/repositories/expense_repository.dart';
import 'package:meal_khata/data/repositories/role_repository.dart';
import 'package:meal_khata/features/auth/view_models/auth_view_model.dart';
import 'package:meal_khata/features/mess/expense_screen/controller/expense_screen_controller.dart';
import 'package:meal_khata/features/mess/payment_screen/controller/payment_screen_controller.dart';
import 'package:meal_khata/features/mess/view_models/mess_view_model.dart';

class InMemoryDepositDataSource implements DepositDataSource {
  final Map<String, Map<String, Payment>> _store =
      <String, Map<String, Payment>>{};
  final Map<String, StreamController<List<Payment>>> _controllers =
      <String, StreamController<List<Payment>>>{};

  int _idCounter = 0;
  bool failNextWrite = false;
  bool failNextStream = false;

  @override
  bool get isAvailable => true;

  @override
  String generateDepositId(String groupId) => 'dep_${++_idCounter}';

  StreamController<List<Payment>> _controllerFor(String groupId) {
    return _controllers.putIfAbsent(
      groupId,
      () => StreamController<List<Payment>>.broadcast(),
    );
  }

  List<Payment> snapshotFor(String groupId) {
    return (_store[groupId]?.values.toList() ?? <Payment>[])
      ..sort((a, b) => a.id.compareTo(b.id));
  }

  void seed(String groupId, List<Payment> items) {
    final map = _store.putIfAbsent(groupId, () => <String, Payment>{});
    for (final item in items) {
      map[item.id] = item;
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
  Stream<List<Payment>> watchGroupDeposits(String groupId) {
    if (failNextStream) {
      failNextStream = false;
      return Stream<List<Payment>>.error(Exception('network-request-failed'));
    }
    late final StreamController<List<Payment>> out;
    StreamSubscription<List<Payment>>? sub;
    out = StreamController<List<Payment>>(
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
  Stream<List<Payment>> watchMonthDeposits(String groupId, String monthKey) {
    return watchGroupDeposits(groupId).map(
      (items) => items.where((p) => p.month == monthKey).toList(),
    );
  }

  @override
  Stream<List<Payment>> watchMemberDeposits(
    String groupId,
    String memberId, {
    String? monthKey,
  }) {
    return watchGroupDeposits(groupId).map(
      (items) => items
          .where(
            (p) =>
                p.memberId == memberId &&
                (monthKey == null || p.month == monthKey),
          )
          .toList(),
    );
  }

  @override
  Stream<List<Payment>> watchDailyDeposits(String groupId, String dateKey) {
    return watchGroupDeposits(groupId).map(
      (items) => items.where((p) => p.dateKey == dateKey).toList(),
    );
  }

  @override
  Future<void> upsertDeposit({
    required String groupId,
    required String recordedByUid,
    required Payment payment,
    required DateTime now,
  }) async {
    if (failNextWrite) {
      failNextWrite = false;
      throw Exception('unavailable');
    }
    final map = _store.putIfAbsent(groupId, () => <String, Payment>{});
    map[payment.id] = payment.copyWith(
      groupId: groupId,
      recordedBy: recordedByUid,
      createdAt: payment.createdAt ?? now,
      updatedAt: now,
    );
    _emit(groupId);
  }

  @override
  Future<void> deleteDeposit({
    required String groupId,
    required String depositId,
  }) async {
    if (failNextWrite) {
      failNextWrite = false;
      throw Exception('unavailable');
    }
    _store[groupId]?.remove(depositId);
    _emit(groupId);
  }

  Future<void> dispose() async {
    for (final c in _controllers.values) {
      await c.close();
    }
    _controllers.clear();
  }
}

class InMemoryExpenseDataSource implements ExpenseDataSource {
  final Map<String, Map<String, Expense>> _store =
      <String, Map<String, Expense>>{};
  final Map<String, StreamController<List<Expense>>> _controllers =
      <String, StreamController<List<Expense>>>{};

  int _idCounter = 0;
  bool failNextWrite = false;
  bool failNextStream = false;

  @override
  bool get isAvailable => true;

  @override
  String generateExpenseId(String groupId) => 'exp_${++_idCounter}';

  StreamController<List<Expense>> _controllerFor(String groupId) {
    return _controllers.putIfAbsent(
      groupId,
      () => StreamController<List<Expense>>.broadcast(),
    );
  }

  List<Expense> snapshotFor(String groupId) {
    return (_store[groupId]?.values.toList() ?? <Expense>[])
      ..sort((a, b) => a.id.compareTo(b.id));
  }

  void seed(String groupId, List<Expense> items) {
    final map = _store.putIfAbsent(groupId, () => <String, Expense>{});
    for (final item in items) {
      map[item.id] = item;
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
  Stream<List<Expense>> watchGroupExpenses(String groupId) {
    if (failNextStream) {
      failNextStream = false;
      return Stream<List<Expense>>.error(Exception('network-request-failed'));
    }
    late final StreamController<List<Expense>> out;
    StreamSubscription<List<Expense>>? sub;
    out = StreamController<List<Expense>>(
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
  Stream<List<Expense>> watchMonthExpenses(String groupId, String monthKey) {
    return watchGroupExpenses(groupId).map(
      (items) => items.where((e) => e.monthKey == monthKey).toList(),
    );
  }

  @override
  Stream<List<Expense>> watchDailyExpenses(String groupId, String date) {
    return watchGroupExpenses(groupId).map(
      (items) => items.where((e) => e.date == date).toList(),
    );
  }

  @override
  Future<void> upsertExpense({
    required String groupId,
    required String recordedByUid,
    required Expense expense,
    required DateTime now,
  }) async {
    if (failNextWrite) {
      failNextWrite = false;
      throw Exception('unavailable');
    }
    final map = _store.putIfAbsent(groupId, () => <String, Expense>{});
    map[expense.id] = expense.copyWith(
      groupId: groupId,
      recordedBy: recordedByUid,
      createdAt: expense.createdAt ?? now,
      updatedAt: now,
    );
    _emit(groupId);
  }

  @override
  Future<void> deleteExpense({
    required String groupId,
    required String expenseId,
  }) async {
    if (failNextWrite) {
      failNextWrite = false;
      throw Exception('unavailable');
    }
    _store[groupId]?.remove(expenseId);
    _emit(groupId);
  }

  Future<void> dispose() async {
    for (final c in _controllers.values) {
      await c.close();
    }
    _controllers.clear();
  }
}

void main() {
  late Directory tempDir;

  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    tempDir = await Directory.systemTemp.createTemp('meal_khata_step8_');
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

  group('Payment & Expense Firestore serialization', () {
    test('Payment handles both Firestore doc IDs and legacy numeric Hive IDs safely', () {
      final depositDate = DateTime(2026, 12, 5, 10, 15);
      final payment = Payment(
        id: 'dep_firestore_abc',
        memberId: 'm1',
        month: '2026-12',
        amount: 1500.5,
        note: 'Cash deposit',
        depositDate: depositDate,
        createdAt: depositDate,
      );

      expect(payment.date, depositDate);
      expect(payment.dateKey, '2026-12-05');

      final map = payment.toFirestore(
        groupId: 'grp-1',
        recordedBy: 'mgr-1',
        now: depositDate,
      );
      expect(map['groupId'], 'grp-1');
      expect(map['userId'], 'm1');
      expect(map['monthKey'], '2026-12');
      expect(map['amount'], 1500.5);
      expect(map['recordedBy'], 'mgr-1');

      final restored = Payment.fromJson(map);
      expect(restored.id, 'dep_firestore_abc');
      expect(restored.memberId, 'm1');
      expect(restored.month, '2026-12');
      expect(restored.amount, 1500.5);
      expect(restored.date, depositDate);

      // Legacy numeric ID still derives DateTime without depositDate.
      final legacyMillis = DateTime(2026, 12, 2, 9, 0).millisecondsSinceEpoch;
      final legacy = Payment(
        id: legacyMillis.toString(),
        memberId: 'm1',
        month: '2026-12',
        amount: 500,
      );
      expect(legacy.date.millisecondsSinceEpoch, legacyMillis);
    });

    test('Expense serializes Firestore fields and keeps Hive JSON shape intact', () {
      final created = DateTime(2026, 12, 3, 14, 0);
      final expense = Expense(
        id: 'exp_1',
        date: '2026-12-03',
        amount: 845.75,
        category: 'Bazaar',
        memberId: 'm1',
        note: 'Vegetables',
        createdAt: created,
      );
      expect(expense.monthKey, '2026-12');

      final map = expense.toFirestore(
        groupId: 'grp-1',
        recordedBy: 'mgr-1',
        now: created,
      );
      expect(map['groupId'], 'grp-1');
      expect(map['paidByUserId'], 'm1');
      expect(map['monthKey'], '2026-12');
      expect(map['amount'], 845.75);

      final restored = Expense.fromJson(map);
      expect(restored.id, 'exp_1');
      expect(restored.memberId, 'm1');
      expect(restored.category, 'Bazaar');
      expect(restored.amount, 845.75);

      expect(expense.toJson(), <String, dynamic>{
        'id': 'exp_1',
        'date': '2026-12-03',
        'amount': 845.75,
        'category': 'Bazaar',
        'memberId': 'm1',
        'note': 'Vegetables',
      });
    });
  });

  group('DepositRepository CRUD, precision, streams, RBAC & errors', () {
    late InMemoryDepositDataSource dataSource;
    late DepositRepository repository;

    setUp(() {
      dataSource = InMemoryDepositDataSource();
      repository = DepositRepository(dataSource: dataSource);
    });

    tearDown(() async => dataSource.dispose());

    test('Manager can add, edit (preserving id & createdAt), normalize precision, and delete', () async {
      final created = await repository.addDeposit(
        groupId: 'grp-1',
        recordedByUid: 'mgr-1',
        isAuthorizedManager: true,
        payment: Payment(
          id: '',
          memberId: 'm1',
          month: '2026-12',
          amount: 1234.567,
          note: 'First',
          depositDate: DateTime(2026, 12, 10),
        ),
      );

      expect(created.id, 'dep_1');
      expect(created.amount, 1234.57);
      final storedAfterAdd = dataSource.snapshotFor('grp-1');
      expect(storedAfterAdd.length, 1);
      final originalCreatedAt = storedAfterAdd.first.createdAt;

      await repository.updateDeposit(
        groupId: 'grp-1',
        recordedByUid: 'mgr-1',
        isAuthorizedManager: true,
        updated: created.copyWith(amount: 1500.124, note: 'Updated'),
        existing: storedAfterAdd.first,
      );

      final storedAfterEdit = dataSource.snapshotFor('grp-1');
      expect(storedAfterEdit.length, 1); // No duplicate created
      expect(storedAfterEdit.first.id, 'dep_1');
      expect(storedAfterEdit.first.amount, 1500.12);
      expect(storedAfterEdit.first.note, 'Updated');
      expect(storedAfterEdit.first.createdAt, originalCreatedAt);

      await repository.deleteDeposit(
        groupId: 'grp-1',
        recordedByUid: 'mgr-1',
        isAuthorizedManager: true,
        depositId: 'dep_1',
      );
      expect(dataSource.snapshotFor('grp-1'), isEmpty);
    });

    test('Rejects invalid amounts, unauthorized Member writes, and surfaces network failures', () async {
      await expectLater(
        repository.addDeposit(
          groupId: 'grp-1',
          recordedByUid: 'mgr-1',
          isAuthorizedManager: true,
          payment: const Payment(
            id: 'p1',
            memberId: 'm1',
            month: '2026-12',
            amount: 0,
          ),
        ),
        throwsA(isA<RoleAuthorizationException>()),
      );

      await expectLater(
        repository.addDeposit(
          groupId: 'grp-1',
          recordedByUid: 'mem-1',
          isAuthorizedManager: false,
          payment: const Payment(
            id: 'p1',
            memberId: 'mem-1',
            month: '2026-12',
            amount: 500,
          ),
        ),
        throwsA(isA<RoleAuthorizationException>()),
      );

      dataSource.failNextWrite = true;
      await expectLater(
        repository.addDeposit(
          groupId: 'grp-1',
          recordedByUid: 'mgr-1',
          isAuthorizedManager: true,
          payment: const Payment(
            id: 'p1',
            memberId: 'm1',
            month: '2026-12',
            amount: 500,
          ),
        ),
        throwsA(isA<AppAuthException>()),
      );
    });

    test('Streams isolate groups and filter by month, member, and day', () async {
      dataSource.seed('grp-a', [
        Payment(
          id: 'p1',
          memberId: 'm1',
          month: '2026-12',
          amount: 500,
          depositDate: DateTime(2026, 12, 10),
        ),
        Payment(
          id: 'p2',
          memberId: 'm2',
          month: '2026-12',
          amount: 700,
          depositDate: DateTime(2026, 12, 11),
        ),
      ]);
      dataSource.seed('grp-b', [
        Payment(
          id: 'p9',
          memberId: 'm9',
          month: '2026-12',
          amount: 999,
          depositDate: DateTime(2026, 12, 10),
        ),
      ]);

      final monthItems = await repository
          .watchMonthDeposits(groupId: 'grp-a', monthKey: '2026-12')
          .first;
      expect(monthItems.length, 2);
      expect(monthItems.every((p) => p.memberId != 'm9'), isTrue);

      final memberItems = await repository
          .watchMemberDeposits(
            groupId: 'grp-a',
            memberId: 'm1',
            monthKey: '2026-12',
          )
          .first;
      expect(memberItems.length, 1);

      final dailyItems = await repository
          .watchDailyDeposits(groupId: 'grp-a', dateKey: '2026-12-10')
          .first;
      expect(dailyItems.map((p) => p.id).toList(), ['p1']);
    });
  });

  group('ExpenseRepository CRUD, precision, streams, RBAC & errors', () {
    late InMemoryExpenseDataSource dataSource;
    late ExpenseRepository repository;

    setUp(() {
      dataSource = InMemoryExpenseDataSource();
      repository = ExpenseRepository(dataSource: dataSource);
    });

    tearDown(() async => dataSource.dispose());

    test('Manager can add, edit (preserving id & createdAt), normalize precision, and delete', () async {
      final created = await repository.addExpense(
        groupId: 'grp-1',
        recordedByUid: 'mgr-1',
        isAuthorizedManager: true,
        expense: const Expense(
          id: '',
          date: '2026-12-08',
          amount: 450.256,
          category: 'Bazaar',
          memberId: 'm1',
        ),
      );

      expect(created.id, 'exp_1');
      expect(created.amount, 450.26);
      final afterAdd = dataSource.snapshotFor('grp-1');
      expect(afterAdd.length, 1);
      final originalCreatedAt = afterAdd.first.createdAt;

      await repository.updateExpense(
        groupId: 'grp-1',
        recordedByUid: 'mgr-1',
        isAuthorizedManager: true,
        updated: created.copyWith(amount: 500.0, category: 'Gas'),
        existing: afterAdd.first,
      );

      final afterEdit = dataSource.snapshotFor('grp-1');
      expect(afterEdit.length, 1);
      expect(afterEdit.first.category, 'Gas');
      expect(afterEdit.first.amount, 500.0);
      expect(afterEdit.first.createdAt, originalCreatedAt);

      await repository.deleteExpense(
        groupId: 'grp-1',
        recordedByUid: 'mgr-1',
        isAuthorizedManager: true,
        expenseId: 'exp_1',
      );
      expect(dataSource.snapshotFor('grp-1'), isEmpty);
    });

    test('Rejects unauthorized Member writes, invalid expenses, and surfaces network failures', () async {
      await expectLater(
        repository.addExpense(
          groupId: 'grp-1',
          recordedByUid: 'mem-1',
          isAuthorizedManager: false,
          expense: const Expense(
            id: 'e1',
            date: '2026-12-08',
            amount: 200,
            category: 'Bazaar',
          ),
        ),
        throwsA(isA<RoleAuthorizationException>()),
      );

      await expectLater(
        repository.addExpense(
          groupId: 'grp-1',
          recordedByUid: 'mgr-1',
          isAuthorizedManager: true,
          expense: const Expense(
            id: 'e1',
            date: '2026-12-08',
            amount: -10,
            category: 'Bazaar',
          ),
        ),
        throwsA(isA<RoleAuthorizationException>()),
      );

      dataSource.failNextWrite = true;
      await expectLater(
        repository.addExpense(
          groupId: 'grp-1',
          recordedByUid: 'mgr-1',
          isAuthorizedManager: true,
          expense: const Expense(
            id: 'e1',
            date: '2026-12-08',
            amount: 200,
            category: 'Bazaar',
          ),
        ),
        throwsA(isA<AppAuthException>()),
      );
    });
  });

  group('MessViewModel & Financial Controllers Firestore integration', () {
    late InMemoryDepositDataSource depositDataSource;
    late InMemoryExpenseDataSource expenseDataSource;
    late AuthViewModel authVm;
    late MessViewModel messVm;

    setUp(() {
      depositDataSource = InMemoryDepositDataSource();
      expenseDataSource = InMemoryExpenseDataSource();
      authVm = Get.put(AuthViewModel(repository: AuthRepository()));
      messVm = Get.put(
        MessViewModel(
          depositRepository: DepositRepository(dataSource: depositDataSource),
          expenseRepository: ExpenseRepository(dataSource: expenseDataSource),
        ),
      );
    });

    tearDown(() async {
      Get.reset();
      await depositDataSource.dispose();
      await expenseDataSource.dispose();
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

    test('Real-time deposit & expense streams update balances without mutating Hive backups', () async {
      HiveService.instance.rawPayments = const [
        Payment(id: '1700000000000', memberId: 'm1', month: '2026-12', amount: 9999),
      ];
      HiveService.instance.rawExpenses = const [
        Expense(id: 'hive_exp', date: '2026-12-01', amount: 8888, category: 'Old'),
      ];

      messVm.members.assignAll(const [Member(id: 'm1', name: 'Alice')]);
      messVm.mealEntries.assignAll(const [
        MealEntry(memberId: 'm1', date: '2026-12-10', meals: 10),
      ]);
      messVm.setMonth('2026-12');

      signInAs(uid: 'mgr-1', role: MemberRole.manager, groupId: 'grp-1');
      await Future<void>.delayed(Duration.zero);

      expect(messVm.isUsingFirestoreDeposits, isTrue);
      expect(messVm.isUsingFirestoreExpenses, isTrue);

      final payCtrl = Get.put(PaymentScreenController());
      final expCtrl = Get.put(ExpenseScreenController());

      // Manager adds expense and deposit via controllers.
      final expSaved = await expCtrl.saveExpense(
        const Expense(
          id: 'e1',
          date: '2026-12-10',
          amount: 1000,
          category: 'Bazaar',
          memberId: 'm1',
        ),
        isUpdate: false,
      );
      expect(expSaved, isTrue);

      final paySaved = await payCtrl.addPayment(
        Payment(
          id: 'p1',
          memberId: 'm1',
          month: '2026-12',
          amount: 600,
          depositDate: DateTime(2026, 12, 10),
        ),
      );
      expect(paySaved, isTrue);
      await Future<void>.delayed(Duration.zero);

      expect(messVm.totalExpenses, 1000.0);
      expect(messVm.totalPaid, 600.0);
      expect(messVm.memberBalance('m1'), 400.0);

      // Manager edits deposit.
      final payUpdated = await payCtrl.updatePayment(
        Payment(
          id: 'p1',
          memberId: 'm1',
          month: '2026-12',
          amount: 800,
          note: 'Adjusted',
          depositDate: DateTime(2026, 12, 10),
        ),
      );
      expect(payUpdated, isTrue);
      await Future<void>.delayed(Duration.zero);
      expect(messVm.totalPaid, 800.0);
      expect(messVm.memberBalance('m1'), 200.0);

      // Hive backups remain untouched.
      expect(HiveService.instance.rawPayments.length, 1);
      expect(HiveService.instance.rawPayments.first.amount, 9999);
      expect(HiveService.instance.rawExpenses.length, 1);
      expect(HiveService.instance.rawExpenses.first.amount, 8888);
    });

    test('Stream errors surface and retry recovers; Member cannot write via controllers', () async {
      depositDataSource.failNextStream = true;
      expenseDataSource.failNextStream = true;

      signInAs(uid: 'mem-1', role: MemberRole.member, groupId: 'grp-err');
      await Future<void>.delayed(Duration.zero);

      expect(messVm.depositsError.value, isNotNull);
      expect(messVm.expensesError.value, isNotNull);

      depositDataSource.seed('grp-err', [
        Payment(
          id: 'p1',
          memberId: 'mem-1',
          month: '2026-12',
          amount: 500,
          depositDate: DateTime(2026, 12, 10),
        ),
      ]);
      expenseDataSource.seed('grp-err', const [
        Expense(id: 'e1', date: '2026-12-10', amount: 300, category: 'Bazaar'),
      ]);

      messVm.retryDepositsSync();
      messVm.retryExpensesSync();
      await Future<void>.delayed(Duration.zero);

      expect(messVm.depositsError.value, isNull);
      expect(messVm.expensesError.value, isNull);
      expect(messVm.payments.length, 1);
      expect(messVm.expenses.length, 1);

      final payCtrl = Get.put(PaymentScreenController());
      final expCtrl = Get.put(ExpenseScreenController());
      expect(payCtrl.canManageDeposits, isFalse);
      expect(expCtrl.canManageExpenses, isFalse);

      expect(
        await payCtrl.addPayment(
          const Payment(id: 'p2', memberId: 'mem-1', month: '2026-12', amount: 100),
        ),
        isFalse,
      );
      expect(
        await expCtrl.saveExpense(
          const Expense(id: 'e2', date: '2026-12-10', amount: 100, category: 'Gas'),
          isUpdate: false,
        ),
        isFalse,
      );
      expect(depositDataSource.snapshotFor('grp-err').length, 1);
      expect(expenseDataSource.snapshotFor('grp-err').length, 1);
    });
  });
}
