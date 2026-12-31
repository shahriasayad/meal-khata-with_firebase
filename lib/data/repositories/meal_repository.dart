import '../models/mess_models.dart';
import '../remote/firebase/app_firebase_service.dart';
import '../remote/firebase/firebase_auth_error_mapper.dart';
import '../remote/firebase/firebase_constants.dart';
import 'role_repository.dart';

abstract class MealDataSource {
  bool get isAvailable;

  Stream<List<MealEntry>> watchGroupMeals(String groupId);

  Stream<List<MealEntry>> watchMonthMeals(String groupId, String monthKey);

  Stream<List<MealEntry>> watchDailyMeals(String groupId, String date);

  Stream<List<MealEntry>> watchMemberMeals(
    String groupId,
    String memberId, {
    String? monthKey,
  });

  Future<void> upsertMeal({
    required String groupId,
    required String recordedByUid,
    required MealEntry entry,
    required DateTime now,
  });

  Future<void> deleteMeal({
    required String groupId,
    required String recordId,
  });

  Future<void> commitDayMeals({
    required String groupId,
    required String recordedByUid,
    required List<MealEntry> upserts,
    required List<String> deleteIds,
    required DateTime now,
  });
}

abstract class OneTimeMealDataSource implements MealDataSource {
  Future<List<MealEntry>> fetchMonthMeals(String groupId, String monthKey);

  Future<List<MealEntry>> fetchDailyMeals(String groupId, String date);
}

class FirestoreMealDataSource implements OneTimeMealDataSource {
  FirestoreMealDataSource({AppFirebaseService? firebaseService})
    : _firebaseService = firebaseService ?? AppFirebaseService.instance;

  final AppFirebaseService _firebaseService;

  @override
  bool get isAvailable => _firebaseService.isInitialized;

  @override
  Stream<List<MealEntry>> watchGroupMeals(String groupId) {
    return _firebaseService
        .typedGroupMealsCollection(groupId)
        .snapshots()
        .map((snap) => snap.docs.map((doc) => doc.data()).toList());
  }

  @override
  Stream<List<MealEntry>> watchMonthMeals(String groupId, String monthKey) {
    return _firebaseService
        .typedGroupMealsCollection(groupId)
        .where(FirebaseConstants.fieldMonthKey, isEqualTo: monthKey)
        .snapshots()
        .map((snap) => snap.docs.map((doc) => doc.data()).toList());
  }

  @override
  Stream<List<MealEntry>> watchDailyMeals(String groupId, String date) {
    return _firebaseService
        .typedGroupMealsCollection(groupId)
        .where(FirebaseConstants.fieldDate, isEqualTo: date)
        .snapshots()
        .map((snap) => snap.docs.map((doc) => doc.data()).toList());
  }

  @override
  Stream<List<MealEntry>> watchMemberMeals(
    String groupId,
    String memberId, {
    String? monthKey,
  }) {
    var query = _firebaseService
        .typedGroupMealsCollection(groupId)
        .where(FirebaseConstants.fieldUserId, isEqualTo: memberId);
    if (monthKey != null && monthKey.trim().isNotEmpty) {
      query = query.where(
        FirebaseConstants.fieldMonthKey,
        isEqualTo: monthKey.trim(),
      );
    }
    return query.snapshots().map(
      (snap) => snap.docs.map((doc) => doc.data()).toList(),
    );
  }

  @override
  Future<List<MealEntry>> fetchMonthMeals(
    String groupId,
    String monthKey,
  ) async {
    final snap = await _firebaseService
        .typedGroupMealsCollection(groupId)
        .where(FirebaseConstants.fieldMonthKey, isEqualTo: monthKey)
        .get();
    return snap.docs.map((doc) => doc.data()).toList();
  }

  @override
  Future<List<MealEntry>> fetchDailyMeals(String groupId, String date) async {
    final snap = await _firebaseService
        .typedGroupMealsCollection(groupId)
        .where(FirebaseConstants.fieldDate, isEqualTo: date)
        .get();
    return snap.docs.map((doc) => doc.data()).toList();
  }

  @override
  Future<void> upsertMeal({
    required String groupId,
    required String recordedByUid,
    required MealEntry entry,
    required DateTime now,
  }) async {
    final docRef = _firebaseService.groupMealDoc(groupId, entry.recordId);
    await docRef.set(
      entry.toFirestore(
        groupId: groupId,
        recordedBy: recordedByUid,
        now: now,
      ),
    );
  }

  @override
  Future<void> deleteMeal({
    required String groupId,
    required String recordId,
  }) async {
    await _firebaseService.groupMealDoc(groupId, recordId).delete();
  }

  @override
  Future<void> commitDayMeals({
    required String groupId,
    required String recordedByUid,
    required List<MealEntry> upserts,
    required List<String> deleteIds,
    required DateTime now,
  }) async {
    if (upserts.isEmpty && deleteIds.isEmpty) return;

    final batch = _firebaseService.batch();
    for (final entry in upserts) {
      final docRef = _firebaseService.groupMealDoc(groupId, entry.recordId);
      batch.set(
        docRef,
        entry.toFirestore(
          groupId: groupId,
          recordedBy: recordedByUid,
          now: now,
        ),
      );
    }
    for (final docId in deleteIds) {
      batch.delete(_firebaseService.groupMealDoc(groupId, docId));
    }
    await batch.commit();
  }
}

/// Active Firestore source of truth for group meal records (`groups/{groupId}/meals`).
class MealRepository {
  MealRepository({
    MealDataSource? dataSource,
    AppFirebaseService? firebaseService,
  }) : _dataSource =
           dataSource ??
           FirestoreMealDataSource(firebaseService: firebaseService);

  final MealDataSource _dataSource;

  bool get isAvailable => _dataSource.isAvailable;

  static double normalizeMeals(double value) {
    if (!value.isFinite || value <= 0) return 0.0;
    return (value * 100).roundToDouble() / 100.0;
  }

  Future<List<MealEntry>> fetchMonthMeals({
    required String groupId,
    required String monthKey,
  }) async {
    final trimmedGroup = groupId.trim();
    final trimmedMonth = monthKey.trim();
    if (!_dataSource.isAvailable ||
        trimmedGroup.isEmpty ||
        trimmedMonth.isEmpty) {
      return const <MealEntry>[];
    }
    try {
      if (_dataSource is OneTimeMealDataSource) {
        return await _dataSource.fetchMonthMeals(trimmedGroup, trimmedMonth);
      }
      return await _dataSource.watchMonthMeals(trimmedGroup, trimmedMonth).first;
    } catch (error) {
      throw FirebaseAuthErrorMapper.map(error);
    }
  }

  Future<List<MealEntry>> fetchDailyMeals({
    required String groupId,
    required String date,
  }) async {
    final trimmedGroup = groupId.trim();
    final trimmedDate = date.trim();
    if (!_dataSource.isAvailable ||
        trimmedGroup.isEmpty ||
        trimmedDate.isEmpty) {
      return const <MealEntry>[];
    }
    try {
      if (_dataSource is OneTimeMealDataSource) {
        return await _dataSource.fetchDailyMeals(trimmedGroup, trimmedDate);
      }
      return await _dataSource.watchDailyMeals(trimmedGroup, trimmedDate).first;
    } catch (error) {
      throw FirebaseAuthErrorMapper.map(error);
    }
  }

  Stream<List<MealEntry>> watchGroupMeals({required String groupId}) {
    final trimmed = groupId.trim();
    if (!_dataSource.isAvailable || trimmed.isEmpty) {
      return Stream<List<MealEntry>>.value(const <MealEntry>[]);
    }
    return _dataSource.watchGroupMeals(trimmed);
  }

  Stream<List<MealEntry>> watchMonthMeals({
    required String groupId,
    required String monthKey,
  }) {
    final trimmedGroup = groupId.trim();
    final trimmedMonth = monthKey.trim();
    if (!_dataSource.isAvailable ||
        trimmedGroup.isEmpty ||
        trimmedMonth.isEmpty) {
      return Stream<List<MealEntry>>.value(const <MealEntry>[]);
    }
    return _dataSource.watchMonthMeals(trimmedGroup, trimmedMonth);
  }

  Stream<List<MealEntry>> watchDailyMeals({
    required String groupId,
    required String date,
  }) {
    final trimmedGroup = groupId.trim();
    final trimmedDate = date.trim();
    if (!_dataSource.isAvailable ||
        trimmedGroup.isEmpty ||
        trimmedDate.isEmpty) {
      return Stream<List<MealEntry>>.value(const <MealEntry>[]);
    }
    return _dataSource.watchDailyMeals(trimmedGroup, trimmedDate);
  }

  Stream<List<MealEntry>> watchMemberMeals({
    required String groupId,
    required String memberId,
    String? monthKey,
  }) {
    final trimmedGroup = groupId.trim();
    final trimmedMember = memberId.trim();
    if (!_dataSource.isAvailable ||
        trimmedGroup.isEmpty ||
        trimmedMember.isEmpty) {
      return Stream<List<MealEntry>>.value(const <MealEntry>[]);
    }
    return _dataSource.watchMemberMeals(
      trimmedGroup,
      trimmedMember,
      monthKey: monthKey,
    );
  }

  Future<void> upsertMeal({
    required String groupId,
    required String recordedByUid,
    required bool isAuthorizedManager,
    required MealEntry entry,
  }) async {
    _requireManagerWrite(
      groupId: groupId,
      recordedByUid: recordedByUid,
      isAuthorizedManager: isAuthorizedManager,
    );
    if (entry.memberId.trim().isEmpty || entry.date.trim().isEmpty) {
      throw const RoleAuthorizationException(
        code: 'invalid-meal',
        message: 'Member and date are required for a meal entry.',
      );
    }

    final normalizedMeals = normalizeMeals(entry.meals);
    if (normalizedMeals <= 0) {
      await deleteMeal(
        groupId: groupId,
        recordedByUid: recordedByUid,
        isAuthorizedManager: isAuthorizedManager,
        date: entry.date,
        memberId: entry.memberId,
      );
      return;
    }

    final now = DateTime.now();
    try {
      await _dataSource.upsertMeal(
        groupId: groupId.trim(),
        recordedByUid: recordedByUid.trim(),
        entry: entry.copyWith(
          id: entry.recordId,
          groupId: groupId.trim(),
          meals: normalizedMeals,
          recordedBy: recordedByUid.trim(),
          createdAt: entry.createdAt ?? now,
          updatedAt: now,
        ),
        now: now,
      );
    } catch (error) {
      if (error is RoleAuthorizationException) rethrow;
      throw FirebaseAuthErrorMapper.map(error);
    }
  }

  Future<void> deleteMeal({
    required String groupId,
    required String recordedByUid,
    required bool isAuthorizedManager,
    required String date,
    required String memberId,
  }) async {
    _requireManagerWrite(
      groupId: groupId,
      recordedByUid: recordedByUid,
      isAuthorizedManager: isAuthorizedManager,
    );
    final recordId = '${date.trim()}_${memberId.trim()}';
    try {
      await _dataSource.deleteMeal(
        groupId: groupId.trim(),
        recordId: recordId,
      );
    } catch (error) {
      if (error is RoleAuthorizationException) rethrow;
      throw FirebaseAuthErrorMapper.map(error);
    }
  }

  /// Commits only the added, modified, or removed meal documents for [date],
  /// skipping unchanged records to avoid redundant Firestore writes.
  /// Returns `true` if any write/delete was committed, `false` if no changes existed.
  Future<bool> saveDayMeals({
    required String groupId,
    required String recordedByUid,
    required bool isAuthorizedManager,
    required String date,
    required Map<String, double> mealsMap,
    List<MealEntry> existingDayMeals = const <MealEntry>[],
  }) async {
    _requireManagerWrite(
      groupId: groupId,
      recordedByUid: recordedByUid,
      isAuthorizedManager: isAuthorizedManager,
    );

    final trimmedGroup = groupId.trim();
    final trimmedDate = date.trim();
    final trimmedRecorder = recordedByUid.trim();
    if (trimmedDate.isEmpty) {
      throw const RoleAuthorizationException(
        code: 'invalid-date',
        message: 'Meal date is required.',
      );
    }

    final existingByMember = <String, MealEntry>{
      for (final entry in existingDayMeals)
        if (entry.date == trimmedDate) entry.memberId: entry,
    };

    final now = DateTime.now();
    final upserts = <MealEntry>[];
    final deleteIds = <String>[];
    final handledMembers = <String>{};

    for (final entry in mealsMap.entries) {
      final memberId = entry.key.trim();
      if (memberId.isEmpty) continue;
      handledMembers.add(memberId);

      final count = normalizeMeals(entry.value);
      final existing = existingByMember[memberId];
      if (count > 0) {
        // Skip unchanged meal records to prevent redundant Firestore writes.
        if (existing != null && (existing.meals - count).abs() < 1e-9) {
          continue;
        }
        upserts.add(
          MealEntry(
            id: '${trimmedDate}_$memberId',
            groupId: trimmedGroup,
            memberId: memberId,
            date: trimmedDate,
            meals: count,
            recordedBy: trimmedRecorder,
            createdAt: existing?.createdAt ?? now,
            updatedAt: now,
          ),
        );
      } else if (existing != null) {
        deleteIds.add(existing.recordId);
      }
    }

    for (final existing in existingByMember.values) {
      if (!handledMembers.contains(existing.memberId)) {
        deleteIds.add(existing.recordId);
      }
    }

    if (upserts.isEmpty && deleteIds.isEmpty) {
      return false;
    }

    try {
      await _dataSource.commitDayMeals(
        groupId: trimmedGroup,
        recordedByUid: trimmedRecorder,
        upserts: upserts,
        deleteIds: deleteIds,
        now: now,
      );
      return true;
    } catch (error) {
      if (error is RoleAuthorizationException) rethrow;
      throw FirebaseAuthErrorMapper.map(error);
    }
  }

  void _requireManagerWrite({
    required String groupId,
    required String recordedByUid,
    required bool isAuthorizedManager,
  }) {
    if (!isAuthorizedManager || recordedByUid.trim().isEmpty) {
      throw const RoleAuthorizationException(
        code: 'permission-denied',
        message: 'Only an authorized Manager can modify meal records.',
      );
    }
    if (groupId.trim().isEmpty) {
      throw const RoleAuthorizationException(
        code: 'no-active-group',
        message: 'No active Firestore group selected.',
      );
    }
    if (!_dataSource.isAvailable) {
      throw const RoleAuthorizationException(
        code: 'firebase-unavailable',
        message: 'Firestore is not initialized.',
      );
    }
  }
}
