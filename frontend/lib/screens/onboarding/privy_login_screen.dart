import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../config/theme.dart';
import '../../services/privy_service.dart';
import '../../widgets/common/custom_button.dart';

class PrivyLoginScreen extends StatefulWidget {
  const PrivyLoginScreen({Key? key}) : super(key: key);

  @override
  State<PrivyLoginScreen> createState() => _PrivyLoginScreenState();
}

class _PrivyLoginScreenState extends State<PrivyLoginScreen> {
  bool _isLoading = false;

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
              
              // Login Button
              CustomButton(
                text: 'Sign In with Privy',
                onPressed: _handlePrivyLogin,
                isLoading: _isLoading,
                icon: Icons.login,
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

  Future<void> _handlePrivyLogin() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final result = await PrivyService.login(context);

      if (result != null && mounted) {
        // Successfully authenticated
        context.go('/home');
      } else if (mounted) {
        // Login cancelled or failed
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Login cancelled or failed. Please try again.'),
            backgroundColor: AppTheme.errorColor,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: ${e.toString()}'),
            backgroundColor: AppTheme.errorColor,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }
}
