import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle; // Lets us read asset files
import 'package:file_saver/file_saver.dart'; // Handles cross-platform saving
import 'dart:typed_data'; // Needed to handle the file bytes

class ScheduleScreen extends StatelessWidget {
  const ScheduleScreen({super.key});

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
              title: 'Penman Auditorium',
              subtitle: 'Opening Ceremony & Keynotes',
              isDarkMode: isDarkMode,
            ),
            _buildLocationCard(
              context,
              title: 'Student Activity Centre (SAC)',
              subtitle: 'Networking Lunch & Expo',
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
              name: 'Dr. John Doe',
              title: 'Director of Exploration, ONGC',
              bio: 'Dr. Doe will be discussing the future of deep-water drilling and sustainable extraction methodologies in the current market.',
              isDarkMode: isDarkMode,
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
        onTap: () {
          // You can wire this up to URL Launcher later just like the main map!
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Opening Maps for $title...')),
          );
        },
      ),
    );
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
}