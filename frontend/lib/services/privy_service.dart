import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;

class PrivyService {
  static const String _privyAppId = 'YOUR_PRIVY_APP_ID'; // TODO: Replace with actual Privy App ID
  static const String _baseUrl = 'https://auth.privy.io';
  static const _storage = FlutterSecureStorage();
  
  static const String _tokenKey = 'privy_auth_token';
  static const String _userKey = 'privy_user_data';

  /// Launch Privy authentication flow
  static Future<Map<String, dynamic>?> login(BuildContext context) async {
    try {
      // Launch Privy login in WebView
      final result = await Navigator.push<String>(
        context,
        MaterialPageRoute(
          builder: (context) => _PrivyLoginWebView(appId: _privyAppId),
          fullscreenDialog: true,
        ),
      );

      if (result == null) {
        return null; // User cancelled
      }

      // Parse the auth token from result
      final authToken = result;

      // Send token to backend for verification and user creation
      final backendResponse = await _sendTokenToBackend(authToken);

      if (backendResponse != null) {
        // Store token and user data
        await _storage.write(key: _tokenKey, value: authToken);
        await _storage.write(key: _userKey, value: jsonEncode(backendResponse['user']));
        
        return backendResponse;
      }

      return null;
    } catch (e) {
      print('Privy login error: $e');
      return null;
    }
  }

  /// Send Privy token to backend for verification
  static Future<Map<String, dynamic>?> _sendTokenToBackend(String authToken) async {
    try {
      final response = await http.post(
        Uri.parse('http://localhost:3000/api/auth/privy-login'), // TODO: Replace with production URL
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'authToken': authToken}),
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }

      return null;
    } catch (e) {
      print('Backend auth error: $e');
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
    await _storage.delete(key: _tokenKey);
    await _storage.delete(key: _userKey);
  }
}

/// WebView for Privy authentication
class _PrivyLoginWebView extends StatefulWidget {
  final String appId;

  const _PrivyLoginWebView({required this.appId});

  @override
  State<_PrivyLoginWebView> createState() => _PrivyLoginWebViewState();
}

class _PrivyLoginWebViewState extends State<_PrivyLoginWebView> {
  late final WebViewController _controller;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _initializeWebView();
  }

  void _initializeWebView() {
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageStarted: (url) {
            setState(() {
              _isLoading = true;
            });
          },
          onPageFinished: (url) {
            setState(() {
              _isLoading = false;
            });
            
            // Check if authentication is complete
            _checkAuthCompletion();
          },
          onNavigationRequest: (request) {
            // Intercept callback URLs
            if (request.url.contains('privy-callback')) {
              _handleCallback(request.url);
              return NavigationDecision.prevent;
            }
            return NavigationDecision.navigate;
          },
        ),
      )
      ..addJavaScriptChannel(
        'PrivyAuth',
        onMessageReceived: (message) {
          // Handle auth token from JavaScript
          Navigator.pop(context, message.message);
        },
      )
      ..loadRequest(
        Uri.parse('$_baseUrl/login?app_id=${widget.appId}'),
      );
  }

  void _checkAuthCompletion() async {
    // Inject JavaScript to check for auth token
    final token = await _controller.runJavaScriptReturningResult(
      '''
      (function() {
        try {
          const token = localStorage.getItem('privy:token');
          if (token) {
            return token;
          }
          return null;
        } catch (e) {
          return null;
        }
      })();
      '''
    );

    if (token != null && token.toString() != 'null') {
      final cleanToken = token.toString().replaceAll('"', '');
      Navigator.pop(context, cleanToken);
    }
  }

  void _handleCallback(String url) {
    // Parse token from callback URL
    final uri = Uri.parse(url);
    final token = uri.queryParameters['token'];
    
    if (token != null) {
      Navigator.pop(context, token);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Sign In with Privy'),
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Stack(
        children: [
          WebViewWidget(controller: _controller),
          if (_isLoading)
            const Center(
              child: CircularProgressIndicator(),
            ),
        ],
      ),
    );
  }
}
