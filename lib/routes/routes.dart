import 'package:flutter/material.dart';


import '../screens/login_screen.dart';
import '../screens/organizer_event_selector_screen.dart';
import '../screens/participant_dashboard_screen.dart';

class AppRoutes {
  static const String login = '/login';
  static const String participantDashboard = '/participant-dashboard';
  static const String organizerEventSelector = '/organizer-event-selector';

  static Map<String, WidgetBuilder> getRoutes() {
    return {
      login: (context) => const LoginScreen(),
      participantDashboard: (context) => const ParticipantDashboardScreen(),
      organizerEventSelector: (context) => const OrganizerEventSelectorScreen(),
    };
  }
}
