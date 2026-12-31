import '../models/mess_models.dart';
import '../remote/firebase/app_firebase_service.dart';
import '../remote/firebase/firebase_auth_error_mapper.dart';
import '../remote/firebase/firebase_constants.dart';
import 'role_repository.dart';

abstract class ExpenseDataSource {
  bool get isAvailable;

  String generateExpenseId(String groupId);

  Stream<List<Expense>> watchGroupExpenses(String groupId);

  Stream<List<Expense>> watchMonthExpenses(String groupId, String monthKey);

  Stream<List<Expense>> watchDailyExpenses(String groupId, String date);

  Future<void> upsertExpense({
    required String groupId,
    required String recordedByUid,
    required Expense expense,
    required DateTime now,
  });

  Future<void> deleteExpense({
    required String groupId,
    required String expenseId,
  });
}

abstract class OneTimeExpenseDataSource implements ExpenseDataSource {
  Future<List<Expense>> fetchMonthExpenses(String groupId, String monthKey);
}

class FirestoreExpenseDataSource implements OneTimeExpenseDataSource {
  FirestoreExpenseDataSource({AppFirebaseService? firebaseService})
    : _firebaseService = firebaseService ?? AppFirebaseService.instance;

  final AppFirebaseService _firebaseService;

  @override
  bool get isAvailable => _firebaseService.isInitialized;

  @override
  String generateExpenseId(String groupId) =>
      _firebaseService.groupExpensesCollection(groupId).doc().id;

  @override
  Stream<List<Expense>> watchGroupExpenses(String groupId) {
    return _firebaseService
        .typedGroupExpensesCollection(groupId)
        .snapshots()
        .map((snap) => snap.docs.map((doc) => doc.data()).toList());
  }

  @override
  Stream<List<Expense>> watchMonthExpenses(String groupId, String monthKey) {
    return _firebaseService
        .typedGroupExpensesCollection(groupId)
        .where(FirebaseConstants.fieldMonthKey, isEqualTo: monthKey)
        .snapshots()
        .map((snap) => snap.docs.map((doc) => doc.data()).toList());
  }

  @override
  Stream<List<Expense>> watchDailyExpenses(String groupId, String date) {
    return _firebaseService
        .typedGroupExpensesCollection(groupId)
        .where(FirebaseConstants.fieldDate, isEqualTo: date)
        .snapshots()
        .map((snap) => snap.docs.map((doc) => doc.data()).toList());
  }

  @override
  Future<List<Expense>> fetchMonthExpenses(
    String groupId,
    String monthKey,
  ) async {
    final snap = await _firebaseService
        .typedGroupExpensesCollection(groupId)
        .where(FirebaseConstants.fieldMonthKey, isEqualTo: monthKey)
        .get();
    return snap.docs.map((doc) => doc.data()).toList();
  }

  @override
  Future<void> upsertExpense({
    required String groupId,
    required String recordedByUid,
    required Expense expense,
    required DateTime now,
  }) async {
    await _firebaseService
        .groupExpenseDoc(groupId, expense.id)
        .set(
          expense.toFirestore(
            groupId: groupId,
            recordedBy: recordedByUid,
            now: now,
            useServerTimestamps: true,
          ),
        );
  }

  @override
  Future<void> deleteExpense({
    required String groupId,
    required String expenseId,
  }) async {
    await _firebaseService.groupExpenseDoc(groupId, expenseId).delete();
  }
}

/// Active Firestore source of truth for group expense records (`groups/{groupId}/expenses`).
class ExpenseRepository {
  ExpenseRepository({
    ExpenseDataSource? dataSource,
    AppFirebaseService? firebaseService,
  }) : _dataSource =
           dataSource ??
           FirestoreExpenseDataSource(firebaseService: firebaseService);

  final ExpenseDataSource _dataSource;

  bool get isAvailable => _dataSource.isAvailable;

  static const double maxAllowedAmount = 100000000.0;

  static double normalizeAmount(double amount) {
    if (!amount.isFinite) return 0.0;
    return (amount * 100).roundToDouble() / 100.0;
  }

  Future<List<Expense>> fetchMonthExpenses({
    required String groupId,
    required String monthKey,
  }) async {
    final trimmedGroup = groupId.trim();
    final trimmedMonth = monthKey.trim();
    if (!_dataSource.isAvailable ||
        trimmedGroup.isEmpty ||
        trimmedMonth.isEmpty) {
      return const <Expense>[];
    }
    try {
      if (_dataSource is OneTimeExpenseDataSource) {
        return await _dataSource.fetchMonthExpenses(trimmedGroup, trimmedMonth);
      }
      return await _dataSource
          .watchMonthExpenses(trimmedGroup, trimmedMonth)
          .first;
    } catch (error) {
      throw FirebaseAuthErrorMapper.map(error);
    }
  }

  Stream<List<Expense>> watchGroupExpenses({required String groupId}) {
    final trimmed = groupId.trim();
    if (!_dataSource.isAvailable || trimmed.isEmpty) {
      return Stream<List<Expense>>.value(const <Expense>[]);
    }
    return _dataSource.watchGroupExpenses(trimmed);
  }

  Stream<List<Expense>> watchMonthExpenses({
    required String groupId,
    required String monthKey,
  }) {
    final trimmedGroup = groupId.trim();
    final trimmedMonth = monthKey.trim();
    if (!_dataSource.isAvailable ||
        trimmedGroup.isEmpty ||
        trimmedMonth.isEmpty) {
      return Stream<List<Expense>>.value(const <Expense>[]);
    }
    return _dataSource.watchMonthExpenses(trimmedGroup, trimmedMonth);
  }

  Stream<List<Expense>> watchDailyExpenses({
    required String groupId,
    required String date,
  }) {
    final trimmedGroup = groupId.trim();
    final trimmedDate = date.trim();
    if (!_dataSource.isAvailable ||
        trimmedGroup.isEmpty ||
        trimmedDate.isEmpty) {
      return Stream<List<Expense>>.value(const <Expense>[]);
    }
    return _dataSource.watchDailyExpenses(trimmedGroup, trimmedDate);
  }

  Future<Expense> addExpense({
    required String groupId,
    required String recordedByUid,
    required bool isAuthorizedManager,
    required Expense expense,
  }) async {
    _requireManagerWrite(
      groupId: groupId,
      recordedByUid: recordedByUid,
      isAuthorizedManager: isAuthorizedManager,
    );
    final trimmedGroup = groupId.trim();
    final normalizedAmount = _validateExpense(expense);
    final now = DateTime.now();
    final effectiveId = expense.id.trim().isNotEmpty
        ? expense.id.trim()
        : _dataSource.generateExpenseId(trimmedGroup);

    final prepared = expense.copyWith(
      id: effectiveId,
      groupId: trimmedGroup,
      date: expense.date.trim(),
      amount: normalizedAmount,
      category: expense.category.trim(),
      memberId: expense.memberId.trim(),
      note: expense.note.trim(),
      recordedBy: recordedByUid.trim(),
      createdAt: expense.createdAt,
      updatedAt: now,
    );

    try {
      await _dataSource.upsertExpense(
        groupId: trimmedGroup,
        recordedByUid: recordedByUid.trim(),
        expense: prepared,
        now: now,
      );
      return prepared.copyWith(createdAt: prepared.createdAt ?? now);
    } catch (error) {
      if (error is RoleAuthorizationException) rethrow;
      throw FirebaseAuthErrorMapper.map(error);
    }
  }

  Future<Expense> updateExpense({
    required String groupId,
    required String recordedByUid,
    required bool isAuthorizedManager,
    required Expense updated,
    Expense? existing,
  }) async {
    _requireManagerWrite(
      groupId: groupId,
      recordedByUid: recordedByUid,
      isAuthorizedManager: isAuthorizedManager,
    );
    if (updated.id.trim().isEmpty) {
      throw const RoleAuthorizationException(
        code: 'invalid-expense',
        message: 'Expense ID is required to update a record.',
      );
    }
    final trimmedGroup = groupId.trim();
    final normalizedAmount = _validateExpense(updated);
    final now = DateTime.now();

    final trimmedDate = updated.date.trim();
    final trimmedCategory = updated.category.trim();
    final trimmedMember = updated.memberId.trim();
    final trimmedNote = updated.note.trim();

    // Skip redundant write when nothing actually changed.
    if (existing != null &&
        existing.date == trimmedDate &&
        existing.category == trimmedCategory &&
        existing.memberId == trimmedMember &&
        existing.note.trim() == trimmedNote &&
        (existing.amount - normalizedAmount).abs() < 1e-9) {
      return existing;
    }

    final prepared = updated.copyWith(
      id: updated.id.trim(),
      groupId: trimmedGroup,
      date: trimmedDate,
      amount: normalizedAmount,
      category: trimmedCategory,
      memberId: trimmedMember,
      note: trimmedNote,
      recordedBy: recordedByUid.trim(),
      createdAt: existing?.createdAt ?? updated.createdAt ?? now,
      updatedAt: now,
    );

    try {
      await _dataSource.upsertExpense(
        groupId: trimmedGroup,
        recordedByUid: recordedByUid.trim(),
        expense: prepared,
        now: now,
      );
      return prepared;
    } catch (error) {
      if (error is RoleAuthorizationException) rethrow;
      throw FirebaseAuthErrorMapper.map(error);
    }
  }

  Future<void> deleteExpense({
    required String groupId,
    required String recordedByUid,
    required bool isAuthorizedManager,
    required String expenseId,
  }) async {
    _requireManagerWrite(
      groupId: groupId,
      recordedByUid: recordedByUid,
      isAuthorizedManager: isAuthorizedManager,
    );
    final trimmedId = expenseId.trim();
    if (trimmedId.isEmpty) {
      throw const RoleAuthorizationException(
        code: 'invalid-expense',
        message: 'Expense ID is required.',
      );
    }
    try {
      await _dataSource.deleteExpense(
        groupId: groupId.trim(),
        expenseId: trimmedId,
      );
    } catch (error) {
      if (error is RoleAuthorizationException) rethrow;
      throw FirebaseAuthErrorMapper.map(error);
    }
  }

  static final RegExp _datePattern = RegExp(r'^\d{4}-\d{2}-\d{2}$');

  double _validateExpense(Expense expense) {
    if (!_datePattern.hasMatch(expense.date.trim())) {
      throw const RoleAuthorizationException(
        code: 'invalid-expense',
        message: 'Valid expense date (yyyy-MM-dd) is required.',
      );
    }
    if (expense.category.trim().isEmpty) {
      throw const RoleAuthorizationException(
        code: 'invalid-expense',
        message: 'Select an expense category.',
      );
    }
    final normalized = normalizeAmount(expense.amount);
    if (normalized <= 0 || normalized > maxAllowedAmount) {
      throw const RoleAuthorizationException(
        code: 'invalid-amount',
        message: 'Expense amount must be greater than zero.',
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
        message: 'Only an authorized Manager can modify expense records.',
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
