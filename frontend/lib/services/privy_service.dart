import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:privy_flutter/privy_flutter.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;

class PrivyService {
  static late Privy _privy;
  static const _storage = FlutterSecureStorage();
  
  static const String _tokenKey = 'privy_auth_token';
  static const String _userKey = 'privy_user_data';
  static const String _backendUrl = 'https://360414df899d.ngrok-free.app'; // TODO: Replace with production URL

  /// Initialize Privy
  static void initialize() {
    final privyConfig = PrivyConfig(
      appId: "cmh4sd1ig049wjp0cahagk1gy",
      appClientId: "client-WY6SHr4YoFjAzn6cAXFZX9HVfmiMg9xG8tgeJSJZ5ewbb",
      logLevel: PrivyLogLevel.verbose,
    );

    _privy = Privy.init(config: privyConfig);
  }

  /// Get Privy instance
  static Privy get instance => _privy;

  /// Send OTP to email
  static Future<dynamic> sendEmailCode(String email) async {
    return await _privy.email.sendCode(email);
  }

  /// Verify email OTP and login
  static Future<dynamic> verifyEmailCode({
    required String email,
    required String code,
  }) async {
    return await _privy.email.loginWithCode(
      email: email,
      code: code,
    );
  }

  /// Login with Twitter (OAuth)
  /// TODO: Implement Twitter login
  /// Example:
  /// ```dart
  /// final result = await _privy.oAuth.login(
  ///   provider: OAuthProvider.twitter,
  ///   appUrlScheme: 'indexone', // Configure this in your app
  /// );
  /// ```
  static Future<dynamic> loginWithTwitter() async {
    // TODO: Implement Twitter OAuth login
    throw UnimplementedError('Twitter login not yet implemented');
  }

  /// Get access token from authenticated user
  static Future<String?> getAccessToken() async {
    try {
      final user = await _privy.getUser();
      if (user != null) {
        final tokenResult = await user.getAccessToken();
        String? token;
        tokenResult.fold(
          onSuccess: (t) {
            token = t;
          },
          onFailure: (error) {
            print('Failed to get access token: ${error.message}');
            token = null;
          },
        );
        return token;
      }
      return null;
    } catch (e) {
      print('Error getting access token: $e');
      return null;
    }
  }

  /// Send auth token to backend for verification and user creation
  static Future<Map<String, dynamic>?> authenticateWithBackend(String authToken) async {
    try {
      final response = await http.post(
        Uri.parse('$_backendUrl/api/auth/privy-login'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'authToken': authToken}),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        
        // Store token and user data locally
        await _storage.write(key: _tokenKey, value: authToken);
        await _storage.write(key: _userKey, value: jsonEncode(data['user']));
        
        return data;
      } else {
        print('Backend authentication failed: ${response.statusCode}');
        print('Response: ${response.body}');
        return null;
      }
    } catch (e) {
      print('Backend auth error: $e');
      return null;
    }
  }

  /// Check current authentication state
  static Future<bool> checkAuthState() async {
    try {
      final authState = await _privy.getAuthState();
      return authState is Authenticated;
    } catch (e) {
      print('Error checking auth state: $e');
      return false;
    }
  }

  /// Get current Privy user
  static Future<PrivyUser?> getCurrentUser() async {
    try {
      return await _privy.getUser();
    } catch (e) {
      print('Error getting current user: $e');
      return null;
    }
  }

  /// Get stored auth token
  static Future<String?> getAuthToken() async {
    return await _storage.read(key: _tokenKey);
  }

  /// Get stored user data
  static Future<Map<String, dynamic>?> getUserData() async {
    final userJson = await _storage.read(key: _userKey);
    if (userJson != null) {
      return jsonDecode(userJson);
    }
    return null;
  }

  /// Check if user is authenticated
  static Future<bool> isAuthenticated() async {
    final token = await getAuthToken();
    return token != null;
  }

  /// Logout user
  static Future<void> logout() async {
    try {
      await _privy.logout();
      await _storage.delete(key: _tokenKey);
      await _storage.delete(key: _userKey);
    } catch (e) {
      print('Logout error: $e');
    }
  }
}
