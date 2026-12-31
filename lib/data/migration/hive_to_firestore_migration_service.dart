import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';

import '../local/hive/hive_backup_service.dart';
import '../models/group_model.dart';
import '../models/membership_model.dart';
import '../remote/firebase/app_firebase_service.dart';
import '../repositories/mess_repository.dart';
import '../repositories/role_repository.dart';
import 'hive_migration_models.dart';
import 'migration_integrity_verifier.dart';

class MigrationWriteOp {
  final String collectionKey;
  final String docId;
  final Map<String, dynamic> data;

  const MigrationWriteOp({
    required this.collectionKey,
    required this.docId,
    required this.data,
  });
}

abstract class MigrationRemoteDataSource {
  bool get isAvailable;

  Future<MigrationStatusModel?> fetchMigrationStatus(String groupId);

  Future<void> saveMigrationStatus(MigrationStatusModel status);

  Future<void> commitWriteBatch({
    required String groupId,
    required List<MigrationWriteOp> ops,
  });

  Future<void> mergeGroupCategories({
    required String groupId,
    required List<String> categories,
    required String managerUid,
    required DateTime timestamp,
  });

  Future<RemoteMigratedData> fetchAllMigratedData(String groupId);
}

class FirestoreMigrationDataSource implements MigrationRemoteDataSource {
  FirestoreMigrationDataSource({AppFirebaseService? firebaseService})
    : _firebaseService = firebaseService ?? AppFirebaseService.instance;

  final AppFirebaseService _firebaseService;

  @override
  bool get isAvailable => _firebaseService.isInitialized;

  @override
  Future<MigrationStatusModel?> fetchMigrationStatus(String groupId) async {
    final snapshot = await _firebaseService
        .groupMigrationStatusDoc(groupId)
        .get();
    final data = snapshot.data();
    if (data == null) return null;
    return MigrationStatusModel.fromMap(data);
  }

  @override
  Future<void> saveMigrationStatus(MigrationStatusModel status) async {
    await _firebaseService
        .groupMigrationStatusDoc(status.groupId)
        .set(status.toFirestore());
  }

  @override
  Future<void> commitWriteBatch({
    required String groupId,
    required List<MigrationWriteOp> ops,
  }) async {
    if (ops.isEmpty) return;
    final batch = _firebaseService.batch();
    for (final op in ops) {
      batch.set(_docRefFor(groupId, op.collectionKey, op.docId), op.data);
    }
    await batch.commit();
  }

  @override
  Future<void> mergeGroupCategories({
    required String groupId,
    required List<String> categories,
    required String managerUid,
    required DateTime timestamp,
  }) async {
    final docRef = _firebaseService.typedGroupGeneralSettingsDoc(groupId);
    final existingSnap = await docRef.get();
    final existing =
        existingSnap.data() ??
        GroupSettingsModel.defaults(
          groupId: groupId,
          managerUid: managerUid,
          timestamp: timestamp,
        );

    final merged = <String>{
      ...existing.expenseCategories,
      ...categories.map((c) => c.trim()).where((c) => c.isNotEmpty),
    }.toList();

    await docRef.set(
      existing.copyWith(
        expenseCategories: merged,
        updatedBy: managerUid,
        updatedAt: timestamp,
      ),
    );
  }

  @override
  Future<RemoteMigratedData> fetchAllMigratedData(String groupId) async {
    final results = await Future.wait<dynamic>(<Future<dynamic>>[
      _firebaseService.groupMembersCollection(groupId).get(),
      _firebaseService.groupMealsCollection(groupId).get(),
      _firebaseService.groupDepositsCollection(groupId).get(),
      _firebaseService.groupExpensesCollection(groupId).get(),
      _firebaseService.typedGroupGeneralSettingsDoc(groupId).get(),
      _firebaseService.groupNotesCollection(groupId).get(),
      _firebaseService.groupBazaarScheduleCollection(groupId).get(),
      _firebaseService.groupShoppingListCollection(groupId).get(),
    ]);

    return RemoteMigratedData(
      members: _snapshotToMap(results[0] as QuerySnapshot<Map<String, dynamic>>),
      meals: _snapshotToMap(results[1] as QuerySnapshot<Map<String, dynamic>>),
      deposits: _snapshotToMap(results[2] as QuerySnapshot<Map<String, dynamic>>),
      expenses: _snapshotToMap(results[3] as QuerySnapshot<Map<String, dynamic>>),
      categories:
          (results[4] as DocumentSnapshot<GroupSettingsModel>)
              .data()
              ?.expenseCategories ??
          const <String>[],
      notes: _snapshotToMap(results[5] as QuerySnapshot<Map<String, dynamic>>),
      bazaarSchedule: _snapshotToMap(
        results[6] as QuerySnapshot<Map<String, dynamic>>,
      ),
      shoppingList: _snapshotToMap(
        results[7] as QuerySnapshot<Map<String, dynamic>>,
      ),
    );
  }

  DocumentReference<Map<String, dynamic>> _docRefFor(
    String groupId,
    String collectionKey,
    String docId,
  ) {
    switch (collectionKey) {
      case 'members':
        return _firebaseService.groupMemberDoc(groupId, docId);
      case 'meals':
        return _firebaseService.groupMealDoc(groupId, docId);
      case 'deposits':
        return _firebaseService.groupDepositDoc(groupId, docId);
      case 'expenses':
        return _firebaseService.groupExpenseDoc(groupId, docId);
      case 'notes':
        return _firebaseService.groupNoteDoc(groupId, docId);
      case 'bazaarSchedule':
        return _firebaseService.groupBazaarScheduleDoc(groupId, docId);
      case 'shoppingList':
        return _firebaseService.groupShoppingItemDoc(groupId, docId);
      default:
        throw ArgumentError('Unknown migration collection: $collectionKey');
    }
  }

  Map<String, Map<String, dynamic>> _snapshotToMap(
    QuerySnapshot<Map<String, dynamic>> snap,
  ) {
    return <String, Map<String, dynamic>>{
      for (final doc in snap.docs) doc.id: doc.data(),
    };
  }
}

class HiveToFirestoreMigrationService {
  HiveToFirestoreMigrationService({
    MessRepository? messRepository,
    HiveBackupService? backupService,
    MigrationRemoteDataSource? remoteDataSource,
    this.batchSize = 200,
    this.maxRetries = 3,
    this.retryDelay = const Duration(milliseconds: 300),
  }) : _messRepository = messRepository ?? MessRepository(),
       _backupService = backupService ?? HiveBackupService.instance,
       _remoteDataSource = remoteDataSource ?? FirestoreMigrationDataSource();

  final MessRepository _messRepository;
  final HiveBackupService _backupService;
  final MigrationRemoteDataSource _remoteDataSource;
  final int batchSize;
  final int maxRetries;
  final Duration retryDelay;

  bool _isRunning = false;

  bool get isRunning => _isRunning;

  HiveMigrationSnapshot captureFrozenSnapshot() {
    return HiveMigrationSnapshot(
      members: List.of(_messRepository.members),
      meals: List.of(_messRepository.mealEntries),
      expenses: List.of(_messRepository.expenses),
      payments: List.of(_messRepository.payments),
      categories: List.of(_messRepository.categories),
      notes: List.of(_messRepository.notes),
      bazaarSchedule: List.of(_messRepository.bazaarSchedule),
      shoppingList: List.of(_messRepository.shoppingList),
      capturedAt: DateTime.now(),
    );
  }

  Future<File> createVerifiedPreMigrationBackup() async {
    final file = await _backupService.createTempBackupFile();
    final content = await file.readAsString();
    final decoded = _backupService.decodeBackup(content);
    if (!_backupService.isValidBackup(decoded)) {
      throw const FormatException('Pre-migration backup validation failed.');
    }
    return file;
  }

  Future<MigrationStatusModel?> fetchStatus(String groupId) async {
    if (!_remoteDataSource.isAvailable || groupId.trim().isEmpty) {
      return null;
    }
    return _remoteDataSource.fetchMigrationStatus(groupId);
  }

  Future<MigrationRunResult> migrateToGroup({
    required String groupId,
    required String managerUid,
    required bool isAuthorizedManager,
    bool forceReupload = false,
  }) async {
    if (!isAuthorizedManager || managerUid.trim().isEmpty) {
      throw const RoleAuthorizationException(
        code: 'permission-denied',
        message: 'Only an authorized Manager can migrate Hive data.',
      );
    }

    if (groupId.trim().isEmpty) {
      throw const RoleAuthorizationException(
        code: 'no-active-group',
        message: 'Create or select a Firestore group before migrating.',
      );
    }

    if (!_remoteDataSource.isAvailable) {
      throw const RoleAuthorizationException(
        code: 'firebase-unavailable',
        message: 'Firestore is not initialized.',
      );
    }

    if (_isRunning) {
      throw const RoleAuthorizationException(
        code: 'migration-in-progress',
        message: 'A migration is already in progress.',
      );
    }

    _isRunning = true;
    int batchesCommitted = 0;

    try {
      // 1. Freeze an immutable snapshot of Hive to prevent torn reads during migration
      final snapshot = captureFrozenSnapshot();
      final now = DateTime.now();

      // 2. Check existing migration checkpoint for safe idempotent retries
      final existingStatus = await _remoteDataSource.fetchMigrationStatus(
        groupId,
      );
      final sameSnapshot =
          existingStatus != null &&
          existingStatus.snapshotHash == snapshot.snapshotHash;

      if (!forceReupload &&
          sameSnapshot &&
          existingStatus.status.isCompleted &&
          existingStatus.verified) {
        final remoteData = await _remoteDataSource.fetchAllMigratedData(
          groupId,
        );
        final report = MigrationIntegrityVerifier.verify(
          groupId: groupId,
          snapshot: snapshot,
          remote: remoteData,
        );
        if (report.isPassed) {
          return MigrationRunResult(
            status: existingStatus,
            verificationReport: report,
            skippedBecauseAlreadyCompleted: true,
            batchesCommitted: 0,
          );
        }
      }

      // 3. Always create and verify a recoverable Hive backup before uploading
      final backupFile = await createVerifiedPreMigrationBackup();

      final completedCollections = (!forceReupload && sameSnapshot)
          ? List<String>.from(existingStatus.completedCollections)
          : <String>[];
      final uploadedCounts = (!forceReupload && sameSnapshot)
          ? Map<String, int>.from(existingStatus.uploadedCounts)
          : <String, int>{};
      final errorLog = (!forceReupload && sameSnapshot)
          ? List<String>.from(existingStatus.errorLog)
          : <String>[];

      var currentStatus = MigrationStatusModel(
        groupId: groupId,
        status: MigrationPhaseStatus.inProgress,
        snapshotHash: snapshot.snapshotHash,
        backupFilePath: backupFile.path,
        completedCollections: completedCollections,
        uploadedCounts: uploadedCounts,
        verified: false,
        startedAt: sameSnapshot ? existingStatus.startedAt : now,
        updatedAt: now,
        updatedBy: managerUid,
        errorLog: errorLog,
      );
      await _remoteDataSource.saveMigrationStatus(currentStatus);

      // 4. Upload each collection in deterministic, retryable chunks
      final collectionJobs = <String, List<MigrationWriteOp>>{
        'members': _buildMemberOps(groupId, managerUid, snapshot),
        'meals': _buildMealOps(groupId, managerUid, snapshot),
        'deposits': _buildDepositOps(groupId, managerUid, snapshot),
        'expenses': _buildExpenseOps(groupId, managerUid, snapshot),
        'notes': _buildNoteOps(groupId, managerUid, snapshot),
        'bazaarSchedule': _buildBazaarScheduleOps(
          groupId,
          managerUid,
          snapshot,
        ),
        'shoppingList': _buildShoppingListOps(groupId, managerUid, snapshot),
      };

      try {
        for (final entry in collectionJobs.entries) {
          final key = entry.key;
          final ops = entry.value;

          if (completedCollections.contains(key)) {
            continue;
          }

          batchesCommitted += await _commitInBatchesWithRetry(
            groupId: groupId,
            collectionKey: key,
            ops: ops,
            errorLog: errorLog,
          );

          completedCollections.add(key);
          uploadedCounts[key] = ops.length;
          currentStatus = currentStatus.copyWith(
            completedCollections: List<String>.from(completedCollections),
            uploadedCounts: Map<String, int>.from(uploadedCounts),
            updatedAt: DateTime.now(),
            updatedBy: managerUid,
            errorLog: List<String>.from(errorLog),
            clearLastError: true,
          );
          await _remoteDataSource.saveMigrationStatus(currentStatus);
        }

        if (!completedCollections.contains('categories')) {
          await _executeWithRetry(
            operationName: 'categories',
            errorLog: errorLog,
            action: () => _remoteDataSource.mergeGroupCategories(
              groupId: groupId,
              categories: snapshot.categories,
              managerUid: managerUid,
              timestamp: DateTime.now(),
            ),
          );
          completedCollections.add('categories');
          uploadedCounts['categories'] = snapshot.categories.length;
          currentStatus = currentStatus.copyWith(
            completedCollections: List<String>.from(completedCollections),
            uploadedCounts: Map<String, int>.from(uploadedCounts),
            updatedAt: DateTime.now(),
            updatedBy: managerUid,
            errorLog: List<String>.from(errorLog),
          );
          await _remoteDataSource.saveMigrationStatus(currentStatus);
        }

        // 5. Verification phase: DO NOT mark completed until verification passes
        currentStatus = currentStatus.copyWith(
          status: MigrationPhaseStatus.verifying,
          updatedAt: DateTime.now(),
          updatedBy: managerUid,
        );
        await _remoteDataSource.saveMigrationStatus(currentStatus);

        final remoteData = await _remoteDataSource.fetchAllMigratedData(
          groupId,
        );
        final report = MigrationIntegrityVerifier.verify(
          groupId: groupId,
          snapshot: snapshot,
          remote: remoteData,
        );

        if (!report.isPassed) {
          final summary =
              'Verification failed with ${report.mismatches.length} mismatch(es): ${report.mismatches.first}';
          errorLog.addAll(report.mismatches);
          currentStatus = currentStatus.copyWith(
            status: MigrationPhaseStatus.failed,
            verified: false,
            updatedAt: DateTime.now(),
            updatedBy: managerUid,
            lastError: summary,
            errorLog: List<String>.from(errorLog),
          );
          await _remoteDataSource.saveMigrationStatus(currentStatus);
          return MigrationRunResult(
            status: currentStatus,
            verificationReport: report,
            batchesCommitted: batchesCommitted,
          );
        }

        // 6. All integrity checks passed -> mark completed
        final finishedAt = DateTime.now();
        currentStatus = currentStatus.copyWith(
          status: MigrationPhaseStatus.completed,
          verified: true,
          completedAt: finishedAt,
          updatedAt: finishedAt,
          updatedBy: managerUid,
          clearLastError: true,
        );
        await _remoteDataSource.saveMigrationStatus(currentStatus);

        return MigrationRunResult(
          status: currentStatus,
          verificationReport: report,
          batchesCommitted: batchesCommitted,
        );
      } catch (error) {
        final message = error.toString();
        errorLog.add(message);
        currentStatus = currentStatus.copyWith(
          status: MigrationPhaseStatus.failed,
          verified: false,
          updatedAt: DateTime.now(),
          updatedBy: managerUid,
          lastError: message,
          errorLog: List<String>.from(errorLog),
        );
        try {
          await _remoteDataSource.saveMigrationStatus(currentStatus);
        } catch (_) {}
        return MigrationRunResult(
          status: currentStatus,
          batchesCommitted: batchesCommitted,
        );
      }
    } finally {
      _isRunning = false;
    }
  }

  Future<int> _commitInBatchesWithRetry({
    required String groupId,
    required String collectionKey,
    required List<MigrationWriteOp> ops,
    required List<String> errorLog,
  }) async {
    if (ops.isEmpty) return 0;

    int committed = 0;
    for (int start = 0; start < ops.length; start += batchSize) {
      final end = (start + batchSize < ops.length)
          ? start + batchSize
          : ops.length;
      final chunk = ops.sublist(start, end);

      await _executeWithRetry(
        operationName: '$collectionKey[$start..$end]',
        errorLog: errorLog,
        action: () => _remoteDataSource.commitWriteBatch(
          groupId: groupId,
          ops: chunk,
        ),
      );
      committed++;
    }
    return committed;
  }

  Future<void> _executeWithRetry({
    required String operationName,
    required List<String> errorLog,
    required Future<void> Function() action,
  }) async {
    Object? lastError;
    for (int attempt = 1; attempt <= maxRetries; attempt++) {
      try {
        await action();
        return;
      } catch (error) {
        lastError = error;
        errorLog.add('Attempt $attempt failed for $operationName: $error');
        if (attempt < maxRetries && retryDelay > Duration.zero) {
          await Future<void>.delayed(retryDelay * attempt);
        }
      }
    }
    throw lastError!;
  }

  List<MigrationWriteOp> _buildMemberOps(
    String groupId,
    String managerUid,
    HiveMigrationSnapshot snapshot,
  ) {
    final ops = <MigrationWriteOp>[];
    for (int i = 0; i < snapshot.members.length; i++) {
      final member = snapshot.members[i];
      final model = MembershipModel(
        id: member.id,
        groupId: groupId,
        userId: member.id,
        displayName: member.name.trim(),
        role: MemberRole.member,
        status: MembershipStatus.inactive,
        sortOrder: i,
        invitedBy: managerUid,
        joinedAt: snapshot.capturedAt,
        updatedAt: snapshot.capturedAt,
      );
      ops.add(
        MigrationWriteOp(
          collectionKey: 'members',
          docId: member.id,
          data: model.toFirestore(),
        ),
      );
    }
    return ops;
  }

  List<MigrationWriteOp> _buildMealOps(
    String groupId,
    String managerUid,
    HiveMigrationSnapshot snapshot,
  ) {
    final ts = Timestamp.fromDate(snapshot.capturedAt);
    return snapshot.meals.map((entry) {
      final docId = HiveMigrationSnapshot.mealDocId(entry);
      return MigrationWriteOp(
        collectionKey: 'meals',
        docId: docId,
        data: <String, dynamic>{
          'groupId': groupId,
          'userId': entry.memberId,
          'date': entry.date,
          'monthKey': HiveMigrationSnapshot.monthKeyFromDate(entry.date),
          'meals': entry.meals,
          'recordedBy': managerUid,
          'createdAt': ts,
          'updatedAt': ts,
        },
      );
    }).toList();
  }

  List<MigrationWriteOp> _buildDepositOps(
    String groupId,
    String managerUid,
    HiveMigrationSnapshot snapshot,
  ) {
    final ts = Timestamp.fromDate(snapshot.capturedAt);
    return snapshot.payments.map((payment) {
      final depositDate = HiveMigrationSnapshot.resolvePaymentTimestamp(
        payment,
      );
      return MigrationWriteOp(
        collectionKey: 'deposits',
        docId: payment.id,
        data: <String, dynamic>{
          'id': payment.id,
          'groupId': groupId,
          'userId': payment.memberId,
          'monthKey': payment.month,
          'depositDate': Timestamp.fromDate(depositDate),
          'amount': payment.amount,
          'note': payment.note,
          'recordedBy': managerUid,
          'createdAt': Timestamp.fromDate(depositDate),
          'updatedAt': ts,
        },
      );
    }).toList();
  }

  List<MigrationWriteOp> _buildExpenseOps(
    String groupId,
    String managerUid,
    HiveMigrationSnapshot snapshot,
  ) {
    final ts = Timestamp.fromDate(snapshot.capturedAt);
    return snapshot.expenses.map((expense) {
      return MigrationWriteOp(
        collectionKey: 'expenses',
        docId: expense.id,
        data: <String, dynamic>{
          'id': expense.id,
          'groupId': groupId,
          'paidByUserId': expense.memberId,
          'date': expense.date,
          'monthKey': HiveMigrationSnapshot.monthKeyFromDate(expense.date),
          'amount': expense.amount,
          'category': expense.category,
          'note': expense.note,
          'recordedBy': managerUid,
          'createdAt': ts,
          'updatedAt': ts,
        },
      );
    }).toList();
  }

  List<MigrationWriteOp> _buildNoteOps(
    String groupId,
    String managerUid,
    HiveMigrationSnapshot snapshot,
  ) {
    return snapshot.notes.map((note) {
      return MigrationWriteOp(
        collectionKey: 'notes',
        docId: note.id,
        data: <String, dynamic>{
          'id': note.id,
          'groupId': groupId,
          'title': note.title,
          'content': note.content,
          'authorId': note.authorId.isNotEmpty ? note.authorId : managerUid,
          'authorName': note.authorName,
          'authorRole': note.authorRole.isNotEmpty ? note.authorRole : 'manager',
          'isPinned': note.isPinned,
          'replies': note.replies.map((r) => r.toJson()).toList(),
          'recordedBy': managerUid,
          'createdAt': Timestamp.fromDate(note.createdAt),
          'updatedAt': Timestamp.fromDate(note.updatedAt),
        },
      );
    }).toList();
  }

  List<MigrationWriteOp> _buildBazaarScheduleOps(
    String groupId,
    String managerUid,
    HiveMigrationSnapshot snapshot,
  ) {
    final ts = Timestamp.fromDate(snapshot.capturedAt);
    return snapshot.bazaarSchedule.map((entry) {
      return MigrationWriteOp(
        collectionKey: 'bazaarSchedule',
        docId: entry.date,
        data: <String, dynamic>{
          'groupId': groupId,
          'date': entry.date,
          'memberId': entry.memberId,
          'updatedBy': managerUid,
          'updatedAt': ts,
        },
      );
    }).toList();
  }

  List<MigrationWriteOp> _buildShoppingListOps(
    String groupId,
    String managerUid,
    HiveMigrationSnapshot snapshot,
  ) {
    final ts = Timestamp.fromDate(snapshot.capturedAt);
    return snapshot.shoppingList.map((item) {
      return MigrationWriteOp(
        collectionKey: 'shoppingList',
        docId: item.id,
        data: <String, dynamic>{
          'id': item.id,
          'groupId': groupId,
          'name': item.name,
          'quantity': item.quantity,
          'isCompleted': item.isCompleted,
          'updatedBy': managerUid,
          'updatedAt': ts,
        },
      );
    }).toList();
  }
}
