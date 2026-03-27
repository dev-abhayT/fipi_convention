import 'package:fipi_convention/routes/routes.dart';
import 'package:fipi_convention/screens/login_screen.dart';
import 'package:fipi_convention/screens/organizer_event_selector_screen.dart';
import 'package:fipi_convention/screens/participant_dashboard_screen.dart';

import 'package:fipi_convention/theme/app_theme.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'firebase_options.dart';

String? currentUserRole;
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform);

  final prefs = await SharedPreferences.getInstance();
  currentUserRole = prefs.getString('userRole');
  final user = FirebaseAuth.instance.currentUser;
  runApp(MyApp(isLoggedIn: user != null && currentUserRole != null));
}

final ValueNotifier<String?> userRoleNotifier = ValueNotifier<String?>(null);

class MyApp extends StatelessWidget {
  final bool isLoggedIn;
  const MyApp({required this.isLoggedIn, super.key});

  Widget _getHomeScreen() {
    if (!isLoggedIn) return const LoginScreen();
    // On web, always show participant dashboard (organizer uses the Android app)
    if (kIsWeb) return const ParticipantDashboardScreen();
    // On mobile, route based on role
    if (currentUserRole == 'organizer') {
      return const OrganizerEventSelectorScreen();
    }
    return const ParticipantDashboardScreen();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'FIPI Convention',
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.system,
      home: kIsWeb ? _MobileOnlyWrapper(child: _getHomeScreen()) : _getHomeScreen(),
      routes: AppRoutes.getRoutes(),
      debugShowCheckedModeBanner: false,
    );
  }
}

/// Wraps the app content to show a "use phone" message on wide screens.
class _MobileOnlyWrapper extends StatelessWidget {
  final Widget child;
  const _MobileOnlyWrapper({required this.child});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth > 600) {
          return Scaffold(
            backgroundColor: Theme.of(context).scaffoldBackgroundColor,
            body: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.phone_android, size: 64, color: AppTheme.primaryOrange),
                  const SizedBox(height: 24),
                  Text(
                    'Please open this on your phone',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'This app is designed for mobile devices only.',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppTheme.textGrey,
                    ),
                  ),
                ],
              ),
            ),
          );
        }
        return child;
      },
    );
  }
}
