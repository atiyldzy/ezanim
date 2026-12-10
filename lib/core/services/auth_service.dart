import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:hive/hive.dart';
import '../constants/supabase_constants.dart';

class AuthService {
  final SupabaseClient _client = Supabase.instance.client;

  /// Starts the Google Sign In process via Native Google Sign-In with automatic OAuth fallback.
  Future<AuthResponse?> signInWithGoogle() async {
    final hasValidClientId = SupabaseConstants.googleWebClientId.isNotEmpty && 
        SupabaseConstants.googleWebClientId != 'YOUR_WEB_CLIENT_ID';

    // 1. Try Native Google Sign-In if client ID is configured
    if (hasValidClientId) {
      try {
        final GoogleSignIn googleSignIn = GoogleSignIn(
          serverClientId: SupabaseConstants.googleWebClientId,
          scopes: ['email', 'profile'],
        );
        
        // Ensure fresh account picker
        await googleSignIn.signOut();
        
        final googleUser = await googleSignIn.signIn();
        if (googleUser == null) {
          throw Exception('Kullanıcı Google seçimini iptal etti.');
        }
        
        final googleAuth = await googleUser.authentication;
        final accessToken = googleAuth.accessToken;
        final idToken = googleAuth.idToken;

        if (idToken != null) {
          final res = await _client.auth.signInWithIdToken(
            provider: OAuthProvider.google,
            idToken: idToken,
            accessToken: accessToken,
          );
          return res;
        } else {
          debugPrint('Google idToken is null, trying OAuth...');
        }
      } catch (e) {
        debugPrint('Native Google Sign-In error: $e');
        if (e.toString().contains('iptal')) {
          rethrow;
        }
        // Fallback to OAuth if Native throws
        try {
          await _client.auth.signInWithOAuth(
            OAuthProvider.google,
            redirectTo: 'ezanim://login-callback',
            authScreenLaunchMode: LaunchMode.inAppBrowserView,
          );
          return null;
        } catch (oauthError) {
          throw Exception('Google Giriş Hatası: $e | OAuth: $oauthError');
        }
      }
    }

    // 2. Seamless Supabase Web / App OAuth Fallback
    await _client.auth.signInWithOAuth(
      OAuthProvider.google,
      redirectTo: 'ezanim://login-callback',
      authScreenLaunchMode: LaunchMode.inAppBrowserView,
    );
    return null;
  }

  /// Handles user profile creation or update upon successful login
  Future<void> syncUserProfile() async {
    final user = _client.auth.currentUser;
    if (user != null) {
      final String? email = user.email;
      final String? displayName = user.userMetadata?['full_name'] ?? 
                                  user.userMetadata?['name'] ?? 
                                  user.userMetadata?['preferred_username'] ?? 
                                  (email != null ? email.split('@').first : 'Kullanıcı');
      final String? avatarUrl = user.userMetadata?['avatar_url'] ?? '🧑';

      try {
        final box = Hive.box('settingsBox');
        if (displayName != null && displayName.isNotEmpty) {
          await box.put('userDisplayName', displayName);
        }
        if (box.get('userAvatarEmoji') == null) {
          await box.put('userAvatarEmoji', '🧑');
        }
      } catch (e) {
        debugPrint('Hive profile cache error: $e');
      }

      try {
        await _client.from('profiles').upsert({
          'id': user.id,
          'email': email,
          'display_name': displayName,
          'avatar_url': avatarUrl,
          'plan_type': 'free',
          'updated_at': DateTime.now().toIso8601String(),
        });
      } catch (e) {
        debugPrint('Profile Sync Error (Timeout or DB issue): $e');
      }
    }
  }

  /// Update specific fields in the profiles table's app_data JSONB column
  Future<void> syncAppData(Map<String, dynamic> dataToMerge) async {
    final user = _client.auth.currentUser;
    if (user == null) return;
    
    try {
      // First, get current app_data to merge locally
      final response = await _client
          .from('profiles')
          .select('app_data')
          .eq('id', user.id)
          .maybeSingle();
          
      Map<String, dynamic> currentData = {};
      if (response != null && response['app_data'] != null) {
        currentData = Map<String, dynamic>.from(response['app_data']);
      }
      
      // Merge new data
      currentData.addAll(dataToMerge);
      
      // Upsert it back
      await _client.from('profiles').update({
        'app_data': currentData,
        'updated_at': DateTime.now().toIso8601String(),
      }).eq('id', user.id).timeout(const Duration(seconds: 5));
    } catch (e) {
      debugPrint('Sync AppData Error: $e');
    }
  }

  /// Get the app_data JSONB column from profiles table
  Future<Map<String, dynamic>> getAppData() async {
    final user = _client.auth.currentUser;
    if (user == null) return {};
    
    try {
      final response = await _client
          .from('profiles')
          .select('app_data')
          .eq('id', user.id)
          .maybeSingle();
          
      if (response != null && response['app_data'] != null) {
        return Map<String, dynamic>.from(response['app_data']);
      }
    } catch (e) {
      debugPrint('Get AppData Error: $e');
    }
    return {};
  }

  /// Returns true if the user is using the app as a guest
  bool get isGuest {
    final session = _client.auth.currentSession;
    if (session != null) return false;
    final box = Hive.box('settingsBox');
    return box.get('isGuest', defaultValue: false) as bool;
  }

  /// Returns true if the user has an active authenticated account
  bool get isAuthenticated {
    return _client.auth.currentUser != null;
  }

  User? get currentUser => _client.auth.currentUser;

  /// Sign in as a guest
  Future<void> signInAsGuest() async {
    final box = Hive.box('settingsBox');
    await box.put('isGuest', true);
    await box.put('isLoggedIn', false);
  }

  /// Sign out the current user and clear local session flags
  Future<void> signOut() async {
    try {
      final box = Hive.box('settingsBox');
      await box.put('isLoggedIn', false);
      await box.put('isGuest', false);
      await _client.auth.signOut();
    } catch (e) {
      debugPrint('SignOut Error: $e');
    }
  }
}
