import 'package:flutter/material.dart';
import '../screens/splash_screen.dart';
import '../screens/auth_screen.dart';
import '../screens/dashboard_screen.dart';
import '../screens/room_detail_screen.dart';
import '../screens/add_expense_screen.dart';
import '../screens/monthly_report_screen.dart';

class AppRoutes {
  static const String splash = '/';
  static const String auth = '/auth';
  static const String dashboard = '/dashboard';
  static const String roomDetail = '/room-detail';
  static const String addExpense = '/add-expense';
  static const String monthlyReport = '/monthly-report';

  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case splash:
        return _buildPageRoute(const SplashScreen(), settings);
      case auth:
        return _buildPageRoute(const AuthScreen(), settings);
      case dashboard:
        return _buildPageRoute(const DashboardScreen(), settings);
      case roomDetail:
        final args = settings.arguments as Map<String, dynamic>?;
        return _buildPageRoute(
          RoomDetailScreen(roomId: args?['roomId'] ?? ''),
          settings,
        );
      case addExpense:
        final args = settings.arguments as Map<String, dynamic>?;
        return _buildPageRoute(
          AddExpenseScreen(roomId: args?['roomId'] ?? ''),
          settings,
        );
      case monthlyReport:
        final args = settings.arguments as Map<String, dynamic>?;
        return _buildPageRoute(
          MonthlyReportScreen(
            roomId: args?['roomId'] ?? '',
            roomName: args?['roomName'] ?? '',
          ),
          settings,
        );
      default:
        return _buildPageRoute(const SplashScreen(), settings);
    }
  }

  static PageRouteBuilder _buildPageRoute(Widget page, RouteSettings settings) {
    return PageRouteBuilder(
      settings: settings,
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        const begin = Offset(1.0, 0.0);
        const end = Offset.zero;
        const curve = Curves.easeInOutCubic;
        var tween = Tween(begin: begin, end: end).chain(CurveTween(curve: curve));
        var offsetAnimation = animation.drive(tween);
        return SlideTransition(position: offsetAnimation, child: child);
      },
      transitionDuration: const Duration(milliseconds: 300),
    );
  }
}