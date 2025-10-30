import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import '../../config/theme.dart';
import '../../models/user_model.dart';
import '../../services/api_service.dart';
import '../../services/privy_service.dart';
import '../../widgets/bottom_nav_bar.dart';
import '../../widgets/deposit_dialog.dart';
import '../../widgets/withdraw_dialog.dart';
import '../../widgets/export_wallet_dialog.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({Key? key}) : super(key: key);

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _isLoading = true;
  User? _user;
  double _usdcBalance = 0.0;
  double _solReservedForGas = 0.0;
  double _totalSolInWallet = 0.0;
  double _totalPortfolioValue = 0.0;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    setState(() {
      _isLoading = true;
    });

    try {
      // Get user data from stored session
      final userData = await PrivyService.getUserData();
      
      // Get balances
      final usdcData = await ApiService.getUSDCBalance();
      final solGasData = await ApiService.getSolGasBalance();
      final portfolioData = await ApiService.getPortfolio();
      
      setState(() {
        _usdcBalance = usdcData['usdcBalance']?.toDouble() ?? 0.0;
        _solReservedForGas = solGasData['solReservedForGas']?.toDouble() ?? 0.0;
        _totalSolInWallet = solGasData['totalSolInWallet']?.toDouble() ?? 0.0;
        _totalPortfolioValue = portfolioData['totalValue']?.toDouble() ?? 0.0;
        
        // Create user from stored backend data
        if (userData != null) {
          _user = User(
            id: userData['id'] ?? 'unknown',
            email: userData['email'] ?? 'user@example.com',
            name: userData['name'] ?? 'User',
            walletAddress: userData['walletAddress'] ?? '',
            createdAt: userData['createdAt'] != null 
                ? DateTime.parse(userData['createdAt']) 
                : DateTime.now(),
            totalInvested: userData['totalInvested']?.toDouble() ?? 0.0,
            portfolioValue: _totalPortfolioValue,
            totalCommissionsEarned: userData['totalCommissionsEarned']?.toDouble() ?? 0.0,
          );
        } else {
          _user = User(
            id: 'unknown',
            email: 'user@example.com',
            name: 'User',
            walletAddress: '',
            createdAt: DateTime.now(),
            totalInvested: 0.0,
            portfolioValue: _totalPortfolioValue,
            totalCommissionsEarned: 0.0,
          );
        }
        
        _isLoading = false;
      });
    } catch (e) {
      print('Error loading profile: $e');
      setState(() {
        _isLoading = false;
      });
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to load profile: ${e.toString()}'),
            backgroundColor: AppTheme.errorColor,
          ),
        );
      }
    }
  }

  void _copyToClipboard(String text) {
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Copied to clipboard'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  void _showEditNameDialog() {
    final nameController = TextEditingController(text: _user?.name ?? '');
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit Name'),
        content: TextField(
          controller: nameController,
          decoration: const InputDecoration(
            labelText: 'Name',
            hintText: 'Enter your name',
          ),
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              final newName = nameController.text.trim();
              if (newName.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Name cannot be empty'),
                    backgroundColor: AppTheme.errorColor,
                  ),
                );
                return;
              }
              
              Navigator.pop(context);
              await _updateUserName(newName);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  Future<void> _updateUserName(String newName) async {
    try {
      // Show loading
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Updating name...'),
            duration: Duration(seconds: 1),
          ),
        );
      }

      // Call API to update user name
      await ApiService.updateUser(name: newName);
      
      // Update local state
      setState(() {
        _user = User(
          id: _user!.id,
          email: _user!.email,
          name: newName,
          walletAddress: _user!.walletAddress,
          createdAt: _user!.createdAt,
          totalInvested: _user!.totalInvested,
          portfolioValue: _user!.portfolioValue,
          totalCommissionsEarned: _user!.totalCommissionsEarned,
        );
      });

      // Update stored user data
      await PrivyService.updateStoredUserData({'name': newName});

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Name updated successfully!'),
            backgroundColor: AppTheme.successColor,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to update name: ${e.toString()}'),
            backgroundColor: AppTheme.errorColor,
          ),
        );
      }
    }
  }

  void _openDepositModal() async {
    if (_user?.walletAddress == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Wallet address not available'),
          backgroundColor: AppTheme.errorColor,
        ),
      );
      return;
    }

    await showDialog(
      context: context,
      builder: (context) => DepositDialog(
        walletAddress: _user!.walletAddress,
      ),
    );
    
    // Refresh balances after dialog closes
    await _loadProfile();
  }

  void _openWithdrawModal() async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => WithdrawDialog(
        maxAmount: _usdcBalance,
        onWithdraw: _handleWithdraw,
      ),
    );

    // Refresh balances if withdrawal was successful
    if (result == true) {
      await _loadProfile();
    }
  }

  Future<void> _handleWithdraw(double amount, String recipientAddress) async {
    try {
      // Send USDC using Privy
      final signature = await PrivyService.sendUSDC(
        recipientAddress: recipientAddress,
        amount: amount,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Withdrawal successful! Signature: ${signature.substring(0, 8)}...'),
            backgroundColor: AppTheme.successColor,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Withdrawal failed: ${e.toString()}'),
            backgroundColor: AppTheme.errorColor,
          ),
        );
      }
      rethrow;
    }
  }

  void _showExportWalletDialog() async {
    try {
      // TODO: Get actual private key from Privy
      // For now, using a placeholder
      final privateKey = await ApiService.exportPrivateKey();
      
      await showDialog(
        context: context,
        builder: (context) => ExportWalletDialog(
          privateKey: privateKey,
        ),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to export wallet: ${e.toString()}'),
            backgroundColor: AppTheme.errorColor,
          ),
        );
      }
    }
  }

  void _handleLogout() async {
    // Show confirmation dialog
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Logout'),
        content: const Text('Are you sure you want to logout?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(
              foregroundColor: AppTheme.errorColor,
            ),
            child: const Text('Logout'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        await PrivyService.logout();
        
        if (mounted) {
          // Navigate to login screen
          context.go('/login');
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Logout failed: ${e.toString()}'),
              backgroundColor: AppTheme.errorColor,
            ),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Profile'),
        automaticallyImplyLeading: false,
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert),
            onSelected: (value) {
              if (value == 'export') {
                _showExportWalletDialog();
              } else if (value == 'logout') {
                _handleLogout();
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'export',
                child: Row(
                  children: [
                    Icon(Icons.key, size: 20),
                    SizedBox(width: 12),
                    Text('Export Wallet'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'logout',
                child: Row(
                  children: [
                    Icon(Icons.logout, size: 20),
                    SizedBox(width: 12),
                    Text('Logout'),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadProfile,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(AppTheme.spacingL),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildProfileCard(),
                    const SizedBox(height: AppTheme.spacingL),
                    _buildInvestmentsSummaryCard(),
                    const SizedBox(height: 100),
                  ],
                ),
              ),
            ),
      bottomNavigationBar: const BottomNavBar(currentRoute: '/portfolio'),
    );
  }

  Widget _buildProfileCard() {
    return Container(
      padding: const EdgeInsets.all(AppTheme.spacingL),
      decoration: BoxDecoration(
        color: AppTheme.cardColor,
        borderRadius: BorderRadius.circular(AppTheme.radiusL),
        boxShadow: AppTheme.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Greeting with Edit Icon
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  'Hi ${_user?.name ?? 'User'}',
                  style: AppTheme.headingLarge,
                ),
              ),
              IconButton(
                icon: const Icon(
                  Icons.edit,
                  size: 20,
                ),
                onPressed: _showEditNameDialog,
                tooltip: 'Edit name',
              ),
            ],
          ),
          const SizedBox(height: AppTheme.spacingS),
          
          // Wallet Address
          GestureDetector(
            onTap: () => _copyToClipboard(_user?.walletAddress ?? ''),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    _user?.walletAddress ?? '',
                    style: AppTheme.bodySmall.copyWith(
                      color: AppTheme.textSecondary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 8),
                const Icon(
                  Icons.copy,
                  size: 16,
                  color: AppTheme.textSecondary,
                ),
              ],
            ),
          ),
          const SizedBox(height: AppTheme.spacingL),
          
          // Balance Section
          Row(
            children: [
              Expanded(
                child: _buildBalanceItem(
                  'USDC Balance',
                  '\$${_usdcBalance.toStringAsFixed(2)}',
                  Icons.account_balance_wallet,
                ),
              ),
              const SizedBox(width: AppTheme.spacingM),
              Expanded(
                child: _buildBalanceItem(
                  'SOL for Gas',
                  '${_solReservedForGas.toStringAsFixed(4)} SOL',
                  Icons.local_gas_station,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppTheme.spacingL),
          
          // Action Buttons
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: _openDepositModal,
                  icon: const Icon(Icons.add),
                  label: const Text('Deposit'),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),
              const SizedBox(width: AppTheme.spacingM),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _openWithdrawModal,
                  icon: const Icon(Icons.remove),
                  label: const Text('Withdraw'),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBalanceItem(String label, String value, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(AppTheme.spacingM),
      decoration: BoxDecoration(
        color: AppTheme.primaryColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(AppTheme.radiusM),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                icon,
                size: 16,
                color: AppTheme.primaryColor,
              ),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  label,
                  style: AppTheme.bodySmall.copyWith(
                    color: AppTheme.textSecondary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: AppTheme.bodyLarge.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInvestmentsSummaryCard() {
    return Container(
      padding: const EdgeInsets.all(AppTheme.spacingL),
      decoration: BoxDecoration(
        color: AppTheme.cardColor,
        borderRadius: BorderRadius.circular(AppTheme.radiusL),
        boxShadow: AppTheme.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'My Investments',
                style: AppTheme.headingMedium,
              ),
              IconButton(
                icon: const Icon(Icons.arrow_forward),
                onPressed: () {
                  context.push('/investments');
                },
              ),
            ],
          ),
          const SizedBox(height: AppTheme.spacingM),
          
          // Portfolio Value
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Portfolio Value',
                style: AppTheme.bodyMedium.copyWith(
                  color: AppTheme.textSecondary,
                ),
              ),
              Text(
                '\$${_totalPortfolioValue.toStringAsFixed(2)}',
                style: AppTheme.headingMedium.copyWith(
                  color: AppTheme.successColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppTheme.spacingS),
          
          // Total Invested
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Total Invested',
                style: AppTheme.bodyMedium.copyWith(
                  color: AppTheme.textSecondary,
                ),
              ),
              Text(
                '\$${_user?.totalInvested.toStringAsFixed(2) ?? '0.00'}',
                style: AppTheme.bodyLarge,
              ),
            ],
          ),
          const SizedBox(height: AppTheme.spacingS),
          
          // ROI
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Total Return',
                style: AppTheme.bodyMedium.copyWith(
                  color: AppTheme.textSecondary,
                ),
              ),
              Text(
                _calculateROI(),
                style: AppTheme.bodyLarge.copyWith(
                  color: _getROIColor(),
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _calculateROI() {
    final invested = _user?.totalInvested ?? 0.0;
    if (invested == 0) return '+0.00%';
    
    final profit = _totalPortfolioValue - invested;
    final roiPercent = (profit / invested) * 100;
    
    return '${roiPercent >= 0 ? '+' : ''}${roiPercent.toStringAsFixed(2)}%';
  }

  Color _getROIColor() {
    final invested = _user?.totalInvested ?? 0.0;
    if (invested == 0) return AppTheme.textPrimary;
    
    final profit = _totalPortfolioValue - invested;
    return profit >= 0 ? AppTheme.successColor : AppTheme.errorColor;
  }

}
