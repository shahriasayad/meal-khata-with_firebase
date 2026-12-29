import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'package:meal_khata/data/local/hive/hive_backup_service.dart';
import 'package:meal_khata/data/local/hive/hive_service.dart';
import 'package:meal_khata/data/migration/hive_migration_models.dart';
import 'package:meal_khata/data/migration/hive_to_firestore_migration_service.dart';
import 'package:meal_khata/data/migration/migration_integrity_verifier.dart';
import 'package:meal_khata/data/models/mess_models.dart';
import 'package:meal_khata/data/models/note_model.dart';
import 'package:meal_khata/data/repositories/mess_repository.dart';
import 'package:meal_khata/data/repositories/role_repository.dart';

class InMemoryMigrationRemote implements MigrationRemoteDataSource {
  final Map<String, MigrationStatusModel> statusByGroup =
      <String, MigrationStatusModel>{};
  final Map<String, Map<String, Map<String, dynamic>>> collections =
      <String, Map<String, Map<String, dynamic>>>{
        'members': <String, Map<String, dynamic>>{},
        'meals': <String, Map<String, dynamic>>{},
        'deposits': <String, Map<String, dynamic>>{},
        'expenses': <String, Map<String, dynamic>>{},
        'notes': <String, Map<String, dynamic>>{},
        'bazaarSchedule': <String, Map<String, dynamic>>{},
        'shoppingList': <String, Map<String, dynamic>>{},
      };
  List<String> categories = <String>[];

  String? failCollection;
  int remainingFailuresForCollection = 0;
  final List<String> committedCollections = <String>[];
  bool corruptDepositOnRead = false;

  @override
  bool get isAvailable => true;

  @override
  Future<MigrationStatusModel?> fetchMigrationStatus(String groupId) async =>
      statusByGroup[groupId];

  @override
  Future<void> saveMigrationStatus(MigrationStatusModel status) async {
    statusByGroup[status.groupId] = status;
  }

  @override
  Future<void> commitWriteBatch({
    required String groupId,
    required List<MigrationWriteOp> ops,
  }) async {
    if (ops.isEmpty) return;
    final key = ops.first.collectionKey;
    if (failCollection == key && remainingFailuresForCollection > 0) {
      remainingFailuresForCollection--;
      throw const SocketException('Simulated network drop');
    }

    committedCollections.add(key);
    final target = collections[key]!;
    for (final op in ops) {
      target[op.docId] = Map<String, dynamic>.from(op.data);
    }
  }

  @override
  Future<void> mergeGroupCategories({
    required String groupId,
    required List<String> categories,
    required String managerUid,
    required DateTime timestamp,
  }) async {
    committedCollections.add('categories');
    this.categories = <String>{...this.categories, ...categories}.toList();
  }

  @override
  Future<RemoteMigratedData> fetchAllMigratedData(String groupId) async {
    final depositsCopy = <String, Map<String, dynamic>>{
      for (final entry in collections['deposits']!.entries)
        entry.key: Map<String, dynamic>.from(entry.value),
    };
    if (corruptDepositOnRead && depositsCopy.isNotEmpty) {
      final firstKey = depositsCopy.keys.first;
      depositsCopy[firstKey]!['amount'] =
          ((depositsCopy[firstKey]!['amount'] as num).toDouble()) + 99.0;
    }

    return RemoteMigratedData(
      members: collections['members']!,
      meals: collections['meals']!,
      deposits: depositsCopy,
      expenses: collections['expenses']!,
      categories: List<String>.from(categories),
      notes: collections['notes']!,
      bazaarSchedule: collections['bazaarSchedule']!,
      shoppingList: collections['shoppingList']!,
    );
  }
}

void _seedRichHiveData() {
  final hive = HiveService.instance;
  hive.rawMembers = const <Member>[
    Member(id: 'm1', name: 'Rahim'),
    Member(id: 'm2', name: 'Karim'),
    Member(id: 'm3', name: 'Nayeem'),
  ];
  hive.rawMeals = const <MealEntry>[
    MealEntry(memberId: 'm1', date: '2026-11-01', meals: 2.5),
    MealEntry(memberId: 'm2', date: '2026-11-01', meals: 1.5),
    MealEntry(memberId: 'm3', date: '2026-11-02', meals: 2.0),
    MealEntry(memberId: 'm1', date: '2026-12-01', meals: 3.0),
    MealEntry(memberId: 'm2', date: '2026-12-01', meals: 2.0),
  ];
  hive.rawExpenses = const <Expense>[
    Expense(
      id: 'exp_1',
      date: '2026-11-01',
      amount: 600.50,
      category: 'Groceries',
      memberId: 'm1',
      note: 'Rice & Lentils',
    ),
    Expense(
      id: 'exp_2',
      date: '2026-11-02',
      amount: 300.25,
      category: 'Gas',
      memberId: 'm2',
      note: 'Cylinder',
    ),
    Expense(
      id: 'exp_3',
      date: '2026-12-01',
      amount: 550.00,
      category: 'Utilities',
      memberId: 'm3',
      note: 'Water bill',
    ),
  ];
  hive.rawPayments = const <Payment>[
    Payment(
      id: '1761955200000',
      memberId: 'm1',
      month: '2026-11',
      amount: 500.00,
      note: 'Nov advance',
    ),
    Payment(
      id: '1762041600000',
      memberId: 'm2',
      month: '2026-11',
      amount: 400.75,
      note: 'bKash',
    ),
    Payment(
      id: '1764547200000',
      memberId: 'm1',
      month: '2026-12',
      amount: 350.00,
      note: 'Dec deposit',
    ),
  ];
  hive.rawCategories = const <String>[
    'Groceries',
    'Gas',
    'Utilities',
    'Miscellaneous',
    'Internet',
  ];
  hive.rawNotes = <Note>[
    Note(
      id: 'note_1',
      title: 'Bazaar Rule',
      content: 'Update receipts daily',
      createdAt: DateTime.fromMillisecondsSinceEpoch(1761955200000),
      updatedAt: DateTime.fromMillisecondsSinceEpoch(1761958800000),
    ),
  ];
  hive.rawBazaarSchedule = const <BazaarScheduleEntry>[
    BazaarScheduleEntry(date: '2026-12-30', memberId: 'm1'),
    BazaarScheduleEntry(date: '2026-12-31', memberId: 'm2'),
  ];
  hive.rawShoppingList = const <ShoppingItem>[
    ShoppingItem(id: 'shop_1', name: 'Rice', quantity: '10 kg', isCompleted: false),
    ShoppingItem(id: 'shop_2', name: 'Oil', quantity: '2 L', isCompleted: true),
  ];
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    final Directory tempDir = await Directory.systemTemp.createTemp(
      'meal_khata_migration_test',
    );
    Hive.init(tempDir.path);
    await HiveService.instance.init();
  });

  setUp(_seedRichHiveData);

  group('HiveToFirestoreMigrationService', () {
    test('creates verified backup, migrates in chunks with deterministic IDs, verifies all totals & monthly balances, preserves Hive, and is idempotent', () async {
      final remote = InMemoryMigrationRemote();
      final service = HiveToFirestoreMigrationService(
        messRepository: MessRepository(),
        backupService: HiveBackupService.instance,
        remoteDataSource: remote,
        batchSize: 2,
        retryDelay: Duration.zero,
      );

      final result = await service.migrateToGroup(
        groupId: 'grp_main',
        managerUid: 'mgr_uid_1',
        isAuthorizedManager: true,
      );

      expect(result.isSuccess, isTrue);
      expect(result.status.status, MigrationPhaseStatus.completed);
      expect(result.status.verified, isTrue);
      expect(result.status.backupFilePath, isNotNull);
      expect(result.batchesCommitted, greaterThan(5));

      final report = result.verificationReport!;
      expect(report.isPassed, isTrue);
      expect(report.mismatches, isEmpty);
      expect(report.verifiedMonths, <String>['2026-11', '2026-12']);
      expect(report.totalHiveMeals, closeTo(11.0, 1e-9));
      expect(report.totalFirestoreMeals, closeTo(11.0, 1e-9));
      expect(report.totalHiveExpenses, closeTo(1450.75, 1e-9));
      expect(report.totalFirestoreExpenses, closeTo(1450.75, 1e-9));
      expect(report.totalHiveDeposits, closeTo(1250.75, 1e-9));
      expect(report.totalFirestoreDeposits, closeTo(1250.75, 1e-9));

      // Verify deterministic document IDs and group association
      expect(remote.collections['meals']!.containsKey('2026-11-01_m1'), isTrue);
      expect(remote.collections['deposits']!.containsKey('1761955200000'), isTrue);
      expect(remote.collections['expenses']!.containsKey('exp_1'), isTrue);
      expect(remote.collections['notes']!.containsKey('note_1'), isTrue);
      expect(remote.collections['bazaarSchedule']!.containsKey('2026-12-30'), isTrue);
      expect(remote.collections['shoppingList']!.containsKey('shop_1'), isTrue);
      expect(remote.categories, contains('Internet'));

      // Verify pre-migration backup file exists and can restore Hive after wipe
      final backupFile = File(result.status.backupFilePath!);
      expect(await backupFile.exists(), isTrue);
      expect(HiveService.instance.rawMembers.length, 3);

      // Re-running migration on unchanged Hive snapshot skips duplicate uploads
      final rerun = await service.migrateToGroup(
        groupId: 'grp_main',
        managerUid: 'mgr_uid_1',
        isAuthorizedManager: true,
      );
      expect(rerun.isSuccess, isTrue);
      expect(rerun.skippedBecauseAlreadyCompleted, isTrue);
      expect(rerun.batchesCommitted, 0);

      // Test recovery from backup file
      HiveService.instance.rawMembers = <Member>[];
      expect(HiveService.instance.rawMembers, isEmpty);
      await HiveBackupService.instance.restoreFromJsonFile(backupFile);
      expect(HiveService.instance.rawMembers.length, 3);
      expect(HiveService.instance.rawPayments.length, 3);
    });

    test('handles interrupted migration with checkpointing and safe resume without duplicating completed collections', () async {
      final remote = InMemoryMigrationRemote()
        ..failCollection = 'deposits'
        ..remainingFailuresForCollection = 5;

      final service = HiveToFirestoreMigrationService(
        messRepository: MessRepository(),
        backupService: HiveBackupService.instance,
        remoteDataSource: remote,
        batchSize: 10,
        maxRetries: 2,
        retryDelay: Duration.zero,
      );

      final failedRun = await service.migrateToGroup(
        groupId: 'grp_resume',
        managerUid: 'mgr_uid_1',
        isAuthorizedManager: true,
      );

      expect(failedRun.isSuccess, isFalse);
      expect(failedRun.status.status, MigrationPhaseStatus.failed);
      expect(failedRun.status.verified, isFalse);
      expect(failedRun.status.completedCollections, containsAll(<String>['members', 'meals']));
      expect(failedRun.status.completedCollections, isNot(contains('deposits')));
      expect(failedRun.status.errorLog, isNotEmpty);

      // Network recovers -> retry skips already-completed members & meals
      remote.remainingFailuresForCollection = 0;
      remote.committedCollections.clear();

      final resumedRun = await service.migrateToGroup(
        groupId: 'grp_resume',
        managerUid: 'mgr_uid_1',
        isAuthorizedManager: true,
      );

      expect(resumedRun.isSuccess, isTrue);
      expect(resumedRun.status.status, MigrationPhaseStatus.completed);
      expect(resumedRun.status.verified, isTrue);
      expect(remote.committedCollections, isNot(contains('members')));
      expect(remote.committedCollections, isNot(contains('meals')));
      expect(remote.committedCollections, contains('deposits'));
    });

    test('refuses to mark migration completed if post-upload verification detects any mismatch', () async {
      final remote = InMemoryMigrationRemote()..corruptDepositOnRead = true;
      final service = HiveToFirestoreMigrationService(
        messRepository: MessRepository(),
        backupService: HiveBackupService.instance,
        remoteDataSource: remote,
        retryDelay: Duration.zero,
      );

      final result = await service.migrateToGroup(
        groupId: 'grp_corrupt',
        managerUid: 'mgr_uid_1',
        isAuthorizedManager: true,
      );

      expect(result.isSuccess, isFalse);
      expect(result.status.status, MigrationPhaseStatus.failed);
      expect(result.status.verified, isFalse);
      expect(result.verificationReport?.isPassed, isFalse);
      expect(result.verificationReport?.mismatches, isNotEmpty);
      expect(
        result.verificationReport!.mismatches.any((m) => m.contains('balance mismatch')),
        isTrue,
      );
    });

    test('blocks unauthorized non-Manager from triggering migration', () async {
      final remote = InMemoryMigrationRemote();
      final service = HiveToFirestoreMigrationService(
        messRepository: MessRepository(),
        backupService: HiveBackupService.instance,
        remoteDataSource: remote,
        retryDelay: Duration.zero,
      );

      await expectLater(
        () => service.migrateToGroup(
          groupId: 'grp_main',
          managerUid: 'member_uid',
          isAuthorizedManager: false,
        ),
        throwsA(isA<RoleAuthorizationException>()),
      );
    });
  });
}
