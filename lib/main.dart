import 'package:fipi_convention/routes/routes.dart';
import 'package:fipi_convention/screens/login_screen.dart';
import 'package:fipi_convention/screens/organizer_event_selector_screen.dart';
import 'package:fipi_convention/screens/participant_dashboard_screen.dart';

import 'package:fipi_convention/theme/app_theme.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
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

// Add this at the top of main.dart, outside any class
final ValueNotifier<String?> userRoleNotifier = ValueNotifier<String?>(null);

class MyApp extends StatelessWidget {
  final bool isLoggedIn;
  const MyApp({required this.isLoggedIn, super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'FIPI Convention',
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.system,
      home: isLoggedIn
          ? (currentUserRole == 'organizer'
          ? const OrganizerEventSelectorScreen()
          : const ParticipantDashboardScreen())
          : const LoginScreen(),
      routes: AppRoutes.getRoutes(),
      debugShowCheckedModeBanner: false,
    );
  }
}
