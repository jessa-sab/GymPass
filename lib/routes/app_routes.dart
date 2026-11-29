import 'package:flutter/material.dart';

import '../ui/pages/add_class_page.dart';
import '../ui/pages/auth_gate.dart';
import '../ui/pages/register_page.dart';

/// Named routes. Home, Classes, Scan and History are tabs inside MainShell,
/// so they are not separate routes; AuthGate decides between Login and MainShell.
class AppRoutes {
  AppRoutes._();

  static const String root = '/';
  static const String register = '/register';
  static const String addClass = '/add-class';

  static Map<String, WidgetBuilder> get routes => {
        root: (_) => const AuthGate(),
        register: (_) => const RegisterPage(),
        addClass: (_) => const AddClassPage(),
      };
}
