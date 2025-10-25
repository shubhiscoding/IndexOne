import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../config/theme.dart';
import '../../services/privy_service.dart';
import '../../widgets/common/custom_button.dart';

class OtpVerificationScreen extends StatefulWidget {
  final String email;

  const OtpVerificationScreen({
    Key? key,
    required this.email,
  }) : super(key: key);

  @override
  State<OtpVerificationScreen> createState() => _OtpVerificationScreenState();
}

class _OtpVerificationScreenState extends State<OtpVerificationScreen> {
  final _otpController = TextEditingController();
  bool _isLoading = false;
  String? _errorMessage;

  @override
  void dispose() {
    _otpController.dispose();
    super.dispose();
  }

  Future<void> _verifyOtp() async {
    final code = _otpController.text.trim();

    if (code.isEmpty || code.length != 6) {
      setState(() {
        _errorMessage = 'Please enter the 6-digit OTP';
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      // Verify OTP with Privy
      final result = await PrivyService.verifyEmailCode(
        email: widget.email,
        code: code,
      );

      if (!mounted) return;

      // Check if verification was successful using fold pattern
      result.fold(
        onSuccess: (user) async {
          // Get access token
          final token = await PrivyService.getAccessToken();

          if (token != null) {
            // Send token to backend
            final backendResponse = await PrivyService.authenticateWithBackend(token);

            if (backendResponse != null && mounted) {
              // Successfully authenticated
              context.go('/home');
            } else if (mounted) {
              setState(() {
                _errorMessage = 'Failed to authenticate with backend';
                _isLoading = false;
              });
            }
          } else if (mounted) {
            setState(() {
              _errorMessage = 'Failed to get access token';
              _isLoading = false;
            });
          }
        },
        onFailure: (error) {
          if (mounted) {
            setState(() {
              _errorMessage = error.message ?? 'Invalid OTP. Please try again.';
              _isLoading = false;
            });
          }
        },
      );
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = 'Error: ${e.toString()}';
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _resendOtp() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final result = await PrivyService.sendEmailCode(widget.email);

      if (!mounted) return;

      result.fold(
        onSuccess: (_) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('OTP resent successfully!'),
                backgroundColor: AppTheme.successColor,
              ),
            );
            setState(() {
              _isLoading = false;
            });
          }
        },
        onFailure: (error) {
          if (mounted) {
            setState(() {
              _errorMessage = error.message ?? 'Failed to resend OTP';
              _isLoading = false;
            });
          }
        },
      );
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = 'Error: ${e.toString()}';
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Verify OTP'),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppTheme.spacingL),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: AppTheme.spacingXL),

              // Icon
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  gradient: AppTheme.primaryGradient,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.mail_outline,
                  size: 40,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: AppTheme.spacingXL),

              // Title
              Text(
                'Check Your Email',
                style: AppTheme.headingLarge,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppTheme.spacingM),

              // Subtitle
              Text(
                'We sent a 6-digit code to\n${widget.email}',
                style: AppTheme.bodyLarge.copyWith(
                  color: AppTheme.textSecondary,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppTheme.spacingXL),

              // OTP Input
              TextField(
                controller: _otpController,
                decoration: InputDecoration(
                  labelText: '6-Digit OTP',
                  hintText: 'Enter OTP',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  prefixIcon: const Icon(Icons.security),
                  errorText: _errorMessage,
                ),
                keyboardType: TextInputType.number,
                maxLength: 6,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 8,
                ),
                enabled: !_isLoading,
              ),
              const SizedBox(height: AppTheme.spacingL),

              // Verify Button
              CustomButton(
                text: 'Verify OTP',
                onPressed: _verifyOtp,
                isLoading: _isLoading,
                icon: Icons.check_circle,
              ),
              const SizedBox(height: AppTheme.spacingM),

              // Resend OTP
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    "Didn't receive the code? ",
                    style: AppTheme.bodyMedium.copyWith(
                      color: AppTheme.textSecondary,
                    ),
                  ),
                  TextButton(
                    onPressed: _isLoading ? null : _resendOtp,
                    child: const Text('Resend'),
                  ),
                ],
              ),
              const SizedBox(height: AppTheme.spacingM),

              // Change Email
              TextButton(
                onPressed: _isLoading
                    ? null
                    : () {
                        Navigator.pop(context);
                      },
                child: const Text('Change Email'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
