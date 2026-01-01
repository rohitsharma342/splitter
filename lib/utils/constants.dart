class AppConstants {
  static const String appName = 'Splitter';
  static const String appTagline = 'Split expenses, not friendships';
  static const String madeWith = 'Made With BrainBox';
  
  static const int defaultMonthlyStartDate = 1;
  static const int inviteCodeLength = 6;
  static const int minPasswordLength = 6;
  static const int minNameLength = 2;
  
  static const Duration splashDuration = Duration(seconds: 3);
  static const Duration animationDuration = Duration(milliseconds: 300);
  static const Duration snackBarDuration = Duration(seconds: 3);
  
  static const double defaultPadding = 20.0;
  static const double smallPadding = 8.0;
  static const double mediumPadding = 16.0;
  static const double largePadding = 24.0;
  
  static const double borderRadiusSmall = 8.0;
  static const double borderRadiusMedium = 12.0;
  static const double borderRadiusLarge = 16.0;
  static const double borderRadiusXLarge = 24.0;
  
  static const List<String> expenseCategories = [
    'Groceries',
    'Utilities',
    'Rent',
    'Internet',
    'Cleaning',
    'Entertainment',
    'Food',
    'Transportation',
    'Other',
  ];
}