import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter_1/pages/welcome_page.dart';
import 'package:flutter_1/pages/create_post_page.dart';
import 'package:flutter_1/pages/home_page.dart';
import 'package:flutter_1/pages/profile_page.dart';
import 'package:flutter_1/pages/settings_page.dart';
import 'package:flutter_1/pages/login_page.dart';


void main() async {
  await Supabase.initialize(
    url: "https://idyajrdgvaojxhokwuag.supabase.co",
    anonKey:
        "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImlkeWFqcmRndmFvanhob2t3dWFnIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NTczNjUyNzYsImV4cCI6MjA3Mjk0MTI3Nn0.ygtOwpxgo1BryQpTfbLWqVSYqkHg8kZ0aeaxG7wFgBw",
  );
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Lost & Found App',
      debugShowCheckedModeBanner: false,
      home: const WelcomePage(), // Start with welcome
      routes: {
        '/welcome': (context) => const WelcomePage(),
        '/login': (context) => const LoginPage(),
        '/home': (context) => const HomePage(),
        '/createPost': (context) => const CreatePostPage(),
        '/profile': (context) => const ProfilePage(),
        '/settings': (context) => const SettingsPage(),
      },
    );
  }
}