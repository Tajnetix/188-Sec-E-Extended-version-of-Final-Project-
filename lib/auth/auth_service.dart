import 'package:supabase_flutter/supabase_flutter.dart';

class AuthService {
  final SupabaseClient _supabase = Supabase.instance.client;

  // Sign up with email + password + username
  Future<AuthResponse> signUpWithEmailPassword(
      String email, String password, String username) async {
    return await _supabase.auth.signUp(
      email: email,
      password: password,
      data: {'username': username}, // trigger will use this
    );
  }

  // Sign in with email or username
  Future<AuthResponse> signInWithEmailOrUsername(
      String input, String password) async {
    String emailToUse = input;

    if (!input.contains('@')) {
      // Input is username, fetch email from profiles
      final userData = await _supabase
          .from('profiles')
          .select('email')
          .eq('username', input)
          .maybeSingle();

      if (userData == null || userData['email'] == null) {
        throw Exception("Username not found");
      }

      emailToUse = userData['email'] as String;
    }

    return await _supabase.auth.signInWithPassword(
      email: emailToUse,
      password: password,
    );
  }

  // Sign out
  Future<void> signOut() async {
    await _supabase.auth.signOut();
  }

  // Get current user profile
  Future<Map<String, dynamic>?> getCurrentUserProfile() async {
    final user = _supabase.auth.currentUser;
    if (user == null) return null;

    final data = await _supabase
        .from('profiles')
        .select()
        .eq('id', user.id)
        .maybeSingle();

    return data;
  }
}
