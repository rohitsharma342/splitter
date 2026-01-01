enum ExpenseCategory {
  groceries,
  utilities,
  rent,
  internet,
  cleaning,
  entertainment,
  food,
  transportation,
  other,
}

extension ExpenseCategoryExtension on ExpenseCategory {
  String get displayName {
    switch (this) {
      case ExpenseCategory.groceries:
        return 'Groceries';
      case ExpenseCategory.utilities:
        return 'Utilities';
      case ExpenseCategory.rent:
        return 'Rent';
      case ExpenseCategory.internet:
        return 'Internet';
      case ExpenseCategory.cleaning:
        return 'Cleaning';
      case ExpenseCategory.entertainment:
        return 'Entertainment';
      case ExpenseCategory.food:
        return 'Food';
      case ExpenseCategory.transportation:
        return 'Transportation';
      case ExpenseCategory.other:
        return 'Other';
    }
  }

  String get icon {
    switch (this) {
      case ExpenseCategory.groceries:
        return '🛒';
      case ExpenseCategory.utilities:
        return '💡';
      case ExpenseCategory.rent:
        return '🏠';
      case ExpenseCategory.internet:
        return '📶';
      case ExpenseCategory.cleaning:
        return '🧹';
      case ExpenseCategory.entertainment:
        return '🎮';
      case ExpenseCategory.food:
        return '🍕';
      case ExpenseCategory.transportation:
        return '🚗';
      case ExpenseCategory.other:
        return '📦';
    }
  }
}

class Expense {
  final String id;
  final String roomId;
  final String name;
  final double amount;
  final DateTime date;
  final ExpenseCategory category;
  final String paidById;
  final String paidByName;
  final bool isLocked;
  final DateTime createdAt;

  Expense({
    required this.id,
    required this.roomId,
    required this.name,
    required this.amount,
    required this.date,
    required this.category,
    required this.paidById,
    required this.paidByName,
    this.isLocked = false,
    required this.createdAt,
  });

  factory Expense.fromJson(Map<String, dynamic> json) {
    return Expense(
      id: json['id'] ?? '',
      roomId: json['roomId'] ?? '',
      name: json['name'] ?? '',
      amount: (json['amount'] ?? 0).toDouble(),
      date: json['date'] != null ? DateTime.parse(json['date']) : DateTime.now(),
      category: ExpenseCategory.values.firstWhere(
        (e) => e.name == json['category'],
        orElse: () => ExpenseCategory.other,
      ),
      paidById: json['paidById'] ?? '',
      paidByName: json['paidByName'] ?? '',
      isLocked: json['isLocked'] ?? false,
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'])
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'roomId': roomId,
      'name': name,
      'amount': amount,
      'date': date.toIso8601String(),
      'category': category.name,
      'paidById': paidById,
      'paidByName': paidByName,
      'isLocked': isLocked,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  Expense copyWith({
    String? id,
    String? roomId,
    String? name,
    double? amount,
    DateTime? date,
    ExpenseCategory? category,
    String? paidById,
    String? paidByName,
    bool? isLocked,
    DateTime? createdAt,
  }) {
    return Expense(
      id: id ?? this.id,
      roomId: roomId ?? this.roomId,
      name: name ?? this.name,
      amount: amount ?? this.amount,
      date: date ?? this.date,
      category: category ?? this.category,
      paidById: paidById ?? this.paidById,
      paidByName: paidByName ?? this.paidByName,
      isLocked: isLocked ?? this.isLocked,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}