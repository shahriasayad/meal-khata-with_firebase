import 'package:cloud_firestore/cloud_firestore.dart';

import 'hive_migration_models.dart';

class RemoteMigratedData {
  final Map<String, Map<String, dynamic>> members;
  final Map<String, Map<String, dynamic>> meals;
  final Map<String, Map<String, dynamic>> deposits;
  final Map<String, Map<String, dynamic>> expenses;
  final List<String> categories;
  final Map<String, Map<String, dynamic>> notes;
  final Map<String, Map<String, dynamic>> bazaarSchedule;
  final Map<String, Map<String, dynamic>> shoppingList;

  const RemoteMigratedData({
    required this.members,
    required this.meals,
    required this.deposits,
    required this.expenses,
    required this.categories,
    required this.notes,
    required this.bazaarSchedule,
    required this.shoppingList,
  });
}

class MigrationIntegrityVerifier {
  static const double _epsilon = 1e-6;

  static MigrationVerificationReport verify({
    required String groupId,
    required HiveMigrationSnapshot snapshot,
    required RemoteMigratedData remote,
  }) {
    final mismatches = <String>[];

    // 1. Verify legacy member records (non-destructive: remote may also hold
    //    Firebase Auth Manager/Member docs in addition to migrated Hive IDs)
    final migratedRemoteMembers = <String, Map<String, dynamic>>{};
    for (final member in snapshot.members) {
      final doc = remote.members[member.id];
      if (doc == null) {
        mismatches.add('Missing member record in Firestore: ${member.id}');
        continue;
      }
      migratedRemoteMembers[member.id] = doc;
      if (doc['groupId'] != groupId) {
        mismatches.add('Member ${member.id} has wrong groupId: ${doc['groupId']}');
      }
      if ((doc['displayName'] as String?)?.trim() != member.name.trim()) {
        mismatches.add(
          'Member ${member.id} name mismatch: Hive="${member.name}" vs Firestore="${doc['displayName']}"',
        );
      }
    }

    // 2. Verify meals (counts, IDs, dates, precision, groupId)
    final hiveMealIds = snapshot.meals
        .map(HiveMigrationSnapshot.mealDocId)
        .toSet();
    final remoteMealIds = remote.meals.keys.toSet();
    _compareIdSets('meals', hiveMealIds, remoteMealIds, mismatches);

    double hiveMealsTotal = 0.0;
    double remoteMealsTotal = 0.0;
    for (final entry in snapshot.meals) {
      hiveMealsTotal += entry.meals;
      final id = HiveMigrationSnapshot.mealDocId(entry);
      final doc = remote.meals[id];
      if (doc == null) continue;
      if (doc['groupId'] != groupId) {
        mismatches.add('Meal $id has wrong groupId: ${doc['groupId']}');
      }
      if (doc['date'] != entry.date) {
        mismatches.add('Meal $id date mismatch: ${doc['date']} != ${entry.date}');
      }
      if (doc['userId'] != entry.memberId) {
        mismatches.add(
          'Meal $id memberId mismatch: ${doc['userId']} != ${entry.memberId}',
        );
      }
      final remoteMeals = (doc['meals'] as num?)?.toDouble() ?? double.nan;
      if ((remoteMeals - entry.meals).abs() > _epsilon) {
        mismatches.add(
          'Meal $id count mismatch: Hive=${entry.meals} vs Firestore=$remoteMeals',
        );
      }
    }
    for (final doc in remote.meals.values) {
      remoteMealsTotal += (doc['meals'] as num?)?.toDouble() ?? 0.0;
    }
    if ((hiveMealsTotal - remoteMealsTotal).abs() > _epsilon) {
      mismatches.add(
        'Total meals mismatch: Hive=$hiveMealsTotal vs Firestore=$remoteMealsTotal',
      );
    }

    // 3. Verify deposits (payments -> deposits: counts, IDs, amounts, dates, groupId)
    final hiveDepositIds = snapshot.payments.map((p) => p.id).toSet();
    final remoteDepositIds = remote.deposits.keys.toSet();
    _compareIdSets('deposits', hiveDepositIds, remoteDepositIds, mismatches);

    double hiveDepositsTotal = 0.0;
    double remoteDepositsTotal = 0.0;
    for (final payment in snapshot.payments) {
      hiveDepositsTotal += payment.amount;
      final doc = remote.deposits[payment.id];
      if (doc == null) continue;
      if (doc['groupId'] != groupId) {
        mismatches.add('Deposit ${payment.id} wrong groupId: ${doc['groupId']}');
      }
      if (doc['userId'] != payment.memberId) {
        mismatches.add('Deposit ${payment.id} memberId mismatch.');
      }
      if (doc['monthKey'] != payment.month) {
        mismatches.add(
          'Deposit ${payment.id} month mismatch: ${doc['monthKey']} != ${payment.month}',
        );
      }
      final remoteAmt = (doc['amount'] as num?)?.toDouble() ?? double.nan;
      if ((remoteAmt - payment.amount).abs() > _epsilon) {
        mismatches.add(
          'Deposit ${payment.id} amount mismatch: Hive=${payment.amount} vs Firestore=$remoteAmt',
        );
      }
      final expectedTs = HiveMigrationSnapshot.resolvePaymentTimestamp(payment);
      final actualTs = _parseDateTime(doc['depositDate']);
      if (actualTs == null ||
          actualTs.millisecondsSinceEpoch != expectedTs.millisecondsSinceEpoch) {
        mismatches.add('Deposit ${payment.id} timestamp mismatch.');
      }
    }
    for (final doc in remote.deposits.values) {
      remoteDepositsTotal += (doc['amount'] as num?)?.toDouble() ?? 0.0;
    }
    if ((hiveDepositsTotal - remoteDepositsTotal).abs() > _epsilon) {
      mismatches.add(
        'Total deposits mismatch: Hive=$hiveDepositsTotal vs Firestore=$remoteDepositsTotal',
      );
    }

    // 4. Verify expenses (counts, IDs, amounts, dates, categories, groupId)
    final hiveExpenseIds = snapshot.expenses.map((e) => e.id).toSet();
    final remoteExpenseIds = remote.expenses.keys.toSet();
    _compareIdSets('expenses', hiveExpenseIds, remoteExpenseIds, mismatches);

    double hiveExpensesTotal = 0.0;
    double remoteExpensesTotal = 0.0;
    for (final expense in snapshot.expenses) {
      hiveExpensesTotal += expense.amount;
      final doc = remote.expenses[expense.id];
      if (doc == null) continue;
      if (doc['groupId'] != groupId) {
        mismatches.add('Expense ${expense.id} wrong groupId: ${doc['groupId']}');
      }
      if (doc['date'] != expense.date) {
        mismatches.add('Expense ${expense.id} date mismatch.');
      }
      if (doc['category'] != expense.category) {
        mismatches.add('Expense ${expense.id} category mismatch.');
      }
      if (doc['paidByUserId'] != expense.memberId) {
        mismatches.add('Expense ${expense.id} paidByUserId mismatch.');
      }
      final remoteAmt = (doc['amount'] as num?)?.toDouble() ?? double.nan;
      if ((remoteAmt - expense.amount).abs() > _epsilon) {
        mismatches.add(
          'Expense ${expense.id} amount mismatch: Hive=${expense.amount} vs Firestore=$remoteAmt',
        );
      }
    }
    for (final doc in remote.expenses.values) {
      remoteExpensesTotal += (doc['amount'] as num?)?.toDouble() ?? 0.0;
    }
    if ((hiveExpensesTotal - remoteExpensesTotal).abs() > _epsilon) {
      mismatches.add(
        'Total expenses mismatch: Hive=$hiveExpensesTotal vs Firestore=$remoteExpensesTotal',
      );
    }

    // 5. Verify categories, notes, bazaar schedule, and shopping list
    for (final category in snapshot.categories) {
      if (!remote.categories.contains(category)) {
        mismatches.add('Missing expense category in group settings: $category');
      }
    }

    _compareIdSets(
      'notes',
      snapshot.notes.map((n) => n.id).toSet(),
      remote.notes.keys.toSet(),
      mismatches,
    );
    for (final note in snapshot.notes) {
      final doc = remote.notes[note.id];
      if (doc == null) continue;
      if (doc['groupId'] != groupId) {
        mismatches.add('Note ${note.id} wrong groupId.');
      }
      final remoteCreated = _parseDateTime(doc['createdAt']);
      if (remoteCreated == null ||
          remoteCreated.millisecondsSinceEpoch !=
              note.createdAt.millisecondsSinceEpoch) {
        mismatches.add('Note ${note.id} createdAt mismatch.');
      }
    }

    _compareIdSets(
      'bazaarSchedule',
      snapshot.bazaarSchedule.map((b) => b.date).toSet(),
      remote.bazaarSchedule.keys.toSet(),
      mismatches,
    );
    _compareIdSets(
      'shoppingList',
      snapshot.shoppingList.map((s) => s.id).toSet(),
      remote.shoppingList.keys.toSet(),
      mismatches,
    );

    // 6. Verify monthly meal rates, balances, and report metrics across every month
    final allMonths = <String>{
      ...snapshot.meals.map((e) => HiveMigrationSnapshot.monthKeyFromDate(e.date)),
      ...snapshot.expenses.map((e) => HiveMigrationSnapshot.monthKeyFromDate(e.date)),
      ...snapshot.payments.map((p) => p.month),
    }.toList()
      ..sort();

    for (final monthKey in allMonths) {
      _verifyMonthFinancials(
        monthKey: monthKey,
        snapshot: snapshot,
        remote: remote,
        mismatches: mismatches,
      );
    }

    final hiveCounts = <String, int>{
      'members': snapshot.members.length,
      'meals': snapshot.meals.length,
      'deposits': snapshot.payments.length,
      'expenses': snapshot.expenses.length,
      'categories': snapshot.categories.length,
      'notes': snapshot.notes.length,
      'bazaarSchedule': snapshot.bazaarSchedule.length,
      'shoppingList': snapshot.shoppingList.length,
    };

    final firestoreCounts = <String, int>{
      'members': migratedRemoteMembers.length,
      'meals': remote.meals.length,
      'deposits': remote.deposits.length,
      'expenses': remote.expenses.length,
      'categories': remote.categories.length,
      'notes': remote.notes.length,
      'bazaarSchedule': remote.bazaarSchedule.length,
      'shoppingList': remote.shoppingList.length,
    };

    return MigrationVerificationReport(
      isPassed: mismatches.isEmpty,
      mismatches: List<String>.unmodifiable(mismatches),
      hiveCounts: hiveCounts,
      firestoreCounts: firestoreCounts,
      verifiedMonths: allMonths,
      totalHiveMeals: hiveMealsTotal,
      totalFirestoreMeals: remoteMealsTotal,
      totalHiveExpenses: hiveExpensesTotal,
      totalFirestoreExpenses: remoteExpensesTotal,
      totalHiveDeposits: hiveDepositsTotal,
      totalFirestoreDeposits: remoteDepositsTotal,
    );
  }

  static void _verifyMonthFinancials({
    required String monthKey,
    required HiveMigrationSnapshot snapshot,
    required RemoteMigratedData remote,
    required List<String> mismatches,
  }) {
    final hiveMonthMeals = snapshot.meals
        .where((e) => e.date.startsWith(monthKey))
        .toList();
    final hiveMonthExpenses = snapshot.expenses
        .where((e) => e.date.startsWith(monthKey))
        .toList();
    final hiveMonthDeposits = snapshot.payments
        .where((p) => p.month == monthKey)
        .toList();

    final remoteMonthMeals = remote.meals.values
        .where((doc) => doc['monthKey'] == monthKey)
        .toList();
    final remoteMonthExpenses = remote.expenses.values
        .where((doc) => doc['monthKey'] == monthKey)
        .toList();
    final remoteMonthDeposits = remote.deposits.values
        .where((doc) => doc['monthKey'] == monthKey)
        .toList();

    final hiveTotalMeals = hiveMonthMeals.fold(0.0, (s, e) => s + e.meals);
    final remoteTotalMeals = remoteMonthMeals.fold(
      0.0,
      (s, doc) => s + ((doc['meals'] as num?)?.toDouble() ?? 0.0),
    );

    final hiveTotalExpenses = hiveMonthExpenses.fold(0.0, (s, e) => s + e.amount);
    final remoteTotalExpenses = remoteMonthExpenses.fold(
      0.0,
      (s, doc) => s + ((doc['amount'] as num?)?.toDouble() ?? 0.0),
    );

    final hiveRate = hiveTotalMeals > 0 ? hiveTotalExpenses / hiveTotalMeals : 0.0;
    final remoteRate =
        remoteTotalMeals > 0 ? remoteTotalExpenses / remoteTotalMeals : 0.0;

    if ((hiveRate - remoteRate).abs() > _epsilon) {
      mismatches.add(
        'Month $monthKey meal rate mismatch: Hive=$hiveRate vs Firestore=$remoteRate',
      );
    }

    final hiveActiveDays = hiveMonthMeals.map((e) => e.date).toSet().length;
    final remoteActiveDays =
        remoteMonthMeals.map((d) => d['date'] as String? ?? '').toSet().length;
    if (hiveActiveDays != remoteActiveDays) {
      mismatches.add(
        'Month $monthKey active report days mismatch: Hive=$hiveActiveDays vs Firestore=$remoteActiveDays',
      );
    }

    for (final member in snapshot.members) {
      final hMeals = hiveMonthMeals
          .where((e) => e.memberId == member.id)
          .fold(0.0, (s, e) => s + e.meals);
      final rMeals = remoteMonthMeals
          .where((d) => d['userId'] == member.id)
          .fold(0.0, (s, d) => s + ((d['meals'] as num?)?.toDouble() ?? 0.0));

      final hPaid = hiveMonthDeposits
          .where((p) => p.memberId == member.id)
          .fold(0.0, (s, p) => s + p.amount);
      final rPaid = remoteMonthDeposits
          .where((d) => d['userId'] == member.id)
          .fold(0.0, (s, d) => s + ((d['amount'] as num?)?.toDouble() ?? 0.0));

      final hBalance = (hMeals * hiveRate) - hPaid;
      final rBalance = (rMeals * remoteRate) - rPaid;

      if ((hBalance - rBalance).abs() > _epsilon) {
        mismatches.add(
          'Month $monthKey member ${member.id} balance mismatch: Hive=$hBalance vs Firestore=$rBalance',
        );
      }
    }
  }

  static void _compareIdSets(
    String collection,
    Set<String> expected,
    Set<String> actual,
    List<String> mismatches,
  ) {
    final missing = expected.difference(actual);
    final extra = actual.difference(expected);
    if (missing.isNotEmpty) {
      mismatches.add('Missing $collection IDs in Firestore: ${missing.join(', ')}');
    }
    if (extra.isNotEmpty) {
      mismatches.add('Unexpected extra $collection IDs in Firestore: ${extra.join(', ')}');
    }
  }

  static DateTime? _parseDateTime(dynamic value) {
    if (value is Timestamp) return value.toDate();
    if (value is DateTime) return value;
    if (value is String) return DateTime.tryParse(value);
    if (value is int) return DateTime.fromMillisecondsSinceEpoch(value);
    return null;
  }

  MigrationIntegrityVerifier._();
}
