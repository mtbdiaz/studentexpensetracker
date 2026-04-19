import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AuthProvider with ChangeNotifier {
  final SupabaseClient _supabase = Supabase.instance.client;
  Session? _session;

  AuthProvider() {
    _session = _supabase.auth.currentSession;
    _supabase.auth.onAuthStateChange.listen((data) {
      _session = data.session;
      notifyListeners();
    });
  }

  bool get isAuthenticated => _session != null;
  User? get user => _session?.user;
  String? get email => user?.email;
  
  // These get name/picture securely from user metadata stored in Supabase
  String? get fullName => user?.userMetadata?['full_name'];
  String? get avatarUrl => user?.userMetadata?['avatar_url'];

  String get loginType {
    if (user?.isAnonymous ?? false) return 'Guest';
    if (user?.appMetadata['provider'] == 'google') return 'Google';
    return 'Email';
  }

  // Safer Email Login with custom error message
  Future<void> loginWithEmail(String email, String password) async {
    try {
      await _supabase.auth.signInWithPassword(
        email: email.trim(),
        password: password,
      );
    } on AuthException catch (e) {
      debugPrint('Supabase Auth Error: ${e.message}');
      throw 'Invalid Email or Password! Please try again.';
    } catch (e) {
      debugPrint('Unexpected Login Error: $e');
      throw 'An error occurred. Please try again.';
    }
  }

  // Sign Up with Email
  Future<void> signUpWithEmail(String email, String password) async {
    await _supabase.auth.signUp(
      email: email.trim(),
      password: password,
    );
  }

  // Safer Google Sign-In with Scopes updated for Profile data
  Future<void> loginWithGoogle() async {
    try {
      final GoogleSignIn googleSignIn = GoogleSignIn(
        // ===> THIS IS THE KEY FIX HERE ===>
        // We MUST explicitly ask for 'profile' to get name/picture.
        scopes: ['email', 'profile'], 
        serverClientId: '364757622531-g3gsot5cje8bupl9fp5dbg8nn6t8plc8.apps.googleusercontent.com',
      );

      // Force Google to clear the cached account and show the list every time
      await googleSignIn.signOut();

      final GoogleSignInAccount? googleUser = await googleSignIn.signIn();

      if (googleUser == null) {
        throw ('Google sign-in cancelled.');
      }

      final GoogleSignInAuthentication googleAuth = await googleUser.authentication;

      if (googleAuth.idToken == null) {
        throw ('Oops! Google Token is null.');
      }

      // Sign in to Supabase with Google
      await _supabase.auth.signInWithIdToken(
        provider: OAuthProvider.google,
        idToken: googleAuth.idToken!,
        accessToken: googleAuth.accessToken,
      );

      // Extra safety check: Only allow @addu.edu.ph emails
      final currentUser = _supabase.auth.currentUser;
      if (currentUser != null && 
          currentUser.email != null && 
          !currentUser.email!.endsWith('@addu.edu.ph')) {
        
        await logout(); // Log out of Supabase
        await googleSignIn.signOut(); // Clear the bad Google selection
        throw ('Access Denied: Only @addu.edu.ph email addresses are allowed.');
      }

    } catch (e) {
      debugPrint('Google Sign-In Error: $e');
      rethrow; 
    }
  }

  // Guest Login
  Future<void> loginAsGuest() async {
    await _supabase.auth.signInAnonymously();
  }

  // Logout
  Future<void> logout() async {
    try {
      await _supabase.auth.signOut();
    } catch (e) {
      debugPrint('Logout error: $e');
    }
  }
}