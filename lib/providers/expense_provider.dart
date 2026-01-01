import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';
import '../models/expense.dart';

class ExpenseProvider with ChangeNotifier {
  List<Expense> _expenses = [];
  bool _isLoading = false;
  String? _errorMessage;
  ExpenseCategory? _selectedCategory;

  List<Expense> get expenses => _expenses;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  ExpenseCategory? get selectedCategory => _selectedCategory;

  ExpenseProvider() {
    _loadStaticExpenses();
  }

  void _loadStaticExpenses() {
    _expenses = [
      Expense(
        id: 'exp_001',
        roomId: 'room_001',
        name: 'Monthly Groceries',
        amount: 250.00,
        date: DateTime.now().subtract(const Duration(days: 2)),
        category: ExpenseCategory.groceries,
        paidById: 'user_001',
        paidByName: 'John Doe',
        createdAt: DateTime.now().subtract(const Duration(days: 2)),
      ),
      Expense(
        id: 'exp_002',
        roomId: 'room_001',
        name: 'Electricity Bill',
        amount: 150.00,
        date: DateTime.now().subtract(const Duration(days: 5)),
        category: ExpenseCategory.utilities,
        paidById: 'user_002',
        paidByName: 'Jane Smith',
        createdAt: DateTime.now().subtract(const Duration(days: 5)),
      ),
      Expense(
        id: 'exp_003',
        roomId: 'room_001',
        name: 'Internet Bill',
        amount: 75.00,
        date: DateTime.now().subtract(const Duration(days: 7)),
        category: ExpenseCategory.internet,
        paidById: 'user_003',
        paidByName: 'Mike Johnson',
        createdAt: DateTime.now().subtract(const Duration(days: 7)),
      ),
      Expense(
        id: 'exp_004',
        roomId: 'room_001',
        name: 'House Cleaning',
        amount: 100.00,
        date: DateTime.now().subtract(const Duration(days: 10)),
        category: ExpenseCategory.cleaning,
        paidById: 'user_001',
        paidByName: 'John Doe',
        createdAt: DateTime.now().subtract(const Duration(days: 10)),
      ),
      Expense(
        id: 'exp_005',
        roomId: 'room_001',
        name: 'Pizza Night',
        amount: 45.00,
        date: DateTime.now().subtract(const Duration(days: 3)),
        category: ExpenseCategory.food,
        paidById: 'user_002',
        paidByName: 'Jane Smith',
        createdAt: DateTime.now().subtract(const Duration(days: 3)),
      ),
      Expense(
        id: 'exp_006',
        roomId: 'room_001',
        name: 'Netflix Subscription',
        amount: 15.99,
        date: DateTime.now().subtract(const Duration(days: 1)),
        category: ExpenseCategory.entertainment,
        paidById: 'user_001',
        paidByName: 'John Doe',
        createdAt: DateTime.now().subtract(const Duration(days: 1)),
      ),
      Expense(
        id: 'exp_007',
        roomId: 'room_001',
        name: 'Water Bill',
        amount: 50.00,
        date: DateTime.now().subtract(const Duration(days: 12)),
        category: ExpenseCategory.utilities,
        paidById: 'user_003',
        paidByName: 'Mike Johnson',
        createdAt: DateTime.now().subtract(const Duration(days: 12)),
      ),
      Expense(
        id: 'exp_008',
        roomId: 'room_001',
        name: 'Monthly Rent',
        amount: 500.00,
        date: DateTime.now().subtract(const Duration(days: 15)),
        category: ExpenseCategory.rent,
        paidById: 'user_001',
        paidByName: 'John Doe',
        isLocked: true,
        createdAt: DateTime.now().subtract(const Duration(days: 15)),
      ),
      Expense(
        id: 'exp_009',
        roomId: 'room_002',
        name: 'Groceries',
        amount: 180.00,
        date: DateTime.now().subtract(const Duration(days: 4)),
        category: ExpenseCategory.groceries,
        paidById: 'user_001',
        paidByName: 'John Doe',
        createdAt: DateTime.now().subtract(const Duration(days: 4)),
      ),
      Expense(
        id: 'exp_010',
        roomId: 'room_002',
        name: 'Gas Bill',
        amount: 85.00,
        date: DateTime.now().subtract(const Duration(days: 8)),
        category: ExpenseCategory.utilities,
        paidById: 'user_004',
        paidByName: 'Sarah Wilson',
        createdAt: DateTime.now().subtract(const Duration(days: 8)),
      ),
    ];
  }

  List<Expense> getExpensesByRoom(String roomId) {
    var roomExpenses = _expenses.where((e) => e.roomId == roomId).toList();
    
    if (_selectedCategory != null) {
      roomExpenses = roomExpenses.where((e) => e.category == _selectedCategory).toList();
    }
    
    roomExpenses.sort((a, b) => b.date.compareTo(a.date));
    return roomExpenses;
  }

  Map<ExpenseCategory, double> getExpensesByCategory(String roomId) {
    final roomExpenses = _expenses.where((e) => e.roomId == roomId).toList();
    final Map<ExpenseCategory, double> categoryTotals = {};
    
    for (var expense in roomExpenses) {
      categoryTotals[expense.category] = (categoryTotals[expense.category] ?? 0) + expense.amount;
    }
    
    return categoryTotals;
  }

  Map<String, double> getExpensesByPerson(String roomId) {
    final roomExpenses = _expenses.where((e) => e.roomId == roomId).toList();
    final Map<String, double> personTotals = {};
    
    for (var expense in roomExpenses) {
      personTotals[expense.paidByName] = (personTotals[expense.paidByName] ?? 0) + expense.amount;
    }
    
    return personTotals;
  }

  Map<int, double> getDailyExpenses(String roomId) {
    final now = DateTime.now();
    final roomExpenses = _expenses.where((e) => 
      e.roomId == roomId && 
      e.date.month == now.month && 
      e.date.year == now.year
    ).toList();
    
    final Map<int, double> dailyTotals = {};
    
    for (var expense in roomExpenses) {
      dailyTotals[expense.date.day] = (dailyTotals[expense.date.day] ?? 0) + expense.amount;
    }
    
    return dailyTotals;
  }

  double getTotalExpenses(String roomId) {
    return _expenses
        .where((e) => e.roomId == roomId)
        .fold(0.0, (sum, e) => sum + e.amount);
  }

  Future<void> loadExpenses(String roomId) async {
    _isLoading = true;
    notifyListeners();

    await Future.delayed(const Duration(milliseconds: 300));
    
    _isLoading = false;
    notifyListeners();
  }

  Future<bool> addExpense({
    required String roomId,
    required String name,
    required double amount,
    required DateTime date,
    required ExpenseCategory category,
  }) async {
    _isLoading = true;
    notifyListeners();

    await Future.delayed(const Duration(milliseconds: 500));

    final newExpense = Expense(
      id: 'exp_${const Uuid().v4()}',
      roomId: roomId,
      name: name,
      amount: amount,
      date: date,
      category: category,
      paidById: 'user_001',
      paidByName: 'John Doe',
      createdAt: DateTime.now(),
    );

    _expenses.add(newExpense);
    _isLoading = false;
    notifyListeners();

    return true;
  }

  void setSelectedCategory(ExpenseCategory? category) {
    _selectedCategory = category;
    notifyListeners();
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}