import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../main.dart';
import '../theme/app_theme.dart';
import 'login_screen.dart';
import 'organizer_scanner_screen.dart';

class OrganizerEventSelectorScreen extends StatefulWidget {
  const OrganizerEventSelectorScreen({Key? key}) : super(key: key);

  @override
  State<OrganizerEventSelectorScreen> createState() =>
      _OrganizerEventSelectorScreenState();
}

class _OrganizerEventSelectorScreenState
    extends State<OrganizerEventSelectorScreen> {
  final String _uid = FirebaseAuth.instance.currentUser!.uid;
  String _organizerName = '';
  String _responsibility = '';
  bool _loading = true;

  // Scan counts per meal for THIS organizer
  Map<String, int> _scanCounts = {
    'breakfast': 0,
    'lunch': 0,
    'dinner': 0,
  };

  @override
  void initState() {
    super.initState();
    _loadOrganizerData();
  }

  Future<void> _loadOrganizerData() async {
    try {
      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(_uid)
          .get();
      if (mounted) {
        setState(() {
          _organizerName = doc.get('name') as String? ?? 'Organizer';
          _responsibility =
              doc.get('responsibility') as String? ?? 'Food Distribution';
          final counts =
              doc.get('scanCounts') as Map<String, dynamic>? ?? {};
          _scanCounts = {
            'breakfast': counts['breakfast'] as int? ?? 0,
            'lunch': counts['lunch'] as int? ?? 0,
            'dinner': counts['dinner'] as int? ?? 0,
          };
          _loading = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _loading = false);
    }
  }

  // Called from scanner screen when a scan is confirmed
  void _incrementScanCount(String mealType) {
    setState(() {
      _scanCounts[mealType] = (_scanCounts[mealType] ?? 0) + 1;
    });
    // Persist to Firestore
    FirebaseFirestore.instance.collection('users').doc(_uid).update({
      'scanCounts.$mealType': _scanCounts[mealType],
    });
  }

  final List<Map<String, dynamic>> _meals = [
    {
      'id': 'breakfast',
      'name': 'Breakfast',
      'time': '8:00 AM – 10:00 AM',
      'location': 'Convention Tent, GJLT',
      'icon': Icons.breakfast_dining,
    },
    {
      'id': 'lunch',
      'name': 'Lunch',
      'time': '12:00 PM – 2:00 PM',
      'location': 'Convention Tent, GJLT',
      'icon': Icons.lunch_dining,
    },
    {
      'id': 'dinner',
      'name': 'Dinner',
      'time': '7:00 PM – 10:00 PM',
      'location': 'Convention Tent, GJLT',
      'icon': Icons.dinner_dining,
    },
  ];

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: SizedBox(
          height: 36, // Adjust this number to scale the logo up or down!
          child: Image.asset(
            Theme.of(context).brightness == Brightness.dark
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
                  // Re-evaluating theme inside the builder ensures it updates if the system theme changes while open
                  final isDarkMode = Theme.of(dialogContext).brightness == Brightness.dark;

                  return AlertDialog(
                    // 1. Match the background color to your app's theme
                    backgroundColor: isDarkMode ? AppTheme.darkSurface : Colors.white,

                    // 2. Round the corners to match your Meal Cards
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),

                    // 3. Create a custom title with a tinted background icon (like your Organizer Badge)
                    title: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.red.withOpacity(0.12),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(
                            Icons.logout,
                            color: Colors.red,
                            size: 24,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Text(
                            "Confirm Logout",
                            style: Theme.of(dialogContext).textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: isDarkMode ? Colors.white : Colors.black87,
                            ),
                          ),
                        ),
                      ],
                    ),

                    // 4. Style the content text
                    content: Text(
                      "Are you sure you want to log out of your session?",
                      style: Theme.of(dialogContext).textTheme.bodyMedium?.copyWith(
                        color: isDarkMode ? Colors.white70 : Colors.black87,
                      ),
                    ),

                    // 5. Add some padding so the buttons breathe a bit better
                    actionsPadding: const EdgeInsets.only(right: 20, bottom: 20, top: 10),

                    actions: [
                      // Cancel Button
                      TextButton(
                        onPressed: () => Navigator.of(dialogContext).pop(), // Close dialog
                        style: TextButton.styleFrom(
                          foregroundColor: AppTheme.textGrey, // Neutral color for cancel
                        ),
                        child: const Text(
                          "Cancel",
                          style: TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ),

                      // Logout Button
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                        ),
                        onPressed: () async {
                          Navigator.of(dialogContext).pop(); // Close dialog first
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
                        child: const Text(
                          "Logout",
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  );
                },
              );
            },
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
        padding:
        const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [Center(child: Text(
            'FIPI IIT-ISM Student Chapter', // Replace with your desired text
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
              color: isDarkMode ? Colors.white : Colors.black87,
            ),
          ),
          ),
        SizedBox(height: 25,),
            Text(
              'Organizer Details', // Replace with your desired text
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: isDarkMode ? Colors.white : Colors.black87,
              ),
            ),
            SizedBox(height: 13,),

            // Organizer Header
            Row(
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: AppTheme.primaryOrange.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(
                    Icons.badge,
                    color: AppTheme.primaryOrange,
                    size: 28,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _organizerName,
                        style: Theme.of(context)
                            .textTheme
                            .titleLarge
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        _responsibility,
                        style: Theme.of(context)
                            .textTheme
                            .bodySmall
                            ?.copyWith(color: AppTheme.primaryOrange),
                      ),

                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 28),

            Text(
              'Select a Meal to Scan',
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 4),
            Text(
              'Tap a card to start or resume scanning',
              style: Theme.of(context)
                  .textTheme
                  .bodySmall
                  ?.copyWith(color: AppTheme.textGrey),
            ),
            const SizedBox(height: 20),

            // Meal Cards
            ..._meals.map(
                  (meal) => _buildMealCard(
                context,
                meal: meal,
                count: _scanCounts[meal['id']] ?? 0,
                isDarkMode: isDarkMode,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMealCard(
      BuildContext context, {
        required Map<String, dynamic> meal,
        required int count,
        required bool isDarkMode,
      }) {
    return GestureDetector(
      onTap: () async {
        await Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => OrganizerScannerScreen(
              eventName: meal['name'] as String,
              eventId: meal['id'] as String,
              onScanConfirmed: () => _incrementScanCount(meal['id'] as String),
            ),
          ),
        );
        // Refresh counts when returning from scanner
        _loadOrganizerData();
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: isDarkMode ? AppTheme.darkSurface : Colors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: 12,
              offset: const Offset(0, 2),
            ),
          ],
          border: Border.all(
            color: isDarkMode
                ? AppTheme.textGrey.withOpacity(0.2)
                : const Color(0xFFE0E0E0),
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: AppTheme.primaryOrange.withOpacity(0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                meal['icon'] as IconData,
                color: AppTheme.primaryOrange,
                size: 26,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    meal['name'] as String,
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    '${meal['time']}  •  ${meal['location']}',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppTheme.textGrey,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '$count',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: AppTheme.primaryOrange,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  'scanned',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppTheme.textGrey,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
            const SizedBox(width: 8),
            Icon(
              Icons.arrow_forward_ios,
              size: 14,
              color: AppTheme.primaryOrange,
            ),
          ],
        ),
      ),
    );
  }
}









// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:flutter/material.dart';
// import 'package:shared_preferences/shared_preferences.dart';
//
// import '../main.dart';
// import '../services/auth_service.dart';
// import '../theme/app_theme.dart';
// import 'login_screen.dart';
// import 'organizer_scanner_screen.dart';
//
// class OrganizerEventSelectorScreen extends StatelessWidget {
//   const OrganizerEventSelectorScreen({Key? key}) : super(key: key);
//
//   @override
//   Widget build(BuildContext context) {
//     final isDarkMode = Theme.of(context).brightness == Brightness.dark;
//
//     final events = [
//       {
//         'id': '1',
//         'name': 'Day 1 - Breakfast',
//         'location': 'Hall A',
//         'time': '8:00 AM - 10:00 AM',
//         'type': 'breakfast',
//         'icon': Icons.breakfast_dining,
//       },
//       {
//         'id': '2',
//         'name': 'Day 1 - Lunch',
//         'location': 'Hall B',
//         'time': '12:00 PM - 2:00 PM',
//         'type': 'lunch',
//         'icon': Icons.lunch_dining,
//       },
//       {
//         'id': '3',
//         'name': 'Day 1 - Entry Gate',
//         'location': 'Main Entrance',
//         'time': '7:00 AM - 6:00 PM',
//         'type': 'entry',
//         'icon': Icons.door_front_door,
//       },
//       {
//         'id': '4',
//         'name': 'Day 2 - Breakfast',
//         'location': 'Hall A',
//         'time': '8:00 AM - 10:00 AM',
//         'type': 'breakfast',
//         'icon': Icons.breakfast_dining,
//       },
//       {
//         'id': '5',
//         'name': 'Day 2 - Lunch',
//         'location': 'Hall B',
//         'time': '12:00 PM - 2:00 PM',
//         'type': 'lunch',
//         'icon': Icons.lunch_dining,
//       },
//       {
//         'id': '6',
//         'name': 'Day 2 - Dinner',
//         'location': 'Hall C',
//         'time': '7:00 PM - 10:00 PM',
//         'type': 'dinner',
//         'icon': Icons.dinner_dining,
//       },
//     ];
//
//     return Scaffold(
//       appBar: AppBar(
//         title: Text('Select Event to Scan'),
//         actions: [
//           IconButton(
//             icon: Icon(Icons.logout),
//               onPressed: () async {
//                 final prefs = await SharedPreferences.getInstance();
//                 final _auth = FirebaseAuth.instance;
//                 await prefs.remove('userRole'); // clear on sign out
//                 currentUserRole = null;
//                 await _auth.signOut();
//       Navigator.pushReplacement(context,
//         MaterialPageRoute(builder: (_) => const LoginScreen()),
//       );
//     },
//           ),
//         ],
//       ),
//       body: SingleChildScrollView(
//         child: Padding(
//           padding: const EdgeInsets.all(16.0),
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               // Header
//               Padding(
//                 padding: const EdgeInsets.symmetric(vertical: 16.0),
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Text(
//                       'Welcome, Organizer',
//                       style: Theme.of(context).textTheme.headlineMedium,
//                     ),
//                     SizedBox(height: 8),
//                     Text(
//                       'Select an event to start scanning passes',
//                       style: Theme.of(context).textTheme.bodyMedium,
//                     ),
//                   ],
//                 ),
//               ),
//               SizedBox(height: 16),
//
//               // Event Grid
//               GridView.builder(
//                 shrinkWrap: true,
//                 physics: NeverScrollableScrollPhysics(),
//                 gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
//                   crossAxisCount: 2,
//                   crossAxisSpacing: 16,
//                   mainAxisSpacing: 16,
//                   childAspectRatio: 0.9,
//                 ),
//                 itemCount: events.length,
//                 itemBuilder: (context, index) {
//                   final event = events[index];
//                   return _buildEventCard(
//                     context,
//                     eventName: event['name'] as String,
//                     location: event['location'] as String,
//                     time: event['time'] as String,
//                     icon: event['icon'] as IconData,
//                     eventId: event['id'] as String,
//                     isDarkMode: isDarkMode,
//                   );
//                 },
//               ),
//               SizedBox(height: 32),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
//
//   Widget _buildEventCard(
//       BuildContext context, {
//         required String eventName,
//         required String location,
//         required String time,
//         required IconData icon,
//         required String eventId,
//         required bool isDarkMode,
//       }) {
//     return GestureDetector(
//       onTap: () {
//         Navigator.of(context).push(
//           MaterialPageRoute(
//             builder: (context) => OrganizerScannerScreen(
//               eventName: eventName,
//               eventId: eventId,
//             ),
//           ),
//         );
//       },
//       child: Container(
//         decoration: BoxDecoration(
//           color: isDarkMode ? AppTheme.darkSurface : AppTheme.lightSurface,
//           borderRadius: BorderRadius.circular(12),
//           border: Border.all(
//             color: isDarkMode ? AppTheme.textGrey : Color(0xFFE0E0E0),
//             width: 1,
//           ),
//         ),
//         child: Stack(
//           children: [
//             Padding(
//               padding: const EdgeInsets.all(16.0),
//               child: Column(
//                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Icon(
//                     icon,
//                     color: AppTheme.primaryOrange,
//                     size: 32,
//                   ),
//                   Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Text(
//                         eventName,
//                         style: TextStyle(
//                           fontSize: 14,
//                           fontWeight: FontWeight.w600,
//                         ),
//                         maxLines: 2,
//                         overflow: TextOverflow.ellipsis,
//                       ),
//                       SizedBox(height: 8),
//                       Text(
//                         location,
//                         style: Theme.of(context).textTheme.bodySmall?.copyWith(
//                           color: AppTheme.textGrey,
//                         ),
//                         maxLines: 1,
//                         overflow: TextOverflow.ellipsis,
//                       ),
//                       SizedBox(height: 4),
//                       Text(
//                         time,
//                         style: Theme.of(context).textTheme.bodySmall?.copyWith(
//                           color: AppTheme.textGrey,
//                           fontSize: 11,
//                         ),
//                         maxLines: 1,
//                         overflow: TextOverflow.ellipsis,
//                       ),
//                     ],
//                   ),
//                 ],
//               ),
//             ),
//             Positioned(
//               top: 8,
//               right: 8,
//               child: Icon(
//                 Icons.arrow_forward_ios,
//                 size: 16,
//                 color: AppTheme.primaryOrange,
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
