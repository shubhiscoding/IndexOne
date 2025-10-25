import 'package:flutter/material.dart';
import '../../config/theme.dart';
import '../../services/privy_service.dart';
import '../../widgets/common/custom_button.dart';
import 'otp_verification_screen.dart';

class PrivyLoginScreen extends StatefulWidget {
  const PrivyLoginScreen({Key? key}) : super(key: key);

  @override
  State<PrivyLoginScreen> createState() => _PrivyLoginScreenState();
}

class _PrivyLoginScreenState extends State<PrivyLoginScreen> {
  final _emailController = TextEditingController();
  bool _isLoading = false;
  String? _errorMessage;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppTheme.spacingL),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Spacer(),
              
              // Logo/Icon
              Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  gradient: AppTheme.primaryGradient,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.account_balance_wallet,
                  size: 60,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: AppTheme.spacingXL),
              
              // Title
              Text(
                'Welcome to IndexOne',
                style: AppTheme.headingLarge,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppTheme.spacingM),
              
              // Subtitle
              Text(
                'Invest in crypto indexes with ease.\nYour secure wallet will be created automatically.',
                style: AppTheme.bodyLarge.copyWith(
                  color: AppTheme.textSecondary,
                ),
                textAlign: TextAlign.center,
              ),
              
              const Spacer(),
              
              // Features
              _buildFeature(
                Icons.security,
                'Secure Wallet',
                'Your wallet is created and managed securely',
              ),
              const SizedBox(height: AppTheme.spacingM),
              _buildFeature(
                Icons.trending_up,
                'Easy Investing',
                'Invest in diversified crypto indexes',
              ),
              const SizedBox(height: AppTheme.spacingM),
              _buildFeature(
                Icons.account_balance_wallet,
                'Earn Commissions',
                'Create indexes and earn 1% on investments',
              ),
              
              const Spacer(),
              
              // Email Input
              TextField(
                controller: _emailController,
                decoration: InputDecoration(
                  labelText: 'Email Address',
                  hintText: 'Enter your email',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  prefixIcon: const Icon(Icons.email_outlined),
                  errorText: _errorMessage,
                ),
                keyboardType: TextInputType.emailAddress,
                enabled: !_isLoading,
              ),
              const SizedBox(height: AppTheme.spacingL),
              
              // Send OTP Button
              CustomButton(
                text: 'Send OTP',
                onPressed: _handleSendOtp,
                isLoading: _isLoading,
                icon: Icons.send,
              ),
              const SizedBox(height: AppTheme.spacingL),
              
              // Divider
              Row(
                children: const [
                  Expanded(child: Divider()),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: AppTheme.spacingM),
                    child: Text('OR'),
                  ),
                  Expanded(child: Divider()),
                ],
              ),
              const SizedBox(height: AppTheme.spacingL),
              
              // Twitter Login Button (TODO)
              OutlinedButton.icon(
                onPressed: null, // TODO: Implement Twitter login
                icon: const Icon(Icons.close), // TODO: Use Twitter icon
                label: const Text('Continue with X (Twitter)'),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              const SizedBox(height: AppTheme.spacingM),
              
              // Privacy notice
              Text(
                'By signing in, you agree to our Terms of Service and Privacy Policy',
                style: AppTheme.bodySmall.copyWith(
                  color: AppTheme.textTertiary,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppTheme.spacingL),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFeature(IconData icon, String title, String description) {
    return Row(
      children: [
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: AppTheme.primaryColor.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(
            icon,
            color: AppTheme.primaryColor,
            size: 24,
          ),
        ),
        const SizedBox(width: AppTheme.spacingM),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: AppTheme.bodyLarge.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                description,
                style: AppTheme.bodySmall.copyWith(
                  color: AppTheme.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _handleSendOtp() async {
    final email = _emailController.text.trim();

    // Validate email
    if (email.isEmpty || !email.contains('@')) {
      setState(() {
        _errorMessage = 'Please enter a valid email address';
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      // Send OTP via Privy
      final result = await PrivyService.sendEmailCode(email);

      if (!mounted) return;

      // Handle result using fold pattern
      result.fold(
        onSuccess: (_) {
          if (mounted) {
            // Navigate to OTP verification screen
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => OtpVerificationScreen(email: email),
              ),
            );
          }
        },
        onFailure: (error) {
          if (mounted) {
            setState(() {
              _errorMessage = error.message ?? 'Failed to send OTP. Please try again.';
            });
          }
        },
      );
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = 'Error: ${e.toString()}';
        });
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  // TODO: Implement Twitter login
  // Future<void> _handleTwitterLogin() async {
  //   setState(() {
  //     _isLoading = true;
  //     _errorMessage = null;
  //   });
  //
  //   try {
  //     final result = await PrivyService.loginWithTwitter();
  //
  //     if (!mounted) return;
  //
  //     result.fold(
  //       onSuccess: (user) async {
  //         // Get access token
  //         final token = await PrivyService.getAccessToken();
  //
  //         if (token != null) {
  //           // Send token to backend
  //           final backendResponse = await PrivyService.authenticateWithBackend(token);
  //
  //           if (backendResponse != null && mounted) {
  //             context.go('/home');
  //           } else if (mounted) {
  //             setState(() {
  //               _errorMessage = 'Failed to authenticate with backend';
  //             });
  //           }
  //         }
  //       },
  //       onFailure: (error) {
  //         if (mounted) {
  //           setState(() {
  //             _errorMessage = error.message ?? 'Twitter login failed';
  //           });
  //         }
  //       },
  //     );
  //   } catch (e) {
  //     if (mounted) {
  //       setState(() {
  //         _errorMessage = 'Error: ${e.toString()}';
  //       });
  //     }
  //   } finally {
  //     if (mounted) {
  //       setState(() {
  //         _isLoading = false;
  //       });
  //     }
  //   }
  // }
}
