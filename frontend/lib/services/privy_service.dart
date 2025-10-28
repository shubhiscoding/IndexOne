import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:privy_flutter/privy_flutter.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/app_config.dart';

class PrivyService {
  static late Privy _privy;
  static const _storage = FlutterSecureStorage();

  /// Initialize Privy
  static void initialize() {
    final privyConfig = PrivyConfig(
      appId: AppConfig.privyAppId,
      appClientId: AppConfig.privyAppClientId,
      logLevel: AppConfig.enableVerboseLogging 
          ? PrivyLogLevel.verbose 
          : PrivyLogLevel.error,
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
        Uri.parse('${AppConfig.backendUrl}${AppConfig.authEndpoint}'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'authToken': authToken}),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        
        // Store token and user data locally
        await _storage.write(key: AppConfig.tokenKey, value: authToken);
        await _storage.write(key: AppConfig.userKey, value: jsonEncode(data['user']));
        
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
    return await _storage.read(key: AppConfig.tokenKey);
  }

  /// Get stored user data
  static Future<Map<String, dynamic>?> getUserData() async {
    final userJson = await _storage.read(key: AppConfig.userKey);
    if (userJson != null) {
      final user = await _privy.getUser();
      final obj = jsonDecode(userJson);
      obj['walletAddress'] = user?.embeddedSolanaWallets.first.address;
      return obj;
    }
    return null;
  }

  /// Update stored user data
  static Future<void> updateStoredUserData(Map<String, dynamic> updates) async {
    final userJson = await _storage.read(key: AppConfig.userKey);
    if (userJson != null) {
      final userData = jsonDecode(userJson);
      userData.addAll(updates);
      await _storage.write(
        key: AppConfig.userKey,
        value: jsonEncode(userData),
      );
    }
  }

  /// Check if user is authenticated
  static Future<bool> isAuthenticated() async {
    final token = await getAuthToken();
    return token != null;
  }

  /// Open funding modal
  static Future<void> fundWallet() async {
    try {
      // Privy's funding modal for deposits
      // await _privy.fundWallet();
      throw UnimplementedError('Fund wallet not yet implemented');
    } catch (e) {
      print('Fund wallet error: $e');
      rethrow;
    }
  }

  /// Export wallet for withdrawals
  static Future<void> exportWallet(String walletAddress) async {
    try {
      // Privy's export wallet modal
      // await _privy.exportWallet(walletAddress);
      throw UnimplementedError('Export wallet not yet implemented');
    } catch (e) {
      print('Export wallet error: $e');
      rethrow;
    }
  }

  /// Send USDC transaction
  static Future<String> sendUSDC({
    required String recipientAddress,
    required double amount,
  }) async {
    try {
      // This is a placeholder for the actual Privy transaction implementation
      // In a real implementation, you would:
      // 1. Get the user's embedded Solana wallet
      // 2. Create a USDC SPL token transfer instruction
      // 3. Build and sign the transaction using Privy
      // 4. Send the transaction to the Solana network
      
      // For now, we'll throw an unimplemented error with instructions
      throw UnimplementedError(
        'USDC transfer requires Privy SDK integration. '
        'You need to:\n'
        '1. Get the wallet using _privy.getUser()\n'
        '2. Create a USDC transfer instruction\n'
        '3. Use signAndSendTransaction from Privy\n'
        'Recipient: $recipientAddress\n'
        'Amount: $amount USDC'
      );
    } catch (e) {
      print('Send USDC error: $e');
      rethrow;
    }
  }

  /// Logout user
  static Future<void> logout() async {
    try {
      await _privy.logout();
      await _storage.delete(key: AppConfig.tokenKey);
      await _storage.delete(key: AppConfig.userKey);
    } catch (e) {
      print('Logout error: $e');
    }
  }
}
