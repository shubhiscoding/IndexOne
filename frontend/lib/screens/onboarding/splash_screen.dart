import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../config/theme.dart';
import '../../services/privy_service.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({Key? key}) : super(key: key);

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _checkAuthAndNavigate();
  }

  Future<void> _checkAuthAndNavigate() async {
    // Give a brief moment for the splash screen to show
    await Future.delayed(const Duration(milliseconds: 500));

    if (!mounted) return;

    try {
      // Check if user has an active Privy session
      final isAuthenticated = await PrivyService.checkAuthState();
      
      if (isAuthenticated) {
        // Get user details from Privy
        final user = await PrivyService.getCurrentUser();
        
        if (user != null) {
          // Get access token and authenticate with backend
          final accessToken = await PrivyService.getAccessToken();
          
          if (accessToken != null) {
            // Authenticate with backend to sync user data
            await PrivyService.authenticateWithBackend(accessToken);
          }
          
          // Navigate to home
          if (mounted) {
            context.go('/home');
          }
        } else {
          // No user found, go to welcome
          if (mounted) {
            context.go('/welcome');
          }
        }
      } else {
        // Not authenticated, go to welcome
        if (mounted) {
          context.go('/welcome');
        }
      }
    } catch (e) {
      print('Error during auth check: $e');
      // On error, go to welcome screen
      if (mounted) {
        context.go('/welcome');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppTheme.primaryGradient,
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.account_balance_wallet,
                  size: 60,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 24),
              const Text(
                'IndexOne',
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 48),
              const SizedBox(
                width: 40,
                height: 40,
                child: CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                  strokeWidth: 3,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
