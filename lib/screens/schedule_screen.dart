import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle; // Lets us read asset files
import 'package:file_saver/file_saver.dart'; // Handles cross-platform saving
import 'dart:typed_data';

import 'package:url_launcher/url_launcher.dart'; // Needed to handle the file bytes

class ScheduleScreen extends StatelessWidget {
  const ScheduleScreen({super.key});

  // The Data List for Participating Institutes
  static const List<Map<String, String>> participatingInstitutes = [
    {'name': 'Indian Institute of Technology (ISM), Dhanbad', 'logo': 'assets/images/logo_1.png'},
    {'name': 'Osmania University', 'logo': 'assets/images/logo_2.png'},
    {'name': 'Indian Institute of Technology, Guwahati', 'logo': 'assets/images/logo_3.png'},
    {'name': 'Pandit Deendayal Energy University, Gandhinagar', 'logo': 'assets/images/logo_4.png'},
    {'name': 'Dibrugarh University', 'logo': 'assets/images/logo_5.png'},
    {'name': 'Maharashtra Institute of Technology (WPU), Pune', 'logo': 'assets/images/logo_6.png'},
    {'name': 'Indian Institute of Petroleum and Energy, Visakhapatnam', 'logo': 'assets/images/logo_7.png'},
    {'name': 'Rajiv Gandhi Institute of Petroleum Technology, Amethi', 'logo': 'assets/images/logo_8.png'},
    {'name': 'University of Petroleum and Energy Studies, Dehradun', 'logo': 'assets/images/logo_9.png'},
    {'name': 'Jawaharlal Nehru Technological University, Kakinada', 'logo': 'assets/images/logo_10.png'},
  ];

  // The updated, cross-platform download function
  Future<void> _downloadPDF(BuildContext context) async {
    // 1. Let the user know we started
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Preparing PDF for download...'),
        duration: Duration(seconds: 2),
      ),
    );

    try {
      // 2. Read the PDF file from the app's internal storage
      final ByteData data = await rootBundle.load('assets/images/schedule.pdf');

      // 3. Convert it into raw computer data (bytes)
      final Uint8List bytes = data.buffer.asUint8List();

      // 4. Trigger the download!
      // On Web: This pops up the browser's "Save As" dialogue.
      // On Android: This saves it to the Downloads folder.
      await FileSaver.instance.saveFile(
        name: 'FIPI_Convention_Schedule', // The name of the downloaded file
        bytes: bytes,
        // ext: 'pdf', // The extension
        mimeType: MimeType.pdf,
      );

      // 5. Success message
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Download complete!'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      // Catch any errors (like if the file is missing)
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error downloading file: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Convention Schedule'),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // --- NEW: CONVENTION THEME BANNER ---
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [
                    Color(0xFFFF9A5A), // Lighter orange
                    Color(0xFFF3722B), // Your primary FIPI orange
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFFF3722B).withOpacity(0.3),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Text(
                    'CONVENTION THEME',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.9),
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.5,
                    ),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    "Emerging Role of AI in Unlocking India's Hydrocarbon Potential", // Replace with your actual theme
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      height: 1.3,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32), // Spacing before the Official Timeline begins

            // ... Your existing "Official Timeline" Text widget starts here ...
            // 1. The Schedule Image Viewer
            Text(
              'Official Timeline',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
                color: isDarkMode ? Colors.white : Colors.black87,
              ),
            ),
            const SizedBox(height: 16),
            Container(
              height: 350, // Fixed height so it doesn't take over the whole screen
              width: double.infinity,
              decoration: BoxDecoration(
                color: isDarkMode ? Colors.black26 : Colors.grey[100],
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: isDarkMode ? Colors.white24 : const Color(0xFFE0E0E0),
                ),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                // InteractiveViewer allows users to pinch, pan, and zoom the image!
                child: InteractiveViewer(
                  panEnabled: true,
                  minScale: 1.0,
                  maxScale: 4.0,
                  child: Image.asset(
                    'assets/images/schedule.jpeg', // Ensure this image is in your assets
                    fit: BoxFit.contain,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // 2. Download PDF Button
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () => _downloadPDF(context),
                icon: const Icon(Icons.picture_as_pdf),
                label: const Text('Download Full PDF'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFFF3722B), // Matches AppTheme.primaryOrange
                  side: const BorderSide(color: Color(0xFFF3722B)),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 32),

            // 3. Quick Location Routing
            Text(
              'Key Venues',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
                color: isDarkMode ? Colors.white : Colors.black87,
              ),
            ),
            const SizedBox(height: 12),
            _buildLocationCard(
              context,
              title: 'Golden Jubilee Lecture Theatre (GJLT)',
              subtitle: 'Key Location for the Convention',
              isDarkMode: isDarkMode,
            ),

            const SizedBox(height: 32),

            // 4. Featured Speaker Bios (Expandable)
            Text(
              'Featured Speakers',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
                color: isDarkMode ? Colors.white : Colors.black87,
              ),
            ),
            const SizedBox(height: 12),
            _buildSpeakerBio(
              context,
              name: 'Dr. Deb Adhikari',
              title: 'Director (Exploration & Production), FIPI',
              bio: 'Opening Remarks',
              isDarkMode: isDarkMode,
            ),
            const SizedBox(height: 12),
            _buildSpeakerBio(
              context,
              name: 'Mr. Lalit Aggarwal',
              title: 'Country Head, SLB India',
              bio: 'Keynote Address by Chief Guest',
              isDarkMode: isDarkMode,
            ),
            const SizedBox(height: 12),
            _buildSpeakerBio(
              context,
              name: 'Mr. Samarendra Roychaudhury',
              title: 'Director, Antelopus Selan Energy Limited',
              bio: 'Address & Presentation, Jury',
              isDarkMode: isDarkMode,
            ),
            const SizedBox(height: 12),
            _buildSpeakerBio(
              context,
              name: 'Mr. R.K. Singh',
              title: 'AI & Innovation Factori Manager, SLB India',
              bio: 'Address & Presentation, Jury',
              isDarkMode: isDarkMode,
            ),
            const SizedBox(height: 12),
            _buildSpeakerBio(
              context,
              name: 'Prof. Hemant Kumar Singh',
              title: 'Department of Earth Sciences, IIT Bombay',
              bio: 'Address & Presentation, Jury',
              isDarkMode: isDarkMode,
            ),
            const SizedBox(height: 12),
            _buildSpeakerBio(
              context,
              name: 'Mr. Sunil Kumar Singh',
              title: 'General Manager(GP-S), ONGC',
              bio: 'Address & Presentation, Jury',
              isDarkMode: isDarkMode,
            ),
            const SizedBox(height: 32),
            // 3. Participating Institutes (NEW SECTION)
            // 3. Participating Institutes (NEW SECTION - Grid Layout)
            Text(
              'Participating Institutes',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
                color: isDarkMode ? Colors.white : Colors.black87,
              ),
            ),
            const SizedBox(height: 16),

            // We use a GridView instead of a horizontal ListView
            GridView.builder(
              shrinkWrap: true, // Tells the grid to only take up as much space as it needs
              physics: const NeverScrollableScrollPhysics(), // Disables the grid's internal scrolling so the main page scroll works
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2, // 2 columns
                crossAxisSpacing: 16, // Horizontal space between columns
                mainAxisSpacing: 16, // Vertical space between rows
                childAspectRatio: 0.9, // Adjusts the height vs width ratio of the cards
              ),
              itemCount: participatingInstitutes.length,
              itemBuilder: (context, index) {
                final institute = participatingInstitutes[index];
                return _buildInstituteCard(
                  context,
                  name: institute['name']!,
                  logoPath: institute['logo']!,
                  isDarkMode: isDarkMode,
                );
              },
            ),

          ],
        ),
      ),
    );
  }

  Widget _buildLocationCard(BuildContext context, {required String title, required String subtitle, required bool isDarkMode}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: isDarkMode ? Colors.white10 : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDarkMode ? Colors.white24 : const Color(0xFFE0E0E0),
        ),
      ),
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: const Color(0xFFF3722B).withOpacity(0.15),
            shape: BoxShape.circle,
          ),
          child: const Icon(Icons.location_on, color: Color(0xFFF3722B)),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(subtitle, style: const TextStyle(fontSize: 12)),
        trailing: const Icon(Icons.directions, color: Colors.grey),
        onTap: () => openGoogleMaps(latitude: 23.8140638, longitude: 86.4390276),
      ),
    );
  }

  Future<void> openGoogleMaps({required double latitude, required double longitude}) async {
    final uri = Uri.parse('https://www.google.com/maps/search/?api=1&query=$latitude,$longitude'); // Update to proper coordinates/query if needed
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  Widget _buildSpeakerBio(BuildContext context, {required String name, required String title, required String bio, required bool isDarkMode}) {
    return Container(
      decoration: BoxDecoration(
        color: isDarkMode ? Colors.white10 : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDarkMode ? Colors.white24 : const Color(0xFFE0E0E0),
        ),
      ),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          leading: const CircleAvatar(
            backgroundColor: Color(0xFFF3722B),
            child: Icon(Icons.person, color: Colors.white),
          ),
          title: Text(name, style: const TextStyle(fontWeight: FontWeight.bold)),
          subtitle: Text(title, style: const TextStyle(fontSize: 12)),
          children: [
            Padding(
              padding: const EdgeInsets.only(left: 16, right: 16, bottom: 16),
              child: Text(
                bio,
                style: TextStyle(color: isDarkMode ? Colors.white70 : Colors.black87),
              ),
            ),
          ],
        ),
      ),
    );
  }
  // NEW: Institute Card Builder (Updated for GridView)
  Widget _buildInstituteCard(BuildContext context, {required String name, required String logoPath, required bool isDarkMode}) {
    return Container(
      // Notice we removed the fixed width and margin! The GridView handles that now.
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isDarkMode ? Colors.white10 : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDarkMode ? Colors.white24 : const Color(0xFFE0E0E0),
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            height: 64,
            width: 64,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
            ),
            padding: const EdgeInsets.all(8),
            child: Image.asset(
              logoPath,
              fit: BoxFit.contain,
              errorBuilder: (context, error, stackTrace) => const Icon(Icons.school, color: Colors.grey),
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: Text(
              name,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: isDarkMode ? Colors.white70 : Colors.black87,
              ),
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}