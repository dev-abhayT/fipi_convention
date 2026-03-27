import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../services/meal_service.dart';
import '../theme/app_theme.dart';

class OrganizerScannerScreen extends StatefulWidget {
  final String eventName;
  final String eventId; // 'breakfast', 'lunch', 'dinner'
  final VoidCallback? onScanConfirmed;

  const OrganizerScannerScreen({
    Key? key,
    required this.eventName,
    required this.eventId,
    this.onScanConfirmed,
  }) : super(key: key);

  @override
  State<OrganizerScannerScreen> createState() => _OrganizerScannerScreenState();
}

class _OrganizerScannerScreenState extends State<OrganizerScannerScreen> {
  final MobileScannerController _scannerController = MobileScannerController();
  final MealService _mealService = MealService();
  bool _isProcessing = false;
  int _scannedCount = 0;
  int _deniedCount = 0;

  @override
  void dispose() {
    _scannerController.dispose();
    super.dispose();
  }

  Future<void> _onQRDetected(String uid) async {
    if (_isProcessing) return;
    setState(() => _isProcessing = true);
    await _scannerController.stop();

    // Fetch participant details
    String participantName = 'Unknown';
    bool alreadyScanned = false;
    bool participantExists = false;

    try {
      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .get();

      if (doc.exists) {
        participantExists = true;
        participantName = doc.get('name') as String? ?? 'Participant';
        final meals = doc.get('meals') as Map<String, dynamic>? ?? {};
        alreadyScanned = meals[widget.eventId] as bool? ?? false;
      }
    } catch (e) {
      participantExists = false;
      print(e.toString());
    }

    if (!mounted) return;

    // Show confirmation dialog with participant details
    _showConfirmationDialog(
      uid: uid,
      participantName: participantName,
      participantExists: participantExists,
      alreadyScanned: alreadyScanned,
    );
  }

  void _showConfirmationDialog({
    required String uid,
    required String participantName,
    required bool participantExists,
    required bool alreadyScanned,
  }) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        backgroundColor: isDarkMode ? AppTheme.darkSurface : Colors.white,
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Status Icon
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: !participantExists
                      ? AppTheme.errorRed.withOpacity(0.12)
                      : alreadyScanned
                      ? AppTheme.warningAmber.withOpacity(0.12)
                      : Colors.green.withOpacity(0.12),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  !participantExists
                      ? Icons.person_off
                      : alreadyScanned
                      ? Icons.block
                      : Icons.person,
                  size: 32,
                  color: !participantExists
                      ? AppTheme.errorRed
                      : alreadyScanned
                      ? AppTheme.warningAmber
                      : Colors.green,
                ),
              ),
              const SizedBox(height: 16),

              // Participant Name
              Text(
                participantExists ? participantName : 'Unknown QR',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 6),

              // Status message
              Container(
                padding:
                const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                decoration: BoxDecoration(
                  color: !participantExists
                      ? AppTheme.errorRed.withOpacity(0.1)
                      : alreadyScanned
                      ? AppTheme.warningAmber.withOpacity(0.1)
                      : Colors.green.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  !participantExists
                      ? 'Participant not found'
                      : alreadyScanned
                      ? 'Already scanned for ${widget.eventName}'
                      : 'Valid pass for ${widget.eventName}',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: !participantExists
                        ? AppTheme.errorRed
                        : alreadyScanned
                        ? AppTheme.warningAmber
                        : Colors.green,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(height: 24),

              // Action Buttons
              if (!participantExists || alreadyScanned) ...[
                // Only a close button — no confirm
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => _dismissDialog(confirmed: false),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: isDarkMode
                          ? AppTheme.darkSurface
                          : const Color(0xFFF5F5F5),
                      foregroundColor: isDarkMode
                          ? AppTheme.textLight
                          : AppTheme.textDark,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                        side: BorderSide(
                          color: isDarkMode
                              ? AppTheme.textGrey.withOpacity(0.3)
                              : const Color(0xFFE0E0E0),
                        ),
                      ),
                    ),
                    child: const Text('Scan Next'),
                  ),
                ),
              ] else ...[
                // Confirm + Deny buttons
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => _dismissDialog(confirmed: false),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppTheme.errorRed,
                          side: BorderSide(color: AppTheme.errorRed),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        child: const Text(
                          'Deny',
                          style: TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () =>
                            _confirmScan(uid: uid),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.primaryOrange,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        child: const Text(
                          'Confirm',
                          style: TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _confirmScan({required String uid}) async {
    Navigator.pop(context); // close dialog

    await _mealService.markMealScanned(
      participantUid: uid,
      mealType: widget.eventId,
    );

    widget.onScanConfirmed?.call();

    setState(() {
      _scannedCount++;
      _isProcessing = false;
    });

    await _scannerController.start();
  }

  Future<void> _dismissDialog({required bool confirmed}) async {
    Navigator.pop(context);
    if (!confirmed) setState(() => _deniedCount++);
    setState(() => _isProcessing = false);
    await _scannerController.start();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: AppTheme.darkSurface,
        title: Text(
          widget.eventName,
          style: const TextStyle(color: Colors.white),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.flash_on),
            onPressed: () => _scannerController.toggleTorch(),
            tooltip: 'Toggle Flash',
          ),
          IconButton(
            icon: const Icon(Icons.flip_camera_ios),
            onPressed: () => _scannerController.switchCamera(),
            tooltip: 'Switch Camera',
          ),
        ],
      ),
      body: Stack(
        children: [
          // Scanner
          MobileScanner(
            controller: _scannerController,
            onDetect: (capture) {
              final barcode = capture.barcodes.firstOrNull;
              if (barcode?.rawValue != null && !_isProcessing) {
                _onQRDetected(barcode!.rawValue!);
              }
            },
          ),

          // Scan frame overlay
          Center(
            child: Container(
              width: 260,
              height: 260,
              decoration: BoxDecoration(
                border: Border.all(
                  color: AppTheme.primaryOrange,
                  width: 3,
                ),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Stack(
                children: [
                  // Corner accents
                  _corner(top: 0, left: 0, isTop: true, isLeft: true),
                  _corner(top: 0, right: 0, isTop: true, isLeft: false),
                  _corner(bottom: 0, left: 0, isTop: false, isLeft: true),
                  _corner(bottom: 0, right: 0, isTop: false, isLeft: false),
                ],
              ),
            ),
          ),

          // Instruction text
          Positioned(
            bottom: 120,
            left: 0,
            right: 0,
            child: Center(
              child: Container(
                padding:
                const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.6),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  _isProcessing
                      ? 'Processing...'
                      : 'Point camera at participant QR code',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ),
          ),

          // Stats bar at bottom
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              color: AppTheme.darkSurface,
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildStat(
                    icon: Icons.check_circle,
                    label: 'Confirmed',
                    value: '$_scannedCount',
                    color: Colors.green,
                  ),
                  Container(width: 1, height: 32, color: Colors.white24),
                  _buildStat(
                    icon: Icons.cancel,
                    label: 'Denied',
                    value: '$_deniedCount',
                    color: AppTheme.errorRed,
                  ),
                  Container(width: 1, height: 32, color: Colors.white24),
                  _buildStat(
                    icon: Icons.bar_chart,
                    label: 'Total',
                    value: '${_scannedCount + _deniedCount}',
                    color: AppTheme.primaryOrange,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _corner({
    double? top,
    double? bottom,
    double? left,
    double? right,
    required bool isTop,
    required bool isLeft,
  }) {
    return Positioned(
      top: top,
      bottom: bottom,
      left: left,
      right: right,
      child: Container(
        width: 24,
        height: 24,
        decoration: BoxDecoration(
          border: Border(
            top: isTop
                ? const BorderSide(color: Colors.white, width: 3)
                : BorderSide.none,
            bottom: !isTop
                ? const BorderSide(color: Colors.white, width: 3)
                : BorderSide.none,
            left: isLeft
                ? const BorderSide(color: Colors.white, width: 3)
                : BorderSide.none,
            right: !isLeft
                ? const BorderSide(color: Colors.white, width: 3)
                : BorderSide.none,
          ),
        ),
      ),
    );
  }

  Widget _buildStat({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: color, size: 20),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            color: Colors.white54,
            fontSize: 11,
          ),
        ),
      ],
    );
  }
}




// import 'package:flutter/material.dart';
//
// import 'package:qr_flutter/qr_flutter.dart';
//
// import '../theme/app_theme.dart';
//
// class OrganizerScannerScreen extends StatefulWidget {
//   final String eventName;
//   final String eventId;
//
//   const OrganizerScannerScreen({
//     Key? key,
//     required this.eventName,
//     required this.eventId,
//   }) : super(key: key);
//
//   @override
//   State<OrganizerScannerScreen> createState() => _OrganizerScannerScreenState();
// }
//
// class _OrganizerScannerScreenState extends State<OrganizerScannerScreen> {
//   String _scanStatus = 'idle'; // 'idle', 'success', 'denied', 'invalid'
//   String _scannedUserName = '';
//   int _scannedCount = 0;
//   int _deniedCount = 0;
//
//   void _simulateScan() {
//     // Simulate scan result - rotate through different states
//     final results = [
//       {'status': 'success', 'name': 'Rajesh Kumar'},
//       {'status': 'success', 'name': 'Priya Singh'},
//       {'status': 'denied', 'name': 'Vikram Patel'},
//       {'status': 'success', 'name': 'Anjali Sharma'},
//       {'status': 'invalid', 'name': 'Unknown User'},
//       {'status': 'success', 'name': 'Arjun Mehta'},
//     ];
//
//     final random = results[(DateTime.now().millisecond) % results.length];
//
//     setState(() {
//       _scanStatus = random['status'] as String;
//       _scannedUserName = random['name'] as String;
//       if (_scanStatus == 'success') {
//         _scannedCount++;
//       } else if (_scanStatus == 'denied') {
//         _deniedCount++;
//       }
//     });
//
//     // Auto-reset after 3 seconds
//     Future.delayed(Duration(seconds: 3), () {
//       if (mounted) {
//         setState(() {
//           _scanStatus = 'idle';
//         });
//       }
//     });
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: Text(widget.eventName),
//         leading: IconButton(
//           icon: Icon(Icons.arrow_back),
//           onPressed: () => Navigator.pop(context),
//         ),
//       ),
//       body: Stack(
//         children: [
//           // Main Scanner Area
//           Container(
//             width: double.infinity,
//             height: double.infinity,
//             color: AppTheme.darkBg,
//             child: Center(
//               child: Column(
//                 mainAxisAlignment: MainAxisAlignment.center,
//                 children: [
//                   // Camera placeholder with animated border
//                   Container(
//                     width: 250,
//                     height: 250,
//                     decoration: BoxDecoration(
//                       border: Border.all(
//                         color: AppTheme.primaryOrange,
//                         width: 3,
//                       ),
//                       borderRadius: BorderRadius.circular(16),
//                     ),
//                     child: Stack(
//                       alignment: Alignment.center,
//                       children: [
//                         // Placeholder QR code
//                         QrImageView(
//                           data: 'placeholder_qr_code',
//                           version: QrVersions.auto,
//                           size: 200,
//                           backgroundColor: Colors.white,
//                         ),
//                         // Scanning line animation
//                         Positioned(
//                           top: 20,
//                           left: 15,
//                           right: 15,
//                           child: TweenAnimationBuilder<double>(
//                             tween: Tween(begin: 0, end: 1),
//                             duration: Duration(seconds: 2),
//                             onEnd: () {},
//                             builder: (context, value, _) {
//                               return Transform.translate(
//                                 offset: Offset(0, (200 - 40) * value),
//                                 child: Container(
//                                   height: 2,
//                                   color: AppTheme.primaryOrange,
//                                 ),
//                               );
//                             },
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//                   SizedBox(height: 32),
//                   Text(
//                     'Position QR Code',
//                     style: TextStyle(
//                       color: Colors.white,
//                       fontSize: 18,
//                       fontWeight: FontWeight.w600,
//                     ),
//                   ),
//                   SizedBox(height: 8),
//                   Text(
//                     'within the frame',
//                     style: TextStyle(
//                       color: Colors.white.withOpacity(0.6),
//                       fontSize: 14,
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           ),
//
//           // Result Overlay
//           if (_scanStatus != 'idle')
//             GestureDetector(
//               onTap: _simulateScan,
//               child: Container(
//                 color: Colors.black.withOpacity(0.7),
//                 child: Center(
//                   child: _buildScanResultCard(),
//                 ),
//               ),
//             ),
//
//           // Scan Button (floating)
//           Positioned(
//             bottom: 32,
//             left: 0,
//             right: 0,
//             child: Center(
//               child: FloatingActionButton(
//                 onPressed: _simulateScan,
//                 backgroundColor: AppTheme.primaryOrange,
//                 child: Icon(Icons.qr_code_scanner, size: 32),
//               ),
//             ),
//           ),
//
//           // Stats Bar
//           Positioned(
//             top: 0,
//             left: 0,
//             right: 0,
//             child: Container(
//               color: AppTheme.darkSurface,
//               padding: EdgeInsets.all(16),
//               child: Row(
//                 mainAxisAlignment: MainAxisAlignment.spaceAround,
//                 children: [
//                   _buildStatItem(
//                     icon: Icons.check_circle,
//                     label: 'Scanned',
//                     value: '$_scannedCount',
//                     color: AppTheme.successGreen,
//                   ),
//                   _buildStatItem(
//                     icon: Icons.block,
//                     label: 'Denied',
//                     value: '$_deniedCount',
//                     color: AppTheme.errorRed,
//                   ),
//                   _buildStatItem(
//                     icon: Icons.schedule,
//                     label: 'Total',
//                     value: '${_scannedCount + _deniedCount}',
//                     color: AppTheme.primaryOrange,
//                   ),
//                 ],
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildStatItem({
//     required IconData icon,
//     required String label,
//     required String value,
//     required Color color,
//   }) {
//     return Column(
//       children: [
//         Icon(icon, color: color, size: 24),
//         SizedBox(height: 4),
//         Text(
//           label,
//           style: TextStyle(
//             color: Colors.white.withOpacity(0.6),
//             fontSize: 10,
//           ),
//         ),
//         Text(
//           value,
//           style: TextStyle(
//             color: Colors.white,
//             fontSize: 16,
//             fontWeight: FontWeight.w700,
//           ),
//         ),
//       ],
//     );
//   }
//
//   Widget _buildScanResultCard() {
//     return ScaleTransition(
//       scale: AlwaysStoppedAnimation(1),
//       child: Container(
//         margin: EdgeInsets.all(24),
//         decoration: BoxDecoration(
//           color: _getScanStatusColor().withOpacity(0.95),
//           borderRadius: BorderRadius.circular(16),
//           border: Border.all(
//             color: _getScanStatusColor(),
//             width: 2,
//           ),
//         ),
//         child: Padding(
//           padding: const EdgeInsets.all(32.0),
//           child: Column(
//             mainAxisSize: MainAxisSize.min,
//             children: [
//               // Status Icon
//               Icon(
//                 _getScanStatusIcon(),
//                 size: 80,
//                 color: Colors.white,
//               ),
//               SizedBox(height: 24),
//
//               // Status Title
//               Text(
//                 _getScanStatusTitle(),
//                 style: TextStyle(
//                   color: Colors.white,
//                   fontSize: 24,
//                   fontWeight: FontWeight.w700,
//                 ),
//               ),
//               SizedBox(height: 16),
//
//               // User Name
//               Text(
//                 _scannedUserName,
//                 style: TextStyle(
//                   color: Colors.white,
//                   fontSize: 18,
//                   fontWeight: FontWeight.w500,
//                 ),
//               ),
//               SizedBox(height: 24),
//
//               // Status Message
//               if (_scanStatus == 'denied')
//                 Container(
//                   padding: EdgeInsets.all(16),
//                   decoration: BoxDecoration(
//                     color: Colors.white.withOpacity(0.2),
//                     borderRadius: BorderRadius.circular(8),
//                   ),
//                   child: Column(
//                     children: [
//                       Text(
//                         'Already scanned 12 minutes ago',
//                         style: TextStyle(
//                           color: Colors.white,
//                           fontSize: 14,
//                         ),
//                       ),
//                       SizedBox(height: 8),
//                       Text(
//                         'Time remaining: 48 minutes',
//                         style: TextStyle(
//                           color: Colors.white,
//                           fontSize: 16,
//                           fontWeight: FontWeight.w700,
//                           fontFamily: 'monospace',
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//
//               if (_scanStatus == 'invalid')
//                 Container(
//                   padding: EdgeInsets.all(16),
//                   decoration: BoxDecoration(
//                     color: Colors.white.withOpacity(0.2),
//                     borderRadius: BorderRadius.circular(8),
//                   ),
//                   child: Text(
//                     'Invalid or expired QR code',
//                     style: TextStyle(
//                       color: Colors.white,
//                       fontSize: 14,
//                     ),
//                   ),
//                 ),
//
//               SizedBox(height: 24),
//
//               // Action Button
//               SizedBox(
//                 width: double.infinity,
//                 child: ElevatedButton(
//                   onPressed: _simulateScan,
//                   style: ElevatedButton.styleFrom(
//                     backgroundColor: Colors.white,
//                     foregroundColor: _getScanStatusColor(),
//                     padding: EdgeInsets.symmetric(vertical: 16),
//                   ),
//                   child: Text(
//                     'Next Scan',
//                     style: TextStyle(
//                       fontWeight: FontWeight.w700,
//                       fontSize: 16,
//                     ),
//                   ),
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
//
//   Color _getScanStatusColor() {
//     switch (_scanStatus) {
//       case 'success':
//         return AppTheme.successGreen;
//       case 'denied':
//         return AppTheme.warningAmber;
//       case 'invalid':
//         return AppTheme.errorRed;
//       default:
//         return AppTheme.primaryOrange;
//     }
//   }
//
//   IconData _getScanStatusIcon() {
//     switch (_scanStatus) {
//       case 'success':
//         return Icons.check_circle;
//       case 'denied':
//         return Icons.schedule;
//       case 'invalid':
//         return Icons.cancel;
//       default:
//         return Icons.help;
//     }
//   }
//
//   String _getScanStatusTitle() {
//     switch (_scanStatus) {
//       case 'success':
//         return 'Access Granted';
//       case 'denied':
//         return 'Access Denied';
//       case 'invalid':
//         return 'Invalid Pass';
//       default:
//         return 'Scanning...';
//     }
//   }
// }
