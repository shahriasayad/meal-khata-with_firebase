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
  final String date;
  final double amount;
  final String category;
  final String memberId;
  final String note;

  const Expense({
    required this.id,
    required this.date,
    required this.amount,
    required this.category,
    this.memberId = '',
    this.note = '',
  });

  Expense copyWith({
    String? date,
    double? amount,
    String? category,
    String? memberId,
    String? note,
  }) => Expense(
    id: id,
    date: date ?? this.date,
    amount: amount ?? this.amount,
    category: category ?? this.category,
    memberId: memberId ?? this.memberId,
    note: note ?? this.note,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'date': date,
    'amount': amount,
    'category': category,
    'memberId': memberId,
    'note': note,
  };

  factory Expense.fromJson(Map<String, dynamic> json) => Expense(
    id: json['id'] as String,
    date: json['date'] as String,
    amount: (json['amount'] as num).toDouble(),
    category: json['category'] as String,
    memberId: (json['memberId'] as String?) ?? '',
    note: (json['note'] as String?) ?? '',
  );
}

class Payment {
  final String id;
  final String memberId;
  final String month;
  final double amount;
  final String note;

  DateTime get date => DateTime.fromMillisecondsSinceEpoch(int.parse(id));

  const Payment({
    required this.id,
    required this.memberId,
    required this.month,
    required this.amount,
    this.note = '',
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'memberId': memberId,
    'month': month,
    'amount': amount,
    'note': note,
  };

  factory Payment.fromJson(Map<String, dynamic> json) => Payment(
    id: json['id'] as String,
    memberId: json['memberId'] as String,
    month: json['month'] as String,
    amount: (json['amount'] as num).toDouble(),
    note: (json['note'] as String?) ?? '',
  );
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
