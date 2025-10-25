import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../config/theme.dart';
import '../../models/token_model.dart';
import '../../widgets/common/custom_button.dart';

class CreateIndexScreen extends StatefulWidget {
  const CreateIndexScreen({Key? key}) : super(key: key);

  @override
  State<CreateIndexScreen> createState() => _CreateIndexScreenState();
}

class _CreateIndexScreenState extends State<CreateIndexScreen> {
  int _currentStep = 0;
  final _nameController = TextEditingController();
  final List<TokenAllocation> _selectedTokens = [];
  bool _isPublished = false;
  bool _isLoading = false;

  final List<Token> _availableTokens = [
    Token(id: 'btc', symbol: 'BTC', name: 'Bitcoin', iconUrl: '', currentPrice: 45000, priceChange24h: 2.5),
    Token(id: 'eth', symbol: 'ETH', name: 'Ethereum', iconUrl: '', currentPrice: 3000, priceChange24h: 3.2),
    Token(id: 'sol', symbol: 'SOL', name: 'Solana', iconUrl: '', currentPrice: 100, priceChange24h: 5.1),
    Token(id: 'matic', symbol: 'MATIC', name: 'Polygon', iconUrl: '', currentPrice: 0.85, priceChange24h: -1.2),
    Token(id: 'avax', symbol: 'AVAX', name: 'Avalanche', iconUrl: '', currentPrice: 35, priceChange24h: 4.3),
    Token(id: 'dot', symbol: 'DOT', name: 'Polkadot', iconUrl: '', currentPrice: 7.5, priceChange24h: 2.1),
    Token(id: 'uni', symbol: 'UNI', name: 'Uniswap', iconUrl: '', currentPrice: 25, priceChange24h: 3.8),
    Token(id: 'link', symbol: 'LINK', name: 'Chainlink', iconUrl: '', currentPrice: 15, priceChange24h: 1.9),
    Token(id: 'aave', symbol: 'AAVE', name: 'Aave', iconUrl: '', currentPrice: 180, priceChange24h: 4.5),
    Token(id: 'atom', symbol: 'ATOM', name: 'Cosmos', iconUrl: '', currentPrice: 12, priceChange24h: 2.7),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Create Index'),
        actions: [
          if (_currentStep > 0)
            TextButton(
              onPressed: () {
                setState(() {
                  _currentStep--;
                });
              },
              child: const Text('Back'),
            ),
        ],
      ),
      body: _buildStepContent(),
      bottomNavigationBar: _buildBottomBar(),
    );
  }

  Widget _buildStepContent() {
    switch (_currentStep) {
      case 0:
        return _buildNameStep();
      case 1:
        return _buildTokenSelectionStep();
      case 2:
        return _buildAllocationStep();
      case 3:
        return _buildReviewStep();
      default:
        return const SizedBox.shrink();
    }
  }

  Widget _buildNameStep() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppTheme.spacingL),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Name Your Index',
            style: AppTheme.headingLarge,
          ),
          const SizedBox(height: AppTheme.spacingM),
          Text(
            'Choose a descriptive name that reflects your investment strategy',
            style: AppTheme.bodyMedium,
          ),
          const SizedBox(height: AppTheme.spacingXL),
          TextField(
            controller: _nameController,
            decoration: const InputDecoration(
              labelText: 'Index Name',
              hintText: 'e.g., Blue Chip Crypto, DeFi Leaders',
              prefixIcon: Icon(Icons.label_outline),
            ),
            maxLength: 50,
          ),
          const SizedBox(height: AppTheme.spacingL),
          Container(
            padding: const EdgeInsets.all(AppTheme.spacingM),
            decoration: BoxDecoration(
              color: AppTheme.primaryColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(AppTheme.radiusM),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.lightbulb_outline,
                  color: AppTheme.primaryColor,
                  size: 20,
                ),
                const SizedBox(width: AppTheme.spacingM),
                Expanded(
                  child: Text(
                    'Tip: Use clear, professional names that investors can easily understand',
                    style: AppTheme.bodySmall.copyWith(
                      color: AppTheme.primaryColor,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTokenSelectionStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.all(AppTheme.spacingL),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Select Tokens',
                style: AppTheme.headingLarge,
              ),
              const SizedBox(height: AppTheme.spacingM),
              Text(
                'Choose 2-10 tokens for your index',
                style: AppTheme.bodyMedium,
              ),
              const SizedBox(height: AppTheme.spacingM),
              if (_selectedTokens.isNotEmpty)
                Container(
                  padding: const EdgeInsets.all(AppTheme.spacingM),
                  decoration: BoxDecoration(
                    color: AppTheme.successColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(AppTheme.radiusM),
                  ),
                  child: Text(
                    '${_selectedTokens.length} token${_selectedTokens.length != 1 ? 's' : ''} selected',
                    style: AppTheme.bodyMedium.copyWith(
                      color: AppTheme.successColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
            ],
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: AppTheme.spacingL),
            itemCount: _availableTokens.length,
            itemBuilder: (context, index) {
              final token = _availableTokens[index];
              final isSelected = _selectedTokens.any((t) => t.token.id == token.id);
              return _buildTokenItem(token, isSelected);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildTokenItem(Token token, bool isSelected) {
    final isPositive = token.priceChange24h >= 0;
    return GestureDetector(
      onTap: () {
        setState(() {
          if (isSelected) {
            _selectedTokens.removeWhere((t) => t.token.id == token.id);
          } else {
            if (_selectedTokens.length < 10) {
              _selectedTokens.add(TokenAllocation(token: token, percentage: 0));
            } else {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Maximum 10 tokens allowed')),
              );
            }
          }
        });
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: AppTheme.spacingM),
        padding: const EdgeInsets.all(AppTheme.spacingM),
        decoration: BoxDecoration(
          color: isSelected ? AppTheme.primaryColor.withOpacity(0.1) : AppTheme.cardColor,
          borderRadius: BorderRadius.circular(AppTheme.radiusM),
          border: Border.all(
            color: isSelected ? AppTheme.primaryColor : AppTheme.dividerColor,
            width: isSelected ? 2 : 1,
          ),
          boxShadow: isSelected ? [] : AppTheme.cardShadow,
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: AppTheme.primaryColor.withOpacity(0.2),
                borderRadius: BorderRadius.circular(24),
              ),
              child: Center(
                child: Text(
                  token.symbol[0],
                  style: AppTheme.headingSmall.copyWith(
                    color: AppTheme.primaryColor,
                  ),
                ),
              ),
            ),
            const SizedBox(width: AppTheme.spacingM),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    token.symbol,
                    style: AppTheme.bodyLarge.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    token.name,
                    style: AppTheme.bodySmall,
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '\$${token.currentPrice.toStringAsFixed(2)}',
                  style: AppTheme.bodyLarge.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  '${isPositive ? '+' : ''}${token.priceChange24h.toStringAsFixed(2)}%',
                  style: AppTheme.bodySmall.copyWith(
                    color: isPositive ? AppTheme.successColor : AppTheme.errorColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(width: AppTheme.spacingM),
            Icon(
              isSelected ? Icons.check_circle : Icons.circle_outlined,
              color: isSelected ? AppTheme.primaryColor : AppTheme.textTertiary,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAllocationStep() {
    final totalAllocation = _selectedTokens.fold<double>(
      0,
      (sum, item) => sum + item.percentage,
    );
    final isValid = (totalAllocation - 100).abs() < 0.01;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.all(AppTheme.spacingL),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Set Allocations',
                style: AppTheme.headingLarge,
              ),
              const SizedBox(height: AppTheme.spacingM),
              Text(
                'Distribute 100% across your selected tokens',
                style: AppTheme.bodyMedium,
              ),
              const SizedBox(height: AppTheme.spacingM),
              Container(
                padding: const EdgeInsets.all(AppTheme.spacingM),
                decoration: BoxDecoration(
                  color: isValid
                      ? AppTheme.successColor.withOpacity(0.1)
                      : AppTheme.warningColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(AppTheme.radiusM),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Total Allocation',
                      style: AppTheme.bodyLarge.copyWith(
                        fontWeight: FontWeight.w600,
                        color: isValid ? AppTheme.successColor : AppTheme.warningColor,
                      ),
                    ),
                    Text(
                      '${totalAllocation.toStringAsFixed(1)}%',
                      style: AppTheme.headingMedium.copyWith(
                        color: isValid ? AppTheme.successColor : AppTheme.warningColor,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: AppTheme.spacingL),
            itemCount: _selectedTokens.length,
            itemBuilder: (context, index) {
              return _buildAllocationItem(index);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildAllocationItem(int index) {
    final allocation = _selectedTokens[index];
    return Container(
      margin: const EdgeInsets.only(bottom: AppTheme.spacingM),
      padding: const EdgeInsets.all(AppTheme.spacingM),
      decoration: BoxDecoration(
        color: AppTheme.cardColor,
        borderRadius: BorderRadius.circular(AppTheme.radiusM),
        boxShadow: AppTheme.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppTheme.primaryColor.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Center(
                  child: Text(
                    allocation.token.symbol[0],
                    style: AppTheme.bodyLarge.copyWith(
                      color: AppTheme.primaryColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: AppTheme.spacingM),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      allocation.token.symbol,
                      style: AppTheme.bodyLarge.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      allocation.token.name,
                      style: AppTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              Text(
                '${allocation.percentage.toStringAsFixed(1)}%',
                style: AppTheme.headingSmall,
              ),
            ],
          ),
          const SizedBox(height: AppTheme.spacingM),
          Row(
            children: [
              Expanded(
                child: Slider(
                  value: allocation.percentage,
                  min: 0,
                  max: 100,
                  divisions: 100,
                  label: '${allocation.percentage.toStringAsFixed(1)}%',
                  onChanged: (value) {
                    setState(() {
                      _selectedTokens[index] = TokenAllocation(
                        token: allocation.token,
                        percentage: value,
                      );
                    });
                  },
                ),
              ),
              SizedBox(
                width: 80,
                child: TextField(
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    suffixText: '%',
                    isDense: true,
                  ),
                  controller: TextEditingController(
                    text: allocation.percentage.toStringAsFixed(1),
                  ),
                  onSubmitted: (value) {
                    final percentage = double.tryParse(value) ?? 0;
                    setState(() {
                      _selectedTokens[index] = TokenAllocation(
                        token: allocation.token,
                        percentage: percentage.clamp(0, 100),
                      );
                    });
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildReviewStep() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppTheme.spacingL),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Review & Publish',
            style: AppTheme.headingLarge,
          ),
          const SizedBox(height: AppTheme.spacingM),
          Text(
            'Review your index details before creating',
            style: AppTheme.bodyMedium,
          ),
          const SizedBox(height: AppTheme.spacingXL),
          
          // Index Name
          Container(
            padding: const EdgeInsets.all(AppTheme.spacingM),
            decoration: BoxDecoration(
              color: AppTheme.cardColor,
              borderRadius: BorderRadius.circular(AppTheme.radiusM),
              boxShadow: AppTheme.cardShadow,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Index Name',
                  style: AppTheme.bodySmall,
                ),
                const SizedBox(height: 4),
                Text(
                  _nameController.text,
                  style: AppTheme.headingMedium,
                ),
              ],
            ),
          ),
          const SizedBox(height: AppTheme.spacingM),
          
          // Allocations
          Container(
            padding: const EdgeInsets.all(AppTheme.spacingM),
            decoration: BoxDecoration(
              color: AppTheme.cardColor,
              borderRadius: BorderRadius.circular(AppTheme.radiusM),
              boxShadow: AppTheme.cardShadow,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Token Allocations',
                  style: AppTheme.bodySmall,
                ),
                const SizedBox(height: AppTheme.spacingM),
                ..._selectedTokens.map((allocation) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            allocation.token.symbol,
                            style: AppTheme.bodyLarge,
                          ),
                        ),
                        Text(
                          '${allocation.percentage.toStringAsFixed(1)}%',
                          style: AppTheme.bodyLarge.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ],
            ),
          ),
          const SizedBox(height: AppTheme.spacingL),
          
          // Publish Toggle
          Container(
            padding: const EdgeInsets.all(AppTheme.spacingM),
            decoration: BoxDecoration(
              color: AppTheme.cardColor,
              borderRadius: BorderRadius.circular(AppTheme.radiusM),
              boxShadow: AppTheme.cardShadow,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Publish Index',
                            style: AppTheme.bodyLarge.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Make your index discoverable and earn 1% commission',
                            style: AppTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    Switch(
                      value: _isPublished,
                      onChanged: (value) {
                        setState(() {
                          _isPublished = value;
                        });
                      },
                    ),
                  ],
                ),
                if (_isPublished) ...[
                  const SizedBox(height: AppTheme.spacingM),
                  Container(
                    padding: const EdgeInsets.all(AppTheme.spacingM),
                    decoration: BoxDecoration(
                      color: AppTheme.successColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(AppTheme.radiusM),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.info_outline,
                          color: AppTheme.successColor,
                          size: 20,
                        ),
                        const SizedBox(width: AppTheme.spacingM),
                        Expanded(
                          child: Text(
                            'Your allocation percentages will remain private',
                            style: AppTheme.bodySmall.copyWith(
                              color: AppTheme.successColor,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomBar() {
    return Container(
      padding: const EdgeInsets.all(AppTheme.spacingL),
      decoration: BoxDecoration(
        color: AppTheme.cardColor,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: SafeArea(
        child: CustomButton(
          text: _getButtonText(),
          onPressed: _canProceed() ? _handleNext : () {},
          isLoading: _isLoading,
        ),
      ),
    );
  }

  String _getButtonText() {
    switch (_currentStep) {
      case 0:
        return 'Continue';
      case 1:
        return 'Set Allocations';
      case 2:
        return 'Review';
      case 3:
        return 'Create Index';
      default:
        return 'Continue';
    }
  }

  bool _canProceed() {
    switch (_currentStep) {
      case 0:
        return _nameController.text.trim().isNotEmpty;
      case 1:
        return _selectedTokens.length >= 2;
      case 2:
        final totalAllocation = _selectedTokens.fold<double>(
          0,
          (sum, item) => sum + item.percentage,
        );
        return (totalAllocation - 100).abs() < 0.01;
      case 3:
        return true;
      default:
        return false;
    }
  }

  Future<void> _handleNext() async {
    if (_currentStep < 3) {
      setState(() {
        _currentStep++;
      });
    } else {
      // Create index
      setState(() {
        _isLoading = true;
      });

      // TODO: Implement actual index creation
      // 1. Call backend API to create index
      // 2. Store allocations privately
      // 3. Optionally publish index

      await Future.delayed(const Duration(seconds: 2));

      if (mounted) {
        setState(() {
          _isLoading = false;
        });
        
        _showSuccessDialog();
      }
    }
  }

  void _showSuccessDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTheme.radiusL),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: AppTheme.successColor.withOpacity(0.2),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.check_circle,
                color: AppTheme.successColor,
                size: 48,
              ),
            ),
            const SizedBox(height: AppTheme.spacingL),
            Text(
              'Index Created!',
              style: AppTheme.headingMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppTheme.spacingM),
            Text(
              _isPublished
                  ? 'Your index is now live and discoverable by investors'
                  : 'Your index has been created successfully',
              style: AppTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
          ],
        ),
        actions: [
          CustomButton(
            text: 'View Dashboard',
            onPressed: () {
              Navigator.pop(context);
              context.go('/dashboard');
            },
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }
}
