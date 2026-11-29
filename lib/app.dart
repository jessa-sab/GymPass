import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/constants/app_constants.dart';
import 'providers/auth_provider.dart';
import 'providers/booking_provider.dart';
import 'providers/scan_provider.dart';
import 'routes/app_routes.dart';
import 'services/auth_service.dart';
import 'services/checkin_service.dart';
import 'services/class_service.dart';
import 'services/user_service.dart';
import 'theme/app_theme.dart';

/// Creates the services and providers once and shares them with every screen.
class GymPassApp extends StatelessWidget {
  const GymPassApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        // Services (talk to Firebase).
        Provider(create: (_) => AuthService()),
        Provider(create: (_) => UserService()),
        Provider(create: (_) => ClassService()),
        Provider(create: (_) => CheckinService()),
        // Providers (screen state).
        ChangeNotifierProvider(
          create: (c) => AuthProvider(c.read<AuthService>(), c.read<UserService>()),
        ),
        ChangeNotifierProvider(
          create: (c) => BookingProvider(c.read<ClassService>()),
        ),
        ChangeNotifierProvider(
          create: (c) => ScanProvider(c.read<UserService>(), c.read<CheckinService>()),
        ),
      ],
      child: MaterialApp(
        title: AppConstants.appName,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        initialRoute: AppRoutes.root,
        routes: AppRoutes.routes,
      ),
    );
  }
}
