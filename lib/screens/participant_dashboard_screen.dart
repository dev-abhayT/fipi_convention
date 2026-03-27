import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import '../main.dart'; // Ensure this points to where your currentUserRole is defined
import '../theme/app_theme.dart';
import 'login_screen.dart';
import 'schedule_screen.dart'; // Make sure this file exists in the same folder

class ParticipantDashboardScreen extends StatefulWidget {
  const ParticipantDashboardScreen({Key? key}) : super(key: key);

  @override
  State<ParticipantDashboardScreen> createState() =>
      _ParticipantDashboardScreenState();
}

class _ParticipantDashboardScreenState extends State<ParticipantDashboardScreen> {
  // Navigation State
  int _selectedIndex = 0;

  // User Data State
  final String _uid = FirebaseAuth.instance.currentUser!.uid;
  String _participantName = '';
  String _participantInstitute = '';
  bool _loadingName = true;

  @override
  void initState() {
    super.initState();
    _loadParticipantName();
  }

  Future<void> _loadParticipantName() async {
    try {
      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(_uid)
          .get();
      if (mounted) {
        setState(() {
          _participantName = doc.get('name') as String? ?? 'Participant';
          _participantInstitute = doc.get('institute') as String? ?? 'Participant Institute';
          _loadingName = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _loadingName = false);
    }
  }

  Stream<Map<String, bool>> _mealStream() {
    return FirebaseFirestore.instance
        .collection('users')
        .doc(_uid)
        .snapshots()
        .map((doc) {
      final meals = doc.get('meals') as Map<String, dynamic>? ?? {};
      return {
        'breakfast': meals['breakfast'] as bool? ?? false,
        'lunch': meals['lunch'] as bool? ?? false,
        'dinner': meals['dinner'] as bool? ?? false,
      };
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      // Only show this specific App Bar on the Dashboard tab
      appBar: _selectedIndex == 0 ? _buildDashboardAppBar(context, isDarkMode) : null,

      // Switch the body based on the selected tab
      body: _selectedIndex == 0
          ? _buildDashboardContent(context, isDarkMode)
          : const ScheduleScreen(),

      // Bottom Navigation Bar
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (index) => setState(() => _selectedIndex = index),
        selectedItemColor: AppTheme.primaryOrange,
        unselectedItemColor: isDarkMode ? Colors.white54 : Colors.black54,
        backgroundColor: isDarkMode ? AppTheme.darkSurface : Colors.white,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.qr_code),
            label: 'My Pass',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.calendar_month),
            label: 'Schedule',
          ),
        ],
      ),
    );
  }

  PreferredSizeWidget _buildDashboardAppBar(BuildContext context, bool isDarkMode) {
    return AppBar(
      title: SizedBox(
        height: 36,
        child: Image.asset(
          isDarkMode
              ? 'assets/images/ism x fipi - dark.png'
              : 'assets/images/ism x fipi - white.png',
          fit: BoxFit.cover,
        ),
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.logout),
          tooltip: 'Sign Out',
          onPressed: () async {
            showDialog(
              context: context,
              barrierDismissible: false,
              builder: (BuildContext dialogContext) {
                final isDialogDark = Theme.of(dialogContext).brightness == Brightness.dark;
                return AlertDialog(
                  backgroundColor: isDialogDark ? AppTheme.darkSurface : Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  title: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.red.withOpacity(0.12),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(Icons.logout, color: Colors.red, size: 24),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Text(
                          "Confirm Logout",
                          style: Theme.of(dialogContext).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: isDialogDark ? Colors.white : Colors.black87,
                          ),
                        ),
                      ),
                    ],
                  ),
                  content: Text(
                    "Are you sure you want to log out of your session?",
                    style: Theme.of(dialogContext).textTheme.bodyMedium?.copyWith(
                      color: isDialogDark ? Colors.white70 : Colors.black87,
                    ),
                  ),
                  actionsPadding: const EdgeInsets.only(right: 20, bottom: 20, top: 10),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.of(dialogContext).pop(),
                      style: TextButton.styleFrom(foregroundColor: AppTheme.textGrey),
                      child: const Text("Cancel", style: TextStyle(fontWeight: FontWeight.w600)),
                    ),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                      ),
                      onPressed: () async {
                        Navigator.of(dialogContext).pop();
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
                      child: const Text("Logout", style: TextStyle(fontWeight: FontWeight.bold)),
                    ),
                  ],
                );
              },
            );
          },
        ),
      ],
    );
  }

  Widget _buildDashboardContent(BuildContext context, bool isDarkMode) {
    if (_loadingName) {
      return const Center(child: CircularProgressIndicator());
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Welcome Header
          Text(
            'Welcome back,',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppTheme.textGrey),
          ),
          const SizedBox(height: 4),
          Text(
            _participantName,
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 4),
          Text(
            _participantInstitute,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 4),
          Text(
            '14th Annual FIPI Student Chapter Convention',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: AppTheme.primaryOrange,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 32),

          // QR Code Card
          Center(
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 24),
              decoration: BoxDecoration(
                color: isDarkMode ? AppTheme.darkSurface : Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.08),
                    blurRadius: 16,
                    offset: const Offset(0, 4),
                  ),
                ],
                border: Border.all(
                  color: isDarkMode ? AppTheme.textGrey.withOpacity(0.2) : const Color(0xFFE0E0E0),
                ),
              ),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: QrImageView(
                      data: _uid,
                      version: QrVersions.auto,
                      size: 200,
                      backgroundColor: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.verified_user, size: 14, color: AppTheme.primaryOrange),
                      const SizedBox(width: 6),
                      Text(
                        'Your Unique Event Pass',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppTheme.textGrey,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Show this QR at the food stall',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppTheme.textGrey),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 28),

          // Meal Status Section
          Text(
            'Meal Status',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 4),
          Text(
            'Your food coupon status for the convention',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppTheme.textGrey),
          ),
          const SizedBox(height: 16),

          // Meal Cards Stream
          StreamBuilder<Map<String, bool>>(
            stream: _mealStream(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              final meals = snapshot.data ?? {'breakfast': false, 'lunch': false, 'dinner': false};

              return Container(
                decoration: BoxDecoration(
                  color: isDarkMode ? AppTheme.darkSurface : Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.06),
                      blurRadius: 12,
                      offset: const Offset(0, 2),
                    ),
                  ],
                  border: Border.all(
                    color: isDarkMode ? AppTheme.textGrey.withOpacity(0.2) : const Color(0xFFE0E0E0),
                  ),
                ),
                child: Column(
                  children: [
                    _buildMealRow(context, meal: 'Breakfast', icon: Icons.breakfast_dining, used: meals['breakfast'] ?? false, isLast: false, isDarkMode: isDarkMode),
                    Divider(height: 1, color: isDarkMode ? AppTheme.textGrey.withOpacity(0.15) : const Color(0xFFEEEEEE)),
                    _buildMealRow(context, meal: 'Lunch', icon: Icons.lunch_dining, used: meals['lunch'] ?? false, isLast: false, isDarkMode: isDarkMode),
                    Divider(height: 1, color: isDarkMode ? AppTheme.textGrey.withOpacity(0.15) : const Color(0xFFEEEEEE)),
                    _buildMealRow(context, meal: 'Dinner', icon: Icons.dinner_dining, used: meals['dinner'] ?? false, isLast: true, isDarkMode: isDarkMode),
                  ],
                ),
              );
            },
          ),
          const SizedBox(height: 24),

          // Maps and Directions
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () => openGoogleMaps(latitude: 23.8140638, longitude: 86.4390276),
              icon: const Icon(Icons.directions),
              label: const Text('Get Directions'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryOrange,
                foregroundColor: Colors.white,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Center(
            child: Text('or', style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppTheme.textGrey)),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () => _showCampusMap(context),
              icon: const Icon(Icons.map),
              label: const Text('Campus Map'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryOrange,
                foregroundColor: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMealRow(BuildContext context, {required String meal, required IconData icon, required bool used, required bool isLast, required bool isDarkMode}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: used ? Colors.green.withOpacity(0.1) : AppTheme.primaryOrange.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: used ? Colors.green : AppTheme.primaryOrange, size: 22),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(meal, style: Theme.of(context).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w600)),
                const SizedBox(height: 2),
                const Text('Convention Tent, GJLT.'),
                const SizedBox(height: 10),
                Text(used ? 'Coupon used' : 'Available to use', style: Theme.of(context).textTheme.bodySmall?.copyWith(color: used ? Colors.green : AppTheme.textGrey)),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: used ? Colors.green.withOpacity(0.1) : AppTheme.primaryOrange.withOpacity(0.1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(used ? Icons.check_circle : Icons.radio_button_unchecked, size: 14, color: used ? Colors.green : AppTheme.primaryOrange),
                const SizedBox(width: 4),
                Text(used ? 'Used' : 'Ready', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: used ? Colors.green : AppTheme.primaryOrange)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> openGoogleMaps({required double latitude, required double longitude}) async {
    final uri = Uri.parse('https://www.google.com/maps/search/?api=1&query=$latitude,$longitude'); // Update to proper coordinates/query if needed
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  void _showCampusMap(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const _CampusMapSheet(),
    );
  }
}

class _CampusMapSheet extends StatelessWidget {
  const _CampusMapSheet();

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return DraggableScrollableSheet(
      initialChildSize: 0.92,
      minChildSize: 0.5,
      maxChildSize: 0.97,
      builder: (_, scrollController) => Container(
        decoration: BoxDecoration(
          color: isDarkMode ? AppTheme.darkSurface : Colors.white,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppTheme.textGrey.withOpacity(0.4),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 8, 12),
              child: Row(
                children: [
                  const Icon(Icons.map, color: AppTheme.primaryOrange),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Campus Map',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
                    ),
                  ),
                  Text('Pinch to zoom', style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppTheme.textGrey)),
                  const SizedBox(width: 8),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(context),
                    color: AppTheme.textGrey,
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: InteractiveViewer(
                minScale: 0.5,
                maxScale: 5.0,
                boundaryMargin: const EdgeInsets.all(20),
                child: Padding(
                  padding: const EdgeInsets.all(8),
                  child: Image.asset(
                    'assets/images/campus_map.jpeg', // Make sure this exists!
                    fit: BoxFit.contain,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}









// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:flutter/material.dart';
// import 'package:qr_flutter/qr_flutter.dart';
// import 'package:shared_preferences/shared_preferences.dart';
// import 'package:url_launcher/url_launcher.dart';
// import '../main.dart';
// import '../theme/app_theme.dart';
// import 'login_screen.dart';
//
// class ParticipantDashboardScreen extends StatefulWidget {
//   const ParticipantDashboardScreen({Key? key}) : super(key: key);
//
//   @override
//   State<ParticipantDashboardScreen> createState() =>
//       _ParticipantDashboardScreenState();
// }
//
// class _ParticipantDashboardScreenState
//     extends State<ParticipantDashboardScreen> {
//   final String _uid = FirebaseAuth.instance.currentUser!.uid;
//   String _participantName = '';
//   String _participantInstitute = '';
//   bool _loadingName = true;
//
//   @override
//   void initState() {
//     super.initState();
//     _loadParticipantName();
//   }
//
//   Future<void> _loadParticipantName() async {
//     try {
//       final doc = await FirebaseFirestore.instance
//           .collection('users')
//           .doc(_uid)
//           .get();
//       if (mounted) {
//         setState(() {
//           _participantName = doc.get('name') as String? ?? 'Participant';
//           _participantInstitute = doc.get('institute') as String? ?? 'Participant Institute';
//           _loadingName = false;
//         });
//       }
//     } catch (e) {
//       if (mounted) setState(() => _loadingName = false);
//     }
//   }
//
//   Stream<Map<String, bool>> _mealStream() {
//     return FirebaseFirestore.instance
//         .collection('users')
//         .doc(_uid)
//         .snapshots()
//         .map((doc) {
//       final meals = doc.get('meals') as Map<String, dynamic>? ?? {};
//       return {
//         'breakfast': meals['breakfast'] as bool? ?? false,
//         'lunch': meals['lunch'] as bool? ?? false,
//         'dinner': meals['dinner'] as bool? ?? false,
//       };
//     });
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final isDarkMode = Theme.of(context).brightness == Brightness.dark;
//
//     return Scaffold(
//       appBar: AppBar(
//         title: SizedBox(
//           height: 36, // Adjust this number to scale the logo up or down!
//           child: Image.asset(
//             Theme.of(context).brightness == Brightness.dark
//                 ? 'assets/images/ism x fipi - dark.png'
//                 : 'assets/images/ism x fipi - white.png',
//             fit: BoxFit.cover,
//           ),
//         ),
//         actions: [
//           IconButton(
//             icon: const Icon(Icons.logout),
//             onPressed: () async {
//               showDialog(
//                 context: context,
//                 barrierDismissible: false,
//                 builder: (BuildContext dialogContext) {
//                   // Re-evaluating theme inside the builder ensures it updates if the system theme changes while open
//                   final isDarkMode = Theme.of(dialogContext).brightness == Brightness.dark;
//
//                   return AlertDialog(
//                     // 1. Match the background color to your app's theme
//                     backgroundColor: isDarkMode ? AppTheme.darkSurface : Colors.white,
//
//                     // 2. Round the corners to match your Meal Cards
//                     shape: RoundedRectangleBorder(
//                       borderRadius: BorderRadius.circular(16),
//                     ),
//
//                     // 3. Create a custom title with a tinted background icon (like your Organizer Badge)
//                     title: Row(
//                       children: [
//                         Container(
//                           padding: const EdgeInsets.all(8),
//                           decoration: BoxDecoration(
//                             color: Colors.red.withOpacity(0.12),
//                             borderRadius: BorderRadius.circular(10),
//                           ),
//                           child: const Icon(
//                             Icons.logout,
//                             color: Colors.red,
//                             size: 24,
//                           ),
//                         ),
//                         const SizedBox(width: 14),
//                         Expanded(
//                           child: Text(
//                             "Confirm Logout",
//                             style: Theme.of(dialogContext).textTheme.titleLarge?.copyWith(
//                               fontWeight: FontWeight.bold,
//                               color: isDarkMode ? Colors.white : Colors.black87,
//                             ),
//                           ),
//                         ),
//                       ],
//                     ),
//
//                     // 4. Style the content text
//                     content: Text(
//                       "Are you sure you want to log out of your session?",
//                       style: Theme.of(dialogContext).textTheme.bodyMedium?.copyWith(
//                         color: isDarkMode ? Colors.white70 : Colors.black87,
//                       ),
//                     ),
//
//                     // 5. Add some padding so the buttons breathe a bit better
//                     actionsPadding: const EdgeInsets.only(right: 20, bottom: 20, top: 10),
//
//                     actions: [
//                       // Cancel Button
//                       TextButton(
//                         onPressed: () => Navigator.of(dialogContext).pop(), // Close dialog
//                         style: TextButton.styleFrom(
//                           foregroundColor: AppTheme.textGrey, // Neutral color for cancel
//                         ),
//                         child: const Text(
//                           "Cancel",
//                           style: TextStyle(fontWeight: FontWeight.w600),
//                         ),
//                       ),
//
//                       // Logout Button
//                       ElevatedButton(
//                         style: ElevatedButton.styleFrom(
//                           backgroundColor: Colors.red,
//                           foregroundColor: Colors.white,
//                           elevation: 0,
//                           shape: RoundedRectangleBorder(
//                             borderRadius: BorderRadius.circular(10),
//                           ),
//                           padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
//                         ),
//                         onPressed: () async {
//                           Navigator.of(dialogContext).pop(); // Close dialog first
//                           final prefs = await SharedPreferences.getInstance();
//                           await prefs.remove('userRole');
//                           currentUserRole = null;
//                           await FirebaseAuth.instance.signOut();
//                           if (context.mounted) {
//                             Navigator.pushReplacement(
//                               context,
//                               MaterialPageRoute(builder: (_) => const LoginScreen()),
//                             );
//                           }
//                         },
//                         child: const Text(
//                           "Logout",
//                           style: TextStyle(fontWeight: FontWeight.bold),
//                         ),
//                       ),
//                     ],
//                   );
//                 },
//               );
//
//             },
//             tooltip: 'Sign Out',
//           ),
//         ],
//       ),
//       body: _loadingName
//           ? const Center(child: CircularProgressIndicator())
//           : SingleChildScrollView(
//         padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             // Welcome Header
//             Text(
//               'Welcome back,',
//               style: Theme.of(context).textTheme.bodyMedium?.copyWith(
//                 color: AppTheme.textGrey,
//               ),
//             ),
//             const SizedBox(height: 4),
//             Text(
//               _participantName,
//               style: Theme.of(context).textTheme.headlineMedium?.copyWith(
//                 fontWeight: FontWeight.w700,
//               ),
//             ),
//             const SizedBox(height: 4),
//             Text(
//               _participantInstitute,
//               style: Theme.of(context).textTheme.bodyMedium?.copyWith(
//                 fontWeight: FontWeight.w500,
//               ),
//             ),
//             const SizedBox(height: 4),
//             Text(
//               '14th Annual FIPI Student Chapter Convention',
//               style: Theme.of(context).textTheme.bodySmall?.copyWith(
//                 color: AppTheme.primaryOrange,
//                 fontWeight: FontWeight.w500,
//               ),
//             ),
//             const SizedBox(height: 32),
//
//             // QR Code Card
//             Center(
//               child: Container(
//                 width: double.infinity,
//                 padding: const EdgeInsets.symmetric(
//                     vertical: 28, horizontal: 24),
//                 decoration: BoxDecoration(
//                   color:
//                   isDarkMode ? AppTheme.darkSurface : Colors.white,
//                   borderRadius: BorderRadius.circular(16),
//                   boxShadow: [
//                     BoxShadow(
//                       color: Colors.black.withOpacity(0.08),
//                       blurRadius: 16,
//                       offset: const Offset(0, 4),
//                     ),
//                   ],
//                   border: Border.all(
//                     color: isDarkMode
//                         ? AppTheme.textGrey.withOpacity(0.2)
//                         : const Color(0xFFE0E0E0),
//                   ),
//                 ),
//                 child: Column(
//                   children: [
//                     Container(
//                       padding: const EdgeInsets.all(16),
//                       decoration: BoxDecoration(
//                         color: Colors.white,
//                         borderRadius: BorderRadius.circular(12),
//                       ),
//                       child: QrImageView(
//                         data: _uid,
//                         version: QrVersions.auto,
//                         size: 200,
//                         backgroundColor: Colors.white,
//                       ),
//                     ),
//                     const SizedBox(height: 16),
//                     Row(
//                       mainAxisAlignment: MainAxisAlignment.center,
//                       children: [
//                         Icon(
//                           Icons.verified_user,
//                           size: 14,
//                           color: AppTheme.primaryOrange,
//                         ),
//                         const SizedBox(width: 6),
//                         Text(
//                           'Your Unique Event Pass',
//                           style: Theme.of(context)
//                               .textTheme
//                               .bodySmall
//                               ?.copyWith(
//                             color: AppTheme.textGrey,
//                             fontWeight: FontWeight.w500,
//                           ),
//                         ),
//                       ],
//                     ),
//                     const SizedBox(height: 6),
//                     Text(
//                       'Show this QR at the food stall',
//                       style:
//                       Theme.of(context).textTheme.bodySmall?.copyWith(
//                         color: AppTheme.textGrey,
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//             const SizedBox(height: 28),
//
//             // Meal Status Section
//             Text(
//               'Meal Status',
//               style: Theme.of(context).textTheme.titleLarge?.copyWith(
//                 fontWeight: FontWeight.w700,
//               ),
//             ),
//             const SizedBox(height: 4),
//             Text(
//               'Your food coupon status for the convention',
//               style: Theme.of(context).textTheme.bodySmall?.copyWith(
//                 color: AppTheme.textGrey,
//               ),
//             ),
//             const SizedBox(height: 16),
//
//             // Meal Cards — real-time stream
//             StreamBuilder<Map<String, bool>>(
//               stream: _mealStream(),
//               builder: (context, snapshot) {
//                 if (snapshot.connectionState ==
//                     ConnectionState.waiting) {
//                   return const Center(
//                       child: CircularProgressIndicator());
//                 }
//                 final meals = snapshot.data ?? {
//                   'breakfast': false,
//                   'lunch': false,
//                   'dinner': false,
//                 };
//
//                 return Container(
//                   decoration: BoxDecoration(
//                     color: isDarkMode
//                         ? AppTheme.darkSurface
//                         : Colors.white,
//                     borderRadius: BorderRadius.circular(16),
//                     boxShadow: [
//                       BoxShadow(
//                         color: Colors.black.withOpacity(0.06),
//                         blurRadius: 12,
//                         offset: const Offset(0, 2),
//                       ),
//                     ],
//                     border: Border.all(
//                       color: isDarkMode
//                           ? AppTheme.textGrey.withOpacity(0.2)
//                           : const Color(0xFFE0E0E0),
//                     ),
//                   ),
//                   child: Column(
//                     children: [
//                       _buildMealRow(
//                         context,
//                         meal: 'Breakfast',
//                         icon: Icons.breakfast_dining,
//                         used: meals['breakfast'] ?? false,
//                         isLast: false,
//                         isDarkMode: isDarkMode,
//                       ),
//                       Divider(
//                         height: 1,
//                         color: isDarkMode
//                             ? AppTheme.textGrey.withOpacity(0.15)
//                             : const Color(0xFFEEEEEE),
//                       ),
//                       _buildMealRow(
//                         context,
//                         meal: 'Lunch',
//                         icon: Icons.lunch_dining,
//                         used: meals['lunch'] ?? false,
//                         isLast: false,
//                         isDarkMode: isDarkMode,
//                       ),
//                       Divider(
//                         height: 1,
//                         color: isDarkMode
//                             ? AppTheme.textGrey.withOpacity(0.15)
//                             : const Color(0xFFEEEEEE),
//                       ),
//                       _buildMealRow(
//                         context,
//                         meal: 'Dinner',
//                         icon: Icons.dinner_dining,
//                         used: meals['dinner'] ?? false,
//                         isLast: true,
//                         isDarkMode: isDarkMode,
//                       ),
//                     ],
//                   ),
//                 );
//               },
//             ),
//             const SizedBox(height: 24),
//             SizedBox(
//               width: double.infinity,
//               child: ElevatedButton.icon(
//
//                 onPressed: () => openGoogleMaps(
//                   latitude: 23.8140638, //23.8140638
//                   longitude: 86.4390276,
//                 ),
//                 icon: const Icon(Icons.directions),
//                 label: const Text('Get Directions'),
//                 style: ElevatedButton.styleFrom(
//                   backgroundColor: AppTheme.primaryOrange,
//                   foregroundColor: Colors.white,
//                 ),
//               ),
//             ),
//             const SizedBox(height: 12),
//             Center(
//               child: Text('or',style: Theme.of(context).textTheme.bodySmall?.copyWith(
//                 color: AppTheme.textGrey,
//               )),
//             ),
//             const SizedBox(height: 12),
//             SizedBox(
//               width: double.infinity,
//               child: ElevatedButton.icon(
//
//                 onPressed: () => _showCampusMap(context),
//                 icon: const Icon(Icons.map),
//                 label: const Text('Campus Map'),
//                 style: ElevatedButton.styleFrom(
//                   backgroundColor: AppTheme.primaryOrange,
//                   foregroundColor: Colors.white,
//                 ),
//               ),
//             ),
//
//
//           ],
//         ),
//       ),
//     );
//   }
//
//   Widget _buildMealRow(
//       BuildContext context, {
//         required String meal,
//         required IconData icon,
//         required bool used,
//         required bool isLast,
//         required bool isDarkMode,
//       }) {
//     return Padding(
//       padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
//       child: Row(
//         children: [
//           Container(
//             width: 44,
//             height: 44,
//             decoration: BoxDecoration(
//               color: used
//                   ? Colors.green.withOpacity(0.1)
//                   : AppTheme.primaryOrange.withOpacity(0.1),
//               borderRadius: BorderRadius.circular(10),
//             ),
//             child: Icon(
//               icon,
//               color: used ? Colors.green : AppTheme.primaryOrange,
//               size: 22,
//             ),
//           ),
//           const SizedBox(width: 16),
//           Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(
//                   meal,
//                   style: Theme.of(context).textTheme.bodyLarge?.copyWith(
//                     fontWeight: FontWeight.w600,
//                   ),
//                 ),
//                 const SizedBox(height: 2),
//                 Text('Convention Tent, GJLT.'),
//                 const SizedBox(height: 10),
//                 Text(
//                   used ? 'Coupon used' : 'Available to use',
//                   style: Theme.of(context).textTheme.bodySmall?.copyWith(
//                     color: used ? Colors.green : AppTheme.textGrey,
//                   ),
//                 ),
//               ],
//             ),
//           ),
//           Container(
//             padding:
//             const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
//             decoration: BoxDecoration(
//               color: used
//                   ? Colors.green.withOpacity(0.1)
//                   : AppTheme.primaryOrange.withOpacity(0.1),
//               borderRadius: BorderRadius.circular(20),
//             ),
//             child: Row(
//               mainAxisSize: MainAxisSize.min,
//               children: [
//                 Icon(
//                   used ? Icons.check_circle : Icons.radio_button_unchecked,
//                   size: 14,
//                   color: used ? Colors.green : AppTheme.primaryOrange,
//                 ),
//                 const SizedBox(width: 4),
//                 Text(
//                   used ? 'Used' : 'Ready',
//                   style: TextStyle(
//                     fontSize: 12,
//                     fontWeight: FontWeight.w600,
//                     color: used ? Colors.green : AppTheme.primaryOrange,
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//
//
//   Future<void> openGoogleMaps({
//     required double latitude,
//     required double longitude,
//   }) async {
//     final uri = Uri.parse(
//       'https://www.google.com/maps/search/?api=1&query=$latitude,$longitude',
//     );
//     await launchUrl(uri, mode: LaunchMode.externalApplication);
//   }
//
//   void _showCampusMap(BuildContext context) {
//     showModalBottomSheet(
//       context: context,
//       isScrollControlled: true, // takes full height
//       backgroundColor: Colors.transparent,
//       builder: (_) => const _CampusMapSheet(),
//     );
//   }
// }
//
// class _CampusMapSheet extends StatelessWidget {
//   const _CampusMapSheet();
//
//   @override
//   Widget build(BuildContext context) {
//     final isDarkMode = Theme.of(context).brightness == Brightness.dark;
//
//     return DraggableScrollableSheet(
//       initialChildSize: 0.92,
//       minChildSize: 0.5,
//       maxChildSize: 0.97,
//       builder: (_, scrollController) => Container(
//         decoration: BoxDecoration(
//           color: isDarkMode ? AppTheme.darkSurface : Colors.white,
//           borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
//         ),
//         child: Column(
//           children: [
//             // Handle bar
//             Padding(
//               padding: const EdgeInsets.symmetric(vertical: 12),
//               child: Container(
//                 width: 40,
//                 height: 4,
//                 decoration: BoxDecoration(
//                   color: AppTheme.textGrey.withOpacity(0.4),
//                   borderRadius: BorderRadius.circular(2),
//                 ),
//               ),
//             ),
//
//             // Header
//             Padding(
//               padding: const EdgeInsets.fromLTRB(20, 0, 8, 12),
//               child: Row(
//                 children: [
//                   const Icon(Icons.map, color: AppTheme.primaryOrange),
//                   const SizedBox(width: 10),
//                   Expanded(
//                     child: Text(
//                       'Campus Map',
//                       style: Theme.of(context).textTheme.titleLarge?.copyWith(
//                         fontWeight: FontWeight.w700,
//                       ),
//                     ),
//                   ),
//                   // Hint text
//                   Text(
//                     'Pinch to zoom',
//                     style: Theme.of(context).textTheme.bodySmall?.copyWith(
//                       color: AppTheme.textGrey,
//                     ),
//                   ),
//                   const SizedBox(width: 8),
//                   IconButton(
//                     icon: const Icon(Icons.close),
//                     onPressed: () => Navigator.pop(context),
//                     color: AppTheme.textGrey,
//                   ),
//                 ],
//               ),
//             ),
//
//             const Divider(height: 1),
//
//             // Zoomable Map
//             Expanded(
//               child: InteractiveViewer(
//                 minScale: 0.5,
//                 maxScale: 5.0,        // allow up to 5x zoom
//                 boundaryMargin: const EdgeInsets.all(20),
//                 child: Padding(
//                   padding: const EdgeInsets.all(8),
//                   child: Image.asset(
//                     'assets/images/campus_map.jpeg',
//                     fit: BoxFit.contain,
//                   ),
//                 ),
//               ),
//             ),
//
//             const SizedBox(height: 16),
//           ],
//         ),
//       ),
//     );
//   }
// }








