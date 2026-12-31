import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/mess_models.dart';
import '../remote/firebase/app_firebase_service.dart';
import '../remote/firebase/firebase_auth_error_mapper.dart';
import '../remote/firebase/firebase_constants.dart';
import 'role_repository.dart';

class DepositPage {
  final List<Payment> items;
  final Object? lastCursor;
  final bool hasMore;

  const DepositPage({
    required this.items,
    this.lastCursor,
    required this.hasMore,
  });
}

abstract class PaginatedDepositDataSource implements DepositDataSource {
  Future<List<Payment>> fetchMonthDeposits(String groupId, String monthKey);

  Future<DepositPage> fetchDepositsPage(
    String groupId, {
    int limit = 25,
    Object? startAfterCursor,
    String? memberId,
    String? monthKey,
  });
}

abstract class DepositDataSource {
  bool get isAvailable;

  String generateDepositId(String groupId);

  Stream<List<Payment>> watchGroupDeposits(String groupId);

  Stream<List<Payment>> watchMonthDeposits(String groupId, String monthKey);

  Stream<List<Payment>> watchMemberDeposits(
    String groupId,
    String memberId, {
    String? monthKey,
  });

  Stream<List<Payment>> watchDailyDeposits(String groupId, String dateKey);

  Future<void> upsertDeposit({
    required String groupId,
    required String recordedByUid,
    required Payment payment,
    required DateTime now,
  });

  Future<void> deleteDeposit({
    required String groupId,
    required String depositId,
  });
}

class FirestoreDepositDataSource implements PaginatedDepositDataSource {
  FirestoreDepositDataSource({AppFirebaseService? firebaseService})
    : _firebaseService = firebaseService ?? AppFirebaseService.instance;

  final AppFirebaseService _firebaseService;

  @override
  bool get isAvailable => _firebaseService.isInitialized;

  @override
  String generateDepositId(String groupId) =>
      _firebaseService.groupDepositsCollection(groupId).doc().id;

  @override
  Stream<List<Payment>> watchGroupDeposits(String groupId) {
    return _firebaseService
        .typedGroupDepositsCollection(groupId)
        .snapshots()
        .map((snap) => snap.docs.map((doc) => doc.data()).toList());
  }

  @override
  Stream<List<Payment>> watchMonthDeposits(String groupId, String monthKey) {
    return _firebaseService
        .typedGroupDepositsCollection(groupId)
        .where(FirebaseConstants.fieldMonthKey, isEqualTo: monthKey)
        .snapshots()
        .map((snap) => snap.docs.map((doc) => doc.data()).toList());
  }

  @override
  Stream<List<Payment>> watchMemberDeposits(
    String groupId,
    String memberId, {
    String? monthKey,
  }) {
    var query = _firebaseService
        .typedGroupDepositsCollection(groupId)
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
  Stream<List<Payment>> watchDailyDeposits(String groupId, String dateKey) {
    final monthKey = dateKey.length >= 7 ? dateKey.substring(0, 7) : dateKey;
    return watchMonthDeposits(groupId, monthKey).map(
      (items) => items.where((p) => p.dateKey == dateKey).toList(),
    );
  }

  @override
  Future<List<Payment>> fetchMonthDeposits(
    String groupId,
    String monthKey,
  ) async {
    final snap = await _firebaseService
        .typedGroupDepositsCollection(groupId)
        .where(FirebaseConstants.fieldMonthKey, isEqualTo: monthKey)
        .get();
    return snap.docs.map((doc) => doc.data()).toList();
  }

  @override
  Future<DepositPage> fetchDepositsPage(
    String groupId, {
    int limit = 25,
    Object? startAfterCursor,
    String? memberId,
    String? monthKey,
  }) async {
    final trimmedMember = memberId?.trim();
    final trimmedMonth = monthKey?.trim();
    final hasMember = trimmedMember != null && trimmedMember.isNotEmpty;
    final hasMonth = trimmedMonth != null && trimmedMonth.isNotEmpty;

    try {
      Query<Payment> query = _firebaseService.typedGroupDepositsCollection(
        groupId,
      );
      if (hasMember) {
        query = query.where(
          FirebaseConstants.fieldUserId,
          isEqualTo: trimmedMember,
        );
      }
      if (hasMonth) {
        query = query.where(
          FirebaseConstants.fieldMonthKey,
          isEqualTo: trimmedMonth,
        );
      }
      if (!(hasMember && hasMonth)) {
        query = query.orderBy('depositDate', descending: true);
      }
      query = query.limit(limit);
      if (startAfterCursor is DocumentSnapshot) {
        query = query.startAfterDocument(startAfterCursor);
      }

      final snap = await query.get();
      final items = snap.docs.map((doc) => doc.data()).toList();
      if (hasMember && hasMonth) {
        items.sort((a, b) => b.date.compareTo(a.date));
      }
      return DepositPage(
        items: items,
        lastCursor: snap.docs.isEmpty ? null : snap.docs.last,
        hasMore: snap.docs.length >= limit,
      );
    } on FirebaseException catch (error) {
      // Fallback if composite filter+orderBy index is not yet deployed.
      if (error.code != 'failed-precondition') rethrow;
      Query<Payment> fallback = _firebaseService.typedGroupDepositsCollection(
        groupId,
      );
      if (hasMember) {
        fallback = fallback.where(
          FirebaseConstants.fieldUserId,
          isEqualTo: trimmedMember,
        );
      }
      if (hasMonth) {
        fallback = fallback.where(
          FirebaseConstants.fieldMonthKey,
          isEqualTo: trimmedMonth,
        );
      }
      final snap = await fallback.limit(limit * 4).get();
      final items = snap.docs.map((doc) => doc.data()).toList()
        ..sort((a, b) => b.date.compareTo(a.date));
      return DepositPage(items: items, lastCursor: null, hasMore: false);
    }
  }

  @override
  Future<void> upsertDeposit({
    required String groupId,
    required String recordedByUid,
    required Payment payment,
    required DateTime now,
  }) async {
    await _firebaseService
        .groupDepositDoc(groupId, payment.id)
        .set(
          payment.toFirestore(
            groupId: groupId,
            recordedBy: recordedByUid,
            now: now,
            useServerTimestamps: true,
          ),
        );
  }

  @override
  Future<void> deleteDeposit({
    required String groupId,
    required String depositId,
  }) async {
    await _firebaseService.groupDepositDoc(groupId, depositId).delete();
  }
}

/// Active Firestore source of truth for group deposit records (`groups/{groupId}/deposits`).
class DepositRepository {
  DepositRepository({
    DepositDataSource? dataSource,
    AppFirebaseService? firebaseService,
  }) : _dataSource =
           dataSource ??
           FirestoreDepositDataSource(firebaseService: firebaseService);

  final DepositDataSource _dataSource;

  bool get isAvailable => _dataSource.isAvailable;

  static const double maxAllowedAmount = 100000000.0;

  static double normalizeAmount(double amount) {
    if (!amount.isFinite) return 0.0;
    return (amount * 100).roundToDouble() / 100.0;
  }

  Future<List<Payment>> fetchMonthDeposits({
    required String groupId,
    required String monthKey,
  }) async {
    final trimmedGroup = groupId.trim();
    final trimmedMonth = monthKey.trim();
    if (!_dataSource.isAvailable ||
        trimmedGroup.isEmpty ||
        trimmedMonth.isEmpty) {
      return const <Payment>[];
    }
    try {
      if (_dataSource is PaginatedDepositDataSource) {
        return await _dataSource.fetchMonthDeposits(trimmedGroup, trimmedMonth);
      }
      return await _dataSource
          .watchMonthDeposits(trimmedGroup, trimmedMonth)
          .first;
    } catch (error) {
      throw FirebaseAuthErrorMapper.map(error);
    }
  }

  Future<DepositPage> fetchDepositsPage({
    required String groupId,
    int limit = 25,
    Object? startAfterCursor,
    String? memberId,
    String? monthKey,
  }) async {
    final trimmedGroup = groupId.trim();
    if (!_dataSource.isAvailable || trimmedGroup.isEmpty) {
      return const DepositPage(items: <Payment>[], hasMore: false);
    }
    try {
      if (_dataSource is PaginatedDepositDataSource) {
        return await _dataSource.fetchDepositsPage(
          trimmedGroup,
          limit: limit,
          startAfterCursor: startAfterCursor,
          memberId: memberId,
          monthKey: monthKey,
        );
      }

      var all = await _dataSource.watchGroupDeposits(trimmedGroup).first;
      final trimmedMember = memberId?.trim();
      final trimmedMonth = monthKey?.trim();
      if (trimmedMember != null && trimmedMember.isNotEmpty) {
        all = all.where((p) => p.memberId == trimmedMember).toList();
      }
      if (trimmedMonth != null && trimmedMonth.isNotEmpty) {
        all = all.where((p) => p.month == trimmedMonth).toList();
      }
      all.sort((a, b) => b.date.compareTo(a.date));
      final startIndex = startAfterCursor is int ? startAfterCursor : 0;
      if (startIndex >= all.length) {
        return const DepositPage(items: <Payment>[], hasMore: false);
      }
      final endIndex = (startIndex + limit).clamp(0, all.length);
      return DepositPage(
        items: all.sublist(startIndex, endIndex),
        lastCursor: endIndex < all.length ? endIndex : null,
        hasMore: endIndex < all.length,
      );
    } catch (error) {
      throw FirebaseAuthErrorMapper.map(error);
    }
  }

  Stream<List<Payment>> watchGroupDeposits({required String groupId}) {
    final trimmed = groupId.trim();
    if (!_dataSource.isAvailable || trimmed.isEmpty) {
      return Stream<List<Payment>>.value(const <Payment>[]);
    }
    return _dataSource.watchGroupDeposits(trimmed);
  }

  Stream<List<Payment>> watchMonthDeposits({
    required String groupId,
    required String monthKey,
  }) {
    final trimmedGroup = groupId.trim();
    final trimmedMonth = monthKey.trim();
    if (!_dataSource.isAvailable ||
        trimmedGroup.isEmpty ||
        trimmedMonth.isEmpty) {
      return Stream<List<Payment>>.value(const <Payment>[]);
    }
    return _dataSource.watchMonthDeposits(trimmedGroup, trimmedMonth);
  }

  Stream<List<Payment>> watchMemberDeposits({
    required String groupId,
    required String memberId,
    String? monthKey,
  }) {
    final trimmedGroup = groupId.trim();
    final trimmedMember = memberId.trim();
    if (!_dataSource.isAvailable ||
        trimmedGroup.isEmpty ||
        trimmedMember.isEmpty) {
      return Stream<List<Payment>>.value(const <Payment>[]);
    }
    return _dataSource.watchMemberDeposits(
      trimmedGroup,
      trimmedMember,
      monthKey: monthKey,
    );
  }

  Stream<List<Payment>> watchDailyDeposits({
    required String groupId,
    required String dateKey,
  }) {
    final trimmedGroup = groupId.trim();
    final trimmedDate = dateKey.trim();
    if (!_dataSource.isAvailable ||
        trimmedGroup.isEmpty ||
        trimmedDate.isEmpty) {
      return Stream<List<Payment>>.value(const <Payment>[]);
    }
    return _dataSource.watchDailyDeposits(trimmedGroup, trimmedDate);
  }

  Future<Payment> addDeposit({
    required String groupId,
    required String recordedByUid,
    required bool isAuthorizedManager,
    required Payment payment,
  }) async {
    _requireManagerWrite(
      groupId: groupId,
      recordedByUid: recordedByUid,
      isAuthorizedManager: isAuthorizedManager,
    );
    final trimmedGroup = groupId.trim();
    final normalizedAmount = _validateDeposit(payment);
    final now = DateTime.now();
    final effectiveId = payment.id.trim().isNotEmpty
        ? payment.id.trim()
        : _dataSource.generateDepositId(trimmedGroup);

    final prepared = payment.copyWith(
      id: effectiveId,
      groupId: trimmedGroup,
      memberId: payment.memberId.trim(),
      month: payment.month.trim(),
      amount: normalizedAmount,
      note: payment.note.trim(),
      depositDate: payment.depositDate ?? now,
      recordedBy: recordedByUid.trim(),
      createdAt: payment.createdAt,
      updatedAt: now,
    );

    try {
      await _dataSource.upsertDeposit(
        groupId: trimmedGroup,
        recordedByUid: recordedByUid.trim(),
        payment: prepared,
        now: now,
      );
      return prepared.copyWith(createdAt: prepared.createdAt ?? now);
    } catch (error) {
      if (error is RoleAuthorizationException) rethrow;
      throw FirebaseAuthErrorMapper.map(error);
    }
  }

  Future<Payment> updateDeposit({
    required String groupId,
    required String recordedByUid,
    required bool isAuthorizedManager,
    required Payment updated,
    Payment? existing,
  }) async {
    _requireManagerWrite(
      groupId: groupId,
      recordedByUid: recordedByUid,
      isAuthorizedManager: isAuthorizedManager,
    );
    if (updated.id.trim().isEmpty) {
      throw const RoleAuthorizationException(
        code: 'invalid-deposit',
        message: 'Deposit ID is required to update a record.',
      );
    }
    final trimmedGroup = groupId.trim();
    final normalizedAmount = _validateDeposit(updated);
    final now = DateTime.now();

    final trimmedMember = updated.memberId.trim();
    final trimmedMonth = updated.month.trim();
    final trimmedNote = updated.note.trim();
    final resolvedDate = updated.depositDate ?? existing?.date ?? updated.date;

    // Skip redundant write when nothing actually changed.
    if (existing != null &&
        existing.memberId == trimmedMember &&
        existing.month == trimmedMonth &&
        (existing.amount - normalizedAmount).abs() < 1e-9 &&
        existing.note.trim() == trimmedNote &&
        existing.date.millisecondsSinceEpoch ==
            resolvedDate.millisecondsSinceEpoch) {
      return existing;
    }

    final prepared = updated.copyWith(
      id: updated.id.trim(),
      groupId: trimmedGroup,
      memberId: trimmedMember,
      month: trimmedMonth,
      amount: normalizedAmount,
      note: trimmedNote,
      depositDate: resolvedDate,
      recordedBy: recordedByUid.trim(),
      createdAt:
          existing?.createdAt ?? updated.createdAt ?? existing?.date ?? now,
      updatedAt: now,
    );

    try {
      await _dataSource.upsertDeposit(
        groupId: trimmedGroup,
        recordedByUid: recordedByUid.trim(),
        payment: prepared,
        now: now,
      );
      return prepared;
    } catch (error) {
      if (error is RoleAuthorizationException) rethrow;
      throw FirebaseAuthErrorMapper.map(error);
    }
  }

  Future<void> deleteDeposit({
    required String groupId,
    required String recordedByUid,
    required bool isAuthorizedManager,
    required String depositId,
  }) async {
    _requireManagerWrite(
      groupId: groupId,
      recordedByUid: recordedByUid,
      isAuthorizedManager: isAuthorizedManager,
    );
    final trimmedId = depositId.trim();
    if (trimmedId.isEmpty) {
      throw const RoleAuthorizationException(
        code: 'invalid-deposit',
        message: 'Deposit ID is required.',
      );
    }
    try {
      await _dataSource.deleteDeposit(
        groupId: groupId.trim(),
        depositId: trimmedId,
      );
    } catch (error) {
      if (error is RoleAuthorizationException) rethrow;
      throw FirebaseAuthErrorMapper.map(error);
    }
  }

  static final RegExp _monthPattern = RegExp(r'^\d{4}-\d{2}$');

  double _validateDeposit(Payment payment) {
    if (payment.memberId.trim().isEmpty) {
      throw const RoleAuthorizationException(
        code: 'invalid-deposit',
        message: 'Select a member for this deposit.',
      );
    }
    if (!_monthPattern.hasMatch(payment.month.trim())) {
      throw const RoleAuthorizationException(
        code: 'invalid-deposit',
        message: 'Valid deposit month (yyyy-MM) is required.',
      );
    }
    final normalized = normalizeAmount(payment.amount);
    if (normalized <= 0 || normalized > maxAllowedAmount) {
      throw const RoleAuthorizationException(
        code: 'invalid-amount',
        message: 'Deposit amount must be greater than zero.',
      );
    }
    return normalized;
  }

  void _requireManagerWrite({
    required String groupId,
    required String recordedByUid,
    required bool isAuthorizedManager,
  }) {
    if (!isAuthorizedManager || recordedByUid.trim().isEmpty) {
      throw const RoleAuthorizationException(
        code: 'permission-denied',
        message: 'Only an authorized Manager can modify deposit records.',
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
