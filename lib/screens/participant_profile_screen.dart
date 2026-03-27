import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';


import '../main.dart';
import '../theme/app_theme.dart';
import 'login_screen.dart';

class ParticipantProfileScreen extends StatelessWidget {
  const ParticipantProfileScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Profile Header
            Center(
              child: Column(
                children: [
                  Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      color: AppTheme.primaryOrange,
                      borderRadius: BorderRadius.circular(40),
                    ),
                    child: Center(
                      child: Text(
                        'RK',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 32,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: 16),
                  Text(
                    'Rajesh Kumar',
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  SizedBox(height: 4),
                  Text(
                    'Participant',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
            SizedBox(height: 32),

            // Personal Information
            Text(
              'Personal Information',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            SizedBox(height: 16),
            _buildInfoCard(
              context,
              icon: Icons.email,
              label: 'Email',
              value: 'rajesh.kumar@university.edu',
              isDarkMode: isDarkMode,
            ),
            SizedBox(height: 12),
            _buildInfoCard(
              context,
              icon: Icons.phone,
              label: 'Phone',
              value: '+91 98765 43210',
              isDarkMode: isDarkMode,
            ),
            SizedBox(height: 12),
            _buildInfoCard(
              context,
              icon: Icons.school,
              label: 'University',
              value: 'Indian Institute of Technology',
              isDarkMode: isDarkMode,
            ),
            SizedBox(height: 12),
            _buildInfoCard(
              context,
              icon: Icons.badge,
              label: 'ID',
              value: 'IIT-2024-00145',
              isDarkMode: isDarkMode,
            ),
            SizedBox(height: 32),

            // Schedule
            Text(
              'Convention Schedule',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            SizedBox(height: 16),
            _buildScheduleItem(
              context,
              date: 'Day 1 - March 20',
              event: 'Registration & Welcome Dinner',
              time: '5:00 PM - 8:00 PM',
              status: 'completed',
              isDarkMode: isDarkMode,
            ),
            SizedBox(height: 12),
            _buildScheduleItem(
              context,
              date: 'Day 2 - March 21',
              event: 'Breakfast',
              time: '8:00 AM - 10:00 AM',
              status: 'upcoming',
              isDarkMode: isDarkMode,
            ),
            SizedBox(height: 12),
            _buildScheduleItem(
              context,
              date: 'Day 2 - March 21',
              event: 'Lunch',
              time: '12:00 PM - 2:00 PM',
              status: 'active',
              isDarkMode: isDarkMode,
            ),
            SizedBox(height: 12),
            _buildScheduleItem(
              context,
              date: 'Day 2 - March 21',
              event: 'Evening Session',
              time: '3:00 PM - 5:00 PM',
              status: 'upcoming',
              isDarkMode: isDarkMode,
            ),
            SizedBox(height: 12),
            _buildScheduleItem(
              context,
              date: 'Day 2 - March 21',
              event: 'Dinner & Networking',
              time: '7:00 PM - 10:00 PM',
              status: 'upcoming',
              isDarkMode: isDarkMode,
            ),
            SizedBox(height: 32),

            // Logout Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () async {
                  final prefs = await SharedPreferences.getInstance();
                  await prefs.remove('userRole');
                  currentUserRole = null;
                  await FirebaseAuth.instance.signOut();
                  if (context.mounted) {
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(builder: (_) => const LoginScreen()),
                    );
                  }
                },
                icon: Icon(Icons.logout),
                label: Text('Logout'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.errorRed,
                  foregroundColor: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoCard(
      BuildContext context, {
        required IconData icon,
        required String label,
        required String value,
        required bool isDarkMode,
      }) {
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDarkMode ? AppTheme.darkSurface : AppTheme.lightSurface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: isDarkMode ? AppTheme.textGrey : Color(0xFFE0E0E0),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Icon(
            icon,
            color: AppTheme.primaryOrange,
            size: 24,
          ),
          SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: AppTheme.textGrey,
                ),
              ),
              SizedBox(height: 4),
              Text(
                value,
                style: Theme.of(context).textTheme.bodyLarge,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildScheduleItem(
      BuildContext context, {
        required String date,
        required String event,
        required String time,
        required String status,
        required bool isDarkMode,
      }) {
    Color statusColor = AppTheme.textGrey;
    IconData statusIcon = Icons.schedule;

    if (status == 'completed') {
      statusColor = AppTheme.successGreen;
      statusIcon = Icons.check_circle;
    } else if (status == 'active') {
      statusColor = AppTheme.primaryOrange;
      statusIcon = Icons.radio_button_checked;
    } else if (status == 'upcoming') {
      statusColor = Color(0xFF1976D2);
      statusIcon = Icons.lock_clock;
    }

    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDarkMode ? AppTheme.darkSurface : AppTheme.lightSurface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: isDarkMode ? AppTheme.textGrey : Color(0xFFE0E0E0),
          width: 1,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            statusIcon,
            color: statusColor,
            size: 24,
          ),
          SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  event,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  date,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppTheme.textGrey,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  time,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppTheme.textGrey,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: statusColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(
              status.toUpperCase(),
              style: TextStyle(
                color: statusColor,
                fontSize: 10,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
