import 'package:flutter/material.dart';
import 'package:lookapp_pro/features/dashboard/presentation/dashboard_screen.dart';

class AppRouter {
  static Map<String, WidgetBuilder> routes = {
    '/': (context) => const DashboardScreen(),
  };
}
