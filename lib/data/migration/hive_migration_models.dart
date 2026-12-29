import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:crypto/crypto.dart';

import '../models/mess_models.dart';
import '../models/note_model.dart';

enum MigrationPhaseStatus {
  notStarted('not_started'),
  inProgress('in_progress'),
  verifying('verifying'),
  completed('completed'),
  failed('failed');

  const MigrationPhaseStatus(this.value);

  final String value;

  bool get isCompleted => this == MigrationPhaseStatus.completed;
  bool get isFailed => this == MigrationPhaseStatus.failed;

  static MigrationPhaseStatus fromValue(String? value) {
    final normalized = value?.trim().toLowerCase();
    for (final status in MigrationPhaseStatus.values) {
      if (status.value == normalized) {
        return status;
      }
    }
    return MigrationPhaseStatus.notStarted;
  }
}

class HiveMigrationSnapshot {
  final List<Member> members;
  final List<MealEntry> meals;
  final List<Expense> expenses;
  final List<Payment> payments;
  final List<String> categories;
  final List<Note> notes;
  final List<BazaarScheduleEntry> bazaarSchedule;
  final List<ShoppingItem> shoppingList;
  final DateTime capturedAt;
  final String snapshotHash;

  HiveMigrationSnapshot({
    required List<Member> members,
    required List<MealEntry> meals,
    required List<Expense> expenses,
    required List<Payment> payments,
    required List<String> categories,
    required List<Note> notes,
    required List<BazaarScheduleEntry> bazaarSchedule,
    required List<ShoppingItem> shoppingList,
    required this.capturedAt,
  }) : members = List<Member>.unmodifiable(members),
       meals = List<MealEntry>.unmodifiable(meals),
       expenses = List<Expense>.unmodifiable(expenses),
       payments = List<Payment>.unmodifiable(payments),
       categories = List<String>.unmodifiable(categories),
       notes = List<Note>.unmodifiable(notes),
       bazaarSchedule = List<BazaarScheduleEntry>.unmodifiable(bazaarSchedule),
       shoppingList = List<ShoppingItem>.unmodifiable(shoppingList),
       snapshotHash = _computeHash(
         members: members,
         meals: meals,
         expenses: expenses,
         payments: payments,
         categories: categories,
         notes: notes,
         bazaarSchedule: bazaarSchedule,
         shoppingList: shoppingList,
       );

  int get totalRecordCount =>
      members.length +
      meals.length +
      expenses.length +
      payments.length +
      notes.length +
      bazaarSchedule.length +
      shoppingList.length;

  static String mealDocId(MealEntry entry) => '${entry.date}_${entry.memberId}';

  static String monthKeyFromDate(String date) =>
      date.length >= 7 ? date.substring(0, 7) : date;

  static DateTime resolvePaymentTimestamp(Payment payment) {
    final parsedMs = int.tryParse(payment.id);
    if (parsedMs != null && parsedMs > 0) {
      return DateTime.fromMillisecondsSinceEpoch(parsedMs);
    }
    final parts = payment.month.split('-');
    if (parts.length == 2) {
      final year = int.tryParse(parts[0]);
      final month = int.tryParse(parts[1]);
      if (year != null && month != null && month >= 1 && month <= 12) {
        return DateTime(year, month);
      }
    }
    return DateTime.fromMillisecondsSinceEpoch(0);
  }

  static String _computeHash({
    required List<Member> members,
    required List<MealEntry> meals,
    required List<Expense> expenses,
    required List<Payment> payments,
    required List<String> categories,
    required List<Note> notes,
    required List<BazaarScheduleEntry> bazaarSchedule,
    required List<ShoppingItem> shoppingList,
  }) {
    final canonical = jsonEncode(<String, dynamic>{
      'members': members.map((e) => e.toJson()).toList(),
      'meals': meals.map((e) => e.toJson()).toList(),
      'expenses': expenses.map((e) => e.toJson()).toList(),
      'payments': payments.map((e) => e.toJson()).toList(),
      'categories': categories,
      'notes': notes.map((e) => e.toJson()).toList(),
      'bazaarSchedule': bazaarSchedule.map((e) => e.toJson()).toList(),
      'shoppingList': shoppingList.map((e) => e.toJson()).toList(),
    });
    return sha256.convert(utf8.encode(canonical)).toString();
  }
}

class MigrationStatusModel {
  static const String currentMigrationId = 'hive_v1_to_firestore';

  final String groupId;
  final String migrationId;
  final MigrationPhaseStatus status;
  final String snapshotHash;
  final String? backupFilePath;
  final List<String> completedCollections;
  final Map<String, int> uploadedCounts;
  final bool verified;
  final DateTime startedAt;
  final DateTime? completedAt;
  final DateTime updatedAt;
  final String updatedBy;
  final String? lastError;
  final List<String> errorLog;

  const MigrationStatusModel({
    required this.groupId,
    this.migrationId = currentMigrationId,
    required this.status,
    required this.snapshotHash,
    this.backupFilePath,
    this.completedCollections = const <String>[],
    this.uploadedCounts = const <String, int>{},
    this.verified = false,
    required this.startedAt,
    this.completedAt,
    required this.updatedAt,
    required this.updatedBy,
    this.lastError,
    this.errorLog = const <String>[],
  });

  MigrationStatusModel copyWith({
    MigrationPhaseStatus? status,
    String? snapshotHash,
    String? backupFilePath,
    List<String>? completedCollections,
    Map<String, int>? uploadedCounts,
    bool? verified,
    DateTime? completedAt,
    DateTime? updatedAt,
    String? updatedBy,
    String? lastError,
    bool clearLastError = false,
    List<String>? errorLog,
  }) {
    return MigrationStatusModel(
      groupId: groupId,
      migrationId: migrationId,
      status: status ?? this.status,
      snapshotHash: snapshotHash ?? this.snapshotHash,
      backupFilePath: backupFilePath ?? this.backupFilePath,
      completedCollections: completedCollections ?? this.completedCollections,
      uploadedCounts: uploadedCounts ?? this.uploadedCounts,
      verified: verified ?? this.verified,
      startedAt: startedAt,
      completedAt: completedAt ?? this.completedAt,
      updatedAt: updatedAt ?? this.updatedAt,
      updatedBy: updatedBy ?? this.updatedBy,
      lastError: clearLastError ? null : (lastError ?? this.lastError),
      errorLog: errorLog ?? this.errorLog,
    );
  }

  Map<String, dynamic> toFirestore() => <String, dynamic>{
    'groupId': groupId,
    'migrationId': migrationId,
    'status': status.value,
    'snapshotHash': snapshotHash,
    'backupFilePath': backupFilePath,
    'completedCollections': completedCollections,
    'uploadedCounts': uploadedCounts,
    'verified': verified,
    'startedAt': Timestamp.fromDate(startedAt),
    'completedAt': completedAt == null
        ? null
        : Timestamp.fromDate(completedAt!),
    'updatedAt': Timestamp.fromDate(updatedAt),
    'updatedBy': updatedBy,
    'lastError': lastError,
    'errorLog': errorLog,
  };

  factory MigrationStatusModel.fromMap(Map<String, dynamic> map) {
    final now = DateTime.now();
    final rawCompleted = map['completedCollections'];
    final rawCounts = map['uploadedCounts'];
    final rawErrors = map['errorLog'];

    final parsedCounts = <String, int>{};
    if (rawCounts is Map) {
      rawCounts.forEach((key, value) {
        if (key is String && value is num) {
          parsedCounts[key] = value.toInt();
        }
      });
    }

    return MigrationStatusModel(
      groupId: (map['groupId'] as String?) ?? '',
      migrationId: (map['migrationId'] as String?) ?? currentMigrationId,
      status: MigrationPhaseStatus.fromValue(map['status'] as String?),
      snapshotHash: (map['snapshotHash'] as String?) ?? '',
      backupFilePath: map['backupFilePath'] as String?,
      completedCollections: rawCompleted is List
          ? rawCompleted.whereType<String>().toList()
          : const <String>[],
      uploadedCounts: parsedCounts,
      verified: (map['verified'] as bool?) ?? false,
      startedAt: _parseDateTime(map['startedAt']) ?? now,
      completedAt: _parseDateTime(map['completedAt']),
      updatedAt: _parseDateTime(map['updatedAt']) ?? now,
      updatedBy: (map['updatedBy'] as String?) ?? '',
      lastError: map['lastError'] as String?,
      errorLog: rawErrors is List
          ? rawErrors.whereType<String>().toList()
          : const <String>[],
    );
  }

  static DateTime? _parseDateTime(dynamic value) {
    if (value is Timestamp) return value.toDate();
    if (value is DateTime) return value;
    if (value is String) return DateTime.tryParse(value);
    if (value is int) return DateTime.fromMillisecondsSinceEpoch(value);
    return null;
  }
}

class MigrationVerificationReport {
  final bool isPassed;
  final List<String> mismatches;
  final Map<String, int> hiveCounts;
  final Map<String, int> firestoreCounts;
  final List<String> verifiedMonths;
  final double totalHiveMeals;
  final double totalFirestoreMeals;
  final double totalHiveExpenses;
  final double totalFirestoreExpenses;
  final double totalHiveDeposits;
  final double totalFirestoreDeposits;

  const MigrationVerificationReport({
    required this.isPassed,
    required this.mismatches,
    required this.hiveCounts,
    required this.firestoreCounts,
    required this.verifiedMonths,
    required this.totalHiveMeals,
    required this.totalFirestoreMeals,
    required this.totalHiveExpenses,
    required this.totalFirestoreExpenses,
    required this.totalHiveDeposits,
    required this.totalFirestoreDeposits,
  });
}

class MigrationRunResult {
  final MigrationStatusModel status;
  final MigrationVerificationReport? verificationReport;
  final bool skippedBecauseAlreadyCompleted;
  final int batchesCommitted;

  const MigrationRunResult({
    required this.status,
    this.verificationReport,
    this.skippedBecauseAlreadyCompleted = false,
    this.batchesCommitted = 0,
  });

  bool get isSuccess =>
      status.status.isCompleted && (verificationReport?.isPassed ?? false);
}
