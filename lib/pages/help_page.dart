import 'package:flutter/material.dart';

class HelpPage extends StatelessWidget {
  const HelpPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF6A0DAD),
      appBar: AppBar(
        title: const Text(
          'Help',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: const Color(0xFF6A0DAD),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
          onPressed: () {
            Navigator.pop(context); // Go back to settings page
          },
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: const [
            Text(
              "Help Center",
              style: TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 20),

            // Question 1
            Text(
              "Q1: How do I create a post?",
              style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 5),
            Text(
              "A1: Tap the '+' icon on the bottom navigation bar, fill in the item details (type, name, description, location), optionally upload an image, and press 'Post'. Your item will appear on the home page.",
              style: TextStyle(color: Colors.white70, fontSize: 16),
            ),
            SizedBox(height: 20),

            // Question 2
            Text(
              "Q2: How can I update or delete my post?",
              style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 5),
            Text(
              "A2: Tap on your post from the home page to open the item details page. Use the 'Update Post' button to edit or 'Delete Post' to remove it. Changes are reflected immediately on the home page.",
              style: TextStyle(color: Colors.white70, fontSize: 16),
            ),
            SizedBox(height: 20),

            // Question 3
            Text(
              "Q3: How do I contact the owner of an item?",
              style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 5),
            Text(
              "A3: On the item details page, tap the 'Contact Owner' button to see the owner's contact information or send a message via the app.",
              style: TextStyle(color: Colors.white70, fontSize: 16),
            ),
            SizedBox(height: 20),

            // Question 4
            Text(
              "Q4: How can I update my profile?",
              style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 5),
            Text(
              "A4: Go to the 'Profile' page and tap 'Update Profile'. You can change your profile picture and password. Username and email are displayed but cannot be changed.",
              style: TextStyle(color: Colors.white70, fontSize: 16),
            ),
            SizedBox(height: 20),

            // Question 5
            Text(
              "Q5: How do I log out?",
              style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 5),
            Text(
              "A5: Go to 'Settings' and tap 'Logout'. Confirm the action in the popup, and you will return to the login page.",
              style: TextStyle(color: Colors.white70, fontSize: 16),
            ),
            
          ],
        ),
      ),
    );
  }
}
