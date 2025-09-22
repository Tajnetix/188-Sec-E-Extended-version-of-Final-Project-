import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class ItemDetailsPage extends StatelessWidget {
  final Map<String, dynamic> item;

  const ItemDetailsPage({super.key, required this.item});

  /// Open default email app if available, otherwise open Gmail web
  void _contactOwner(String email) async {
    final Uri emailLaunchUri = Uri(
      scheme: 'mailto',
      path: email,
      queryParameters: {
        'subject': 'Regarding your Lost/Found item',
        'body': 'Hi, I saw your post about the item and would like to get in touch.'
      },
    );

    try {
      if (await canLaunchUrl(emailLaunchUri)) {
        // Try opening default email app first
        await launchUrl(emailLaunchUri, mode: LaunchMode.externalApplication);
      } else {
        // Fallback: open Gmail in browser
        final gmailWebUrl = Uri.parse(
            'https://mail.google.com/mail/?view=cm&to=$email&su=Regarding your Lost/Found item&body=Hi, I saw your post about the item and would like to get in touch.');
        if (await canLaunchUrl(gmailWebUrl)) {
          await launchUrl(gmailWebUrl, mode: LaunchMode.externalApplication);
        } else {
          debugPrint("Could not launch email or Gmail web for $email");
        }
      }
    } catch (e) {
      debugPrint("Error launching email: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    final imageUrl = item['image_url'] ?? '';
    final name = item['name'] ?? '';
    final description = item['description'] ?? '';
    final location = item['location'] ?? '';
    final type = item['type'] ?? '';
    final createdAt = item['created_at'] ?? '';
    final ownerEmail = item['owner_email'] ?? '';

    // Format date
    String displayTime = '';
    if (createdAt.isNotEmpty) {
      DateTime dt = DateTime.parse(createdAt);
      int hour = dt.hour;
      String amPm = hour >= 12 ? "PM" : "AM";
      hour = hour % 12 == 0 ? 12 : hour % 12;
      displayTime =
          "${dt.day.toString().padLeft(2, '0')}/${dt.month.toString().padLeft(2, '0')}/${dt.year} "
          "${hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')} $amPm";
    }

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 1,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          "Item Details",
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Item Image
            imageUrl.isNotEmpty
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.network(
                      imageUrl,
                      width: double.infinity,
                      height: 250,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) =>
                          Container(
                            height: 250,
                            color: Colors.grey[300],
                            child: const Center(child: Icon(Icons.image, size: 50)),
                          ),
                    ),
                  )
                : Container(
                    height: 250,
                    color: Colors.grey[300],
                    child: const Center(child: Icon(Icons.image, size: 50)),
                  ),
            const SizedBox(height: 16),

            // Item Type
            Text(
              type,
              style: const TextStyle(
                color: Colors.pink,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),

            // Item Name
            Text(
              name,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),

            // Description
            Text(
              "Description: $description",
              style: const TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 8),

            // Location
            Text(
              "Location: $location",
              style: const TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 8),

            // Posted Time
            Text(
              "Posted at: $displayTime",
              style: const TextStyle(fontSize: 14, color: Colors.grey),
            ),
            const SizedBox(height: 16),

            // Contact Owner Button
            Center(
              child: ElevatedButton.icon(
                onPressed: ownerEmail.isNotEmpty ? () => _contactOwner(ownerEmail) : null,
                icon: const Icon(Icons.email),
                label: const Text("Contact Owner"),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.pink,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  textStyle: const TextStyle(fontSize: 16),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
