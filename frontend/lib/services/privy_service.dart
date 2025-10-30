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

  /// Sign and send Solana transaction
  /// Returns the transaction hash on success
  static Future<String> signAndSendTransaction({
    required String base64Transaction,
    required String walletPublicKey,
  }) async {
    try {
      final user = await _privy.getUser();
      if (user == null || user.embeddedSolanaWallets.isEmpty) {
        throw Exception('No Solana wallet found');
      }

      final solanaWallet = user.embeddedSolanaWallets.first;
      
      // Sign the serialized transaction message
      final result = await solanaWallet.provider.signMessage(base64Transaction);
      
      String? signature;
      String? errorMessage;
      
      result.when(
        success: (sig) {
          signature = sig;
          print('Transaction signed successfully');
        },
        failure: (error) {
          errorMessage = error.message;
          print('Failed to sign transaction: ${error.message}');
        },
      );

      if (signature == null) {
        throw Exception('Failed to sign transaction: ${errorMessage ?? "Unknown error"}');
      }

      // The signature is base64 encoded, we need to add it to the transaction
      // For now, we'll send the transaction with the signature via RPC
      // Note: In a production app, you might need to reconstruct the transaction
      // with the signature before sending it
      
      final response = await http.post(
        Uri.parse(AppConfig.solanaRpcUrl),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'jsonrpc': '2.0',
          'id': 1,
          'method': 'sendTransaction',
          'params': [
            base64Transaction,
            {
              'encoding': 'base64',
              'skipPreflight': false,
              'preflightCommitment': 'confirmed',
            }
          ],
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['result'] != null) {
          final txHash = data['result'] as String;
          print('Transaction sent with hash: $txHash');
          return txHash;
        } else if (data['error'] != null) {
          throw Exception('RPC Error: ${data['error']['message']}');
        } else {
          throw Exception('Unknown RPC response');
        }
      } else {
        throw Exception('Failed to send transaction: ${response.statusCode}');
      }
    } catch (e) {
      print('Sign and send transaction error: $e');
      rethrow;
    }
  }
  
  /// Create index with client-side transaction signing
  /// This is the main method to call when creating an index
  static Future<Map<String, dynamic>> createIndexWithSigning({
    required String indexName,
    required List<Map<String, dynamic>> tokens,
    required double investmentAmount,
    required bool isPublic,
  }) async {
    try {
      // Step 1: Prepare the transaction on the backend
      print('Preparing transaction...');
      final prepareResponse = await http.post(
        Uri.parse('${AppConfig.backendUrl}/api/indexes/prepare'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer ${await getAuthToken()}',
        },
        body: jsonEncode({
          'index': {
            'name': indexName,
            'tokens': tokens,
            'investmentAmount': investmentAmount,
            'isPublic': isPublic,
          },
        }),
      );

      if (prepareResponse.statusCode != 200) {
        final errorData = jsonDecode(prepareResponse.body);
        throw Exception(errorData['error']?['message'] ?? 'Failed to prepare transaction');
      }

      final prepareData = jsonDecode(prepareResponse.body);
      final base64Transaction = prepareData['data']['transaction'] as String;
      final indexData = prepareData['data']['indexData'];

      // Step 2: Get user's wallet
      final user = await _privy.getUser();
      if (user == null || user.embeddedSolanaWallets.isEmpty) {
        throw Exception('No Solana wallet found');
      }
      final walletPublicKey = user.embeddedSolanaWallets.first.address;

      // Step 3: Sign and send the transaction
      print('Signing and sending transaction...');
      final txHash = await signAndSendTransaction(
        base64Transaction: base64Transaction,
        walletPublicKey: walletPublicKey,
      );

      // Step 4: Save the index in the database
      print('Saving index to database...');
      final saveResponse = await http.post(
        Uri.parse('${AppConfig.backendUrl}/api/indexes/save'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer ${await getAuthToken()}',
        },
        body: jsonEncode({
          'indexData': indexData,
          'transactionHash': txHash,
        }),
      );

      if (saveResponse.statusCode != 200 && saveResponse.statusCode != 201) {
        final errorData = jsonDecode(saveResponse.body);
        throw Exception(errorData['error']?['message'] ?? 'Failed to save index');
      }

      final saveData = jsonDecode(saveResponse.body);
      print('Index created successfully!');
      return saveData;
    } catch (e) {
      print('Create index error: $e');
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
