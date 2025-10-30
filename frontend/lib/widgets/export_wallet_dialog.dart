import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../config/theme.dart';

class ExportWalletDialog extends StatefulWidget {
  final String privateKey;

  const ExportWalletDialog({
    Key? key,
    required this.privateKey,
  }) : super(key: key);

  @override
  State<ExportWalletDialog> createState() => _ExportWalletDialogState();
}

class _ExportWalletDialogState extends State<ExportWalletDialog> {
  bool _isPrivateKeyVisible = false;

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppTheme.radiusL),
      ),
      child: Container(
        padding: const EdgeInsets.all(AppTheme.spacingL),
        constraints: const BoxConstraints(maxWidth: 450),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(AppTheme.spacingS),
                      decoration: BoxDecoration(
                        color: AppTheme.warningColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(AppTheme.radiusM),
                      ),
                      child: Icon(
                        Icons.key,
                        color: AppTheme.warningColor,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: AppTheme.spacingM),
                    Text(
                      'Export Wallet',
                      style: AppTheme.headingMedium,
                    ),
                  ],
                ),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.pop(context),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
              ],
            ),
            const SizedBox(height: AppTheme.spacingL),

            // Warning Message
            _buildWarningMessage(),
            const SizedBox(height: AppTheme.spacingL),

            // Private Key Label
            Text(
              'Private Key (Hex)',
              style: AppTheme.bodyMedium.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: AppTheme.spacingS),

            // Private Key Card
            _buildPrivateKeyCard(),
            const SizedBox(height: AppTheme.spacingL),

            // Security Tips
            _buildSecurityTips(),
            const SizedBox(height: AppTheme.spacingL),

            // Close Button
            // SizedBox(
            //   width: double.infinity,
            //   child: ElevatedButton(
            //     onPressed: () => Navigator.pop(context),
            //     style: ElevatedButton.styleFrom(
            //       backgroundColor: AppTheme.primaryColor,
            //       padding: const EdgeInsets.symmetric(vertical: AppTheme.spacingM),
            //       shape: RoundedRectangleBorder(
            //         borderRadius: BorderRadius.circular(AppTheme.radiusM),
            //       ),
            //     ),
            //     child: Text(
            //       'Close',
            //       style: AppTheme.bodyMedium.copyWith(
            //         color: Colors.white,
            //         fontWeight: FontWeight.w600,
            //       ),
            //     ),
            //   ),
            // ),
          ],
        ),
      ),
    );
  }

  Widget _buildWarningMessage() {
    return Container(
      padding: const EdgeInsets.all(AppTheme.spacingM),
      decoration: BoxDecoration(
        color: AppTheme.errorColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(AppTheme.radiusM),
        border: Border.all(
          color: AppTheme.errorColor.withOpacity(0.3),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.warning_amber_rounded,
            color: AppTheme.errorColor,
            size: 24,
          ),
          const SizedBox(width: AppTheme.spacingM),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Keep Your Private Key Safe!',
                  style: AppTheme.bodyMedium.copyWith(
                    color: AppTheme.errorColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Never share your private key with anyone. Anyone with access to it can control your wallet and steal your funds.',
                  style: AppTheme.bodySmall.copyWith(
                    color: AppTheme.textPrimary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPrivateKeyCard() {
    return Container(
      padding: const EdgeInsets.all(AppTheme.spacingM),
      decoration: BoxDecoration(
        color: AppTheme.cardColor,
        borderRadius: BorderRadius.circular(AppTheme.radiusM),
        border: Border.all(color: AppTheme.dividerColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Private Key Display
          SelectableText(
            _isPrivateKeyVisible 
                ? widget.privateKey 
                : '•' * 64,
            style: AppTheme.bodyMedium.copyWith(
              fontFamily: 'monospace',
              color: AppTheme.textPrimary,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: AppTheme.spacingM),
          
          // Action Buttons
          Row(
            children: [
              // Show/Hide Button
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () {
                    setState(() {
                      _isPrivateKeyVisible = !_isPrivateKeyVisible;
                    });
                  },
                  icon: Icon(
                    _isPrivateKeyVisible ? Icons.visibility_off : Icons.visibility,
                    size: 18,
                  ),
                  label: Text(
                    _isPrivateKeyVisible ? 'Hide' : 'Show',
                    style: AppTheme.bodySmall,
                  ),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: AppTheme.spacingS),
                    side: BorderSide(color: AppTheme.dividerColor),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppTheme.radiusM),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: AppTheme.spacingS),
              
              // Copy Button
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: _copyPrivateKey,
                  icon: const Icon(Icons.copy, size: 18, color: Colors.white),
                  label: Text(
                    'Copy',
                    style: AppTheme.bodySmall.copyWith(color: Colors.white),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryColor,
                    padding: const EdgeInsets.symmetric(vertical: AppTheme.spacingS),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppTheme.radiusM),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSecurityTips() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Security Tips:',
          style: AppTheme.bodyMedium.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: AppTheme.spacingS),
        _buildSecurityTip('Store your private key in a secure location'),
        _buildSecurityTip('Never share it via email, messaging apps, or screenshots'),
        _buildSecurityTip('Consider using a hardware wallet for large amounts'),
        _buildSecurityTip('Make a backup and store it safely offline'),
      ],
    );
  }

  Widget _buildSecurityTip(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppTheme.spacingS),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            margin: const EdgeInsets.only(top: 6),
            width: 4,
            height: 4,
            decoration: BoxDecoration(
              color: AppTheme.textSecondary,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: AppTheme.spacingS),
          Expanded(
            child: Text(
              text,
              style: AppTheme.bodySmall.copyWith(
                color: AppTheme.textSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _copyPrivateKey() {
    Clipboard.setData(ClipboardData(text: widget.privateKey));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Private key copied to clipboard'),
        backgroundColor: AppTheme.successColor,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );
  }
}
