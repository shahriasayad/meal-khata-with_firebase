import 'package:cloud_firestore/cloud_firestore.dart';

class Member {
  final String id;
  final String name;

  const Member({required this.id, required this.name});

  Member copyWith({String? name}) => Member(id: id, name: name ?? this.name);

  Map<String, dynamic> toJson() => {'id': id, 'name': name};

  factory Member.fromJson(Map<String, dynamic> json) =>
      Member(id: json['id'] as String, name: json['name'] as String);
}

class MealEntry {
  final String? id;
  final String? groupId;
  final String memberId;
  final String date;
  final double meals;
  final String? recordedBy;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const MealEntry({
    this.id,
    this.groupId,
    required this.memberId,
    required this.date,
    required this.meals,
    this.recordedBy,
    this.createdAt,
    this.updatedAt,
  });

  String get recordId =>
      (id != null && id!.isNotEmpty) ? id! : '${date}_$memberId';

  String get monthKey => date.length >= 7 ? date.substring(0, 7) : date;

  MealEntry copyWith({
    String? id,
    String? groupId,
    String? memberId,
    String? date,
    double? meals,
    String? recordedBy,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => MealEntry(
    id: id ?? this.id,
    groupId: groupId ?? this.groupId,
    memberId: memberId ?? this.memberId,
    date: date ?? this.date,
    meals: meals ?? this.meals,
    recordedBy: recordedBy ?? this.recordedBy,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );

  Map<String, dynamic> toJson() => {
    'memberId': memberId,
    'date': date,
    'meals': meals,
  };

  Map<String, dynamic> toFirestore({
    required String groupId,
    required String recordedBy,
    DateTime? now,
  }) {
    final timestamp = now ?? DateTime.now();
    return <String, dynamic>{
      'id': recordId,
      'groupId': groupId,
      'userId': memberId,
      'date': date,
      'monthKey': monthKey,
      'meals': meals,
      'recordedBy': recordedBy,
      'createdAt': Timestamp.fromDate(createdAt ?? timestamp),
      'updatedAt': Timestamp.fromDate(updatedAt ?? timestamp),
    };
  }

  factory MealEntry.fromJson(Map<String, dynamic> json) => MealEntry(
    id: json['id'] as String?,
    groupId: json['groupId'] as String?,
    memberId: ((json['memberId'] ?? json['userId']) as String?) ?? '',
    date: (json['date'] as String?) ?? '',
    meals: ((json['meals'] as num?) ?? 0).toDouble(),
    recordedBy: json['recordedBy'] as String?,
    createdAt: _parseOptionalDateTime(json['createdAt']),
    updatedAt: _parseOptionalDateTime(json['updatedAt']),
  );

  factory MealEntry.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? const <String, dynamic>{};
    final parentGroupId = doc.reference.parent.parent?.id;
    return MealEntry(
      id: doc.id,
      groupId: (data['groupId'] as String?) ?? parentGroupId,
      memberId: ((data['userId'] ?? data['memberId']) as String?) ?? '',
      date: (data['date'] as String?) ?? '',
      meals: ((data['meals'] as num?) ?? 0).toDouble(),
      recordedBy: data['recordedBy'] as String?,
      createdAt: _parseOptionalDateTime(data['createdAt']),
      updatedAt: _parseOptionalDateTime(data['updatedAt']),
    );
  }

  static DateTime? _parseOptionalDateTime(dynamic value) {
    if (value is Timestamp) return value.toDate();
    if (value is DateTime) return value;
    if (value is String) return DateTime.tryParse(value);
    if (value is int) return DateTime.fromMillisecondsSinceEpoch(value);
    return null;
  }
}

class Expense {
  final String id;
  final String? groupId;
  final String date;
  final double amount;
  final String category;
  final String memberId;
  final String note;
  final String? recordedBy;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const Expense({
    required this.id,
    this.groupId,
    required this.date,
    required this.amount,
    required this.category,
    this.memberId = '',
    this.note = '',
    this.recordedBy,
    this.createdAt,
    this.updatedAt,
  });

  String get monthKey => date.length >= 7 ? date.substring(0, 7) : date;

  Expense copyWith({
    String? id,
    String? groupId,
    String? date,
    double? amount,
    String? category,
    String? memberId,
    String? note,
    String? recordedBy,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => Expense(
    id: id ?? this.id,
    groupId: groupId ?? this.groupId,
    date: date ?? this.date,
    amount: amount ?? this.amount,
    category: category ?? this.category,
    memberId: memberId ?? this.memberId,
    note: note ?? this.note,
    recordedBy: recordedBy ?? this.recordedBy,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'date': date,
    'amount': amount,
    'category': category,
    'memberId': memberId,
    'note': note,
  };

  Map<String, dynamic> toFirestore({
    required String groupId,
    required String recordedBy,
    DateTime? now,
    bool useServerTimestamps = false,
  }) {
    final timestamp = now ?? DateTime.now();
    return <String, dynamic>{
      'id': id,
      'groupId': groupId,
      'paidByUserId': memberId,
      'date': date,
      'monthKey': monthKey,
      'amount': amount,
      'category': category,
      'note': note,
      'recordedBy': recordedBy,
      'createdAt': createdAt != null
          ? Timestamp.fromDate(createdAt!)
          : (useServerTimestamps
                ? FieldValue.serverTimestamp()
                : Timestamp.fromDate(timestamp)),
      'updatedAt': useServerTimestamps
          ? FieldValue.serverTimestamp()
          : Timestamp.fromDate(updatedAt ?? timestamp),
    };
  }

  factory Expense.fromJson(Map<String, dynamic> json) => Expense(
    id: (json['id'] as String?) ?? '',
    groupId: json['groupId'] as String?,
    date: (json['date'] as String?) ?? '',
    amount: ((json['amount'] as num?) ?? 0).toDouble(),
    category: (json['category'] as String?) ?? '',
    memberId: ((json['paidByUserId'] ?? json['memberId']) as String?) ?? '',
    note: (json['note'] as String?) ?? '',
    recordedBy: json['recordedBy'] as String?,
    createdAt: _parseOptionalTimestamp(json['createdAt']),
    updatedAt: _parseOptionalTimestamp(json['updatedAt']),
  );

  factory Expense.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? const <String, dynamic>{};
    final parentGroupId = doc.reference.parent.parent?.id;
    return Expense(
      id: doc.id,
      groupId: (data['groupId'] as String?) ?? parentGroupId,
      date: (data['date'] as String?) ?? '',
      amount: ((data['amount'] as num?) ?? 0).toDouble(),
      category: (data['category'] as String?) ?? '',
      memberId: ((data['paidByUserId'] ?? data['memberId']) as String?) ?? '',
      note: (data['note'] as String?) ?? '',
      recordedBy: data['recordedBy'] as String?,
      createdAt: _parseOptionalTimestamp(data['createdAt']),
      updatedAt: _parseOptionalTimestamp(data['updatedAt']),
    );
  }
}

class Payment {
  final String id;
  final String? groupId;
  final String memberId;
  final String month;
  final double amount;
  final String note;
  final DateTime? depositDate;
  final String? recordedBy;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  DateTime get date {
    if (depositDate != null) return depositDate!;
    if (createdAt != null) return createdAt!;
    final millis = int.tryParse(id);
    if (millis != null) {
      return DateTime.fromMillisecondsSinceEpoch(millis);
    }
    return DateTime.fromMillisecondsSinceEpoch(0);
  }

  String get dateKey {
    final d = date;
    final y = d.year.toString().padLeft(4, '0');
    final m = d.month.toString().padLeft(2, '0');
    final day = d.day.toString().padLeft(2, '0');
    return '$y-$m-$day';
  }

  const Payment({
    required this.id,
    this.groupId,
    required this.memberId,
    required this.month,
    required this.amount,
    this.note = '',
    this.depositDate,
    this.recordedBy,
    this.createdAt,
    this.updatedAt,
  });

  Payment copyWith({
    String? id,
    String? groupId,
    String? memberId,
    String? month,
    double? amount,
    String? note,
    DateTime? depositDate,
    String? recordedBy,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => Payment(
    id: id ?? this.id,
    groupId: groupId ?? this.groupId,
    memberId: memberId ?? this.memberId,
    month: month ?? this.month,
    amount: amount ?? this.amount,
    note: note ?? this.note,
    depositDate: depositDate ?? this.depositDate,
    recordedBy: recordedBy ?? this.recordedBy,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'memberId': memberId,
    'month': month,
    'amount': amount,
    'note': note,
  };

  Map<String, dynamic> toFirestore({
    required String groupId,
    required String recordedBy,
    DateTime? now,
    bool useServerTimestamps = false,
  }) {
    final timestamp = now ?? DateTime.now();
    final effectiveDepositDate = depositDate ?? createdAt ?? date;
    return <String, dynamic>{
      'id': id,
      'groupId': groupId,
      'userId': memberId,
      'monthKey': month,
      'depositDate': Timestamp.fromDate(effectiveDepositDate),
      'amount': amount,
      'note': note,
      'recordedBy': recordedBy,
      'createdAt': createdAt != null
          ? Timestamp.fromDate(createdAt!)
          : (useServerTimestamps
                ? FieldValue.serverTimestamp()
                : Timestamp.fromDate(timestamp)),
      'updatedAt': useServerTimestamps
          ? FieldValue.serverTimestamp()
          : Timestamp.fromDate(updatedAt ?? timestamp),
    };
  }

  factory Payment.fromJson(Map<String, dynamic> json) => Payment(
    id: (json['id'] as String?) ?? '',
    groupId: json['groupId'] as String?,
    memberId: ((json['userId'] ?? json['memberId']) as String?) ?? '',
    month: ((json['monthKey'] ?? json['month']) as String?) ?? '',
    amount: ((json['amount'] as num?) ?? 0).toDouble(),
    note: (json['note'] as String?) ?? '',
    depositDate: _parseOptionalTimestamp(json['depositDate']),
    recordedBy: json['recordedBy'] as String?,
    createdAt: _parseOptionalTimestamp(json['createdAt']),
    updatedAt: _parseOptionalTimestamp(json['updatedAt']),
  );

  factory Payment.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? const <String, dynamic>{};
    final parentGroupId = doc.reference.parent.parent?.id;
    return Payment(
      id: doc.id,
      groupId: (data['groupId'] as String?) ?? parentGroupId,
      memberId: ((data['userId'] ?? data['memberId']) as String?) ?? '',
      month: ((data['monthKey'] ?? data['month']) as String?) ?? '',
      amount: ((data['amount'] as num?) ?? 0).toDouble(),
      note: (data['note'] as String?) ?? '',
      depositDate: _parseOptionalTimestamp(data['depositDate']),
      recordedBy: data['recordedBy'] as String?,
      createdAt: _parseOptionalTimestamp(data['createdAt']),
      updatedAt: _parseOptionalTimestamp(data['updatedAt']),
    );
  }
}

DateTime? _parseOptionalTimestamp(dynamic value) {
  if (value is Timestamp) return value.toDate();
  if (value is DateTime) return value;
  if (value is String) return DateTime.tryParse(value);
  if (value is int) return DateTime.fromMillisecondsSinceEpoch(value);
  return null;
}

class ShoppingItem {
  final String id;
  final String name;
  final String quantity;
  final bool isCompleted;

  const ShoppingItem({
    required this.id,
    required this.name,
    this.quantity = '',
    this.isCompleted = false,
  });

  ShoppingItem copyWith({
    String? name,
    String? quantity,
    bool? isCompleted,
  }) => ShoppingItem(
    id: id,
    name: name ?? this.name,
    quantity: quantity ?? this.quantity,
    isCompleted: isCompleted ?? this.isCompleted,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'quantity': quantity,
    'isCompleted': isCompleted,
  };

  factory ShoppingItem.fromJson(Map<String, dynamic> json) => ShoppingItem(
    id: json['id'] as String,
    name: json['name'] as String,
    quantity: (json['quantity'] as String?) ?? '',
    isCompleted: (json['isCompleted'] as bool?) ?? false,
  );
}

class BazaarScheduleEntry {
  final String date; // Format: yyyy-MM-dd
  final String memberId;

  const BazaarScheduleEntry({
    required this.date,
    required this.memberId,
  });

  Map<String, dynamic> toJson() => {
    'date': date,
    'memberId': memberId,
  };

  factory BazaarScheduleEntry.fromJson(Map<String, dynamic> json) => BazaarScheduleEntry(
    date: json['date'] as String,
    memberId: json['memberId'] as String,
  );
}
