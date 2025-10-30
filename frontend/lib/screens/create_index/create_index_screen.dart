import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../config/theme.dart';
import '../../config/app_config.dart';
import '../../models/jupiter_token_model.dart';
import '../../services/api_service.dart';
import '../../services/privy_service.dart';
import '../../widgets/common/custom_button.dart';
import 'dart:async';

class CreateIndexScreen extends StatefulWidget {
  const CreateIndexScreen({Key? key}) : super(key: key);

  @override
  State<CreateIndexScreen> createState() => _CreateIndexScreenState();
}

class _CreateIndexScreenState extends State<CreateIndexScreen> {
  int _currentStep = 0;
  final _nameController = TextEditingController();
  final _searchController = TextEditingController();
  final _investmentController = TextEditingController();
  final List<SelectedToken> _selectedTokens = [];
  List<JupiterToken> _searchResults = [];
  bool _isSearching = false;
  bool _isLoading = false;
  bool _isPublic = false;
  Timer? _debounce;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Create Index'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            if (_currentStep > 0) {
              setState(() {
                _currentStep--;
              });
            } else {
              context.go('/home');
            }
          },
        ),
      ),
      body: _buildStepContent(),
      bottomNavigationBar: _buildBottomBar(),
    );
  }

  Widget _buildBottomBar() {
    final canProceed = _canProceed();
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
          onPressed: canProceed ? () => _handleNext() : null,
          isLoading: _isLoading,
        ),
      ),
    );
  }

  Widget _buildStepContent() {
    switch (_currentStep) {
      case 0:
        return _buildNameStep();
      case 1:
        return _buildTokenSelectionStep();
      case 2:
        return _buildConfirmationStep();
      default:
        return const SizedBox.shrink();
    }
  }

  void _searchTokens(String query) {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    
    if (query.isEmpty) {
      setState(() {
        _searchResults = [];
        _isSearching = false;
      });
      return;
    }

    _debounce = Timer(const Duration(milliseconds: 500), () async {
      setState(() {
        _isSearching = true;
      });

      try {
        final results = await ApiService.searchJupiterTokens(query);
        setState(() {
          _searchResults = results.map((json) => JupiterToken.fromJson(json)).toList();
          _isSearching = false;
        });
      } catch (e) {
        setState(() {
          _searchResults = [];
          _isSearching = false;
        });
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error searching tokens: $e')),
          );
        }
      }
    });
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
            onChanged: (value) {
              setState(() {
                // This will trigger a rebuild with the latest input
                _nameController.text = value;
              });
            },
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
                'Search and select up to ${AppConfig.maxTokensPerIndex} tokens for your index',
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
                    '${_selectedTokens.length}/${AppConfig.maxTokensPerIndex} tokens selected',
                    style: AppTheme.bodyMedium.copyWith(
                      color: AppTheme.successColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              const SizedBox(height: AppTheme.spacingL),
              TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  labelText: 'Search tokens',
                  hintText: 'Enter token name, symbol, or mint address',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: _isSearching
                      ? const Padding(
                          padding: EdgeInsets.all(12),
                          child: SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                        )
                      : _searchController.text.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear),
                              onPressed: () {
                                _searchController.clear();
                                _searchTokens('');
                              },
                            )
                          : null,
                ),
                onChanged: _searchTokens,
              ),
            ],
          ),
        ),
        Expanded(
          child: Stack(
            children: [
              // Selected tokens (background layer)
              if (_searchResults.isEmpty && _selectedTokens.isNotEmpty)
                ListView(
                  padding: const EdgeInsets.symmetric(horizontal: AppTheme.spacingL),
                  children: [
                    Text(
                      'Selected Tokens',
                      style: AppTheme.bodyLarge.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: AppTheme.spacingM),
                    ..._selectedTokens.map((selected) => _buildSelectedTokenItem(selected)),
                  ],
                ),
              
              // Empty state
              if (_selectedTokens.isEmpty && _searchResults.isEmpty)
                Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.search,
                        size: 64,
                        color: AppTheme.textTertiary,
                      ),
                      const SizedBox(height: AppTheme.spacingM),
                      Text(
                        'Search for tokens to add to your index',
                        style: AppTheme.bodyMedium.copyWith(
                          color: AppTheme.textTertiary,
                        ),
                      ),
                    ],
                  ),
                ),
              
              // Search results (foreground layer - covers selected tokens)
              if (_searchResults.isNotEmpty)
                Container(
                  color: AppTheme.backgroundColor,
                  child: ListView(
                    padding: const EdgeInsets.symmetric(horizontal: AppTheme.spacingL),
                    children: [
                      ..._searchResults.map((token) {
                        final isSelected = _selectedTokens.any((t) => t.token.id == token.id);
                        return _buildSearchResultItem(token, isSelected);
                      }),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSearchResultItem(JupiterToken token, bool isSelected) {
    return GestureDetector(
      onTap: () {
        if (isSelected) {
          setState(() {
            _selectedTokens.removeWhere((t) => t.token.id == token.id);
          });
        } else {
          if (_selectedTokens.length >= AppConfig.maxTokensPerIndex) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Maximum ${AppConfig.maxTokensPerIndex} tokens allowed')),
            );
            return;
          }
          setState(() {
            _selectedTokens.add(SelectedToken(token: token));
          });
        }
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
            if (token.icon != null)
              ClipRRect(
                borderRadius: BorderRadius.circular(24),
                child: Image.network(
                  token.icon!,
                  width: 48,
                  height: 48,
                  errorBuilder: (context, error, stackTrace) => Container(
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
                ),
              )
            else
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
                  Row(
                    children: [
                      Text(
                        token.symbol.toUpperCase(),
                        style: AppTheme.bodyLarge.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      if (token.isVerified) ...[
                        const SizedBox(width: 4),
                        const Icon(
                          Icons.verified,
                          size: 16,
                          color: AppTheme.successColor,
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    token.id,
                    style: AppTheme.bodySmall.copyWith(
                      color: AppTheme.textTertiary,
                      fontSize: 10,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            if (token.usdPrice != null)
              Text(
                '\$${token.usdPrice!.toStringAsFixed(4)}',
                style: AppTheme.bodyMedium.copyWith(
                  fontWeight: FontWeight.w600,
                ),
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

  Widget _buildSelectedTokenItem(SelectedToken selected) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppTheme.spacingM),
      padding: const EdgeInsets.all(AppTheme.spacingM),
      decoration: BoxDecoration(
        color: AppTheme.cardColor,
        borderRadius: BorderRadius.circular(AppTheme.radiusM),
        boxShadow: AppTheme.cardShadow,
      ),
      child: Row(
        children: [
          if (selected.token.icon != null)
            ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: Image.network(
                selected.token.icon!,
                width: 40,
                height: 40,
                errorBuilder: (context, error, stackTrace) => Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: AppTheme.primaryColor.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Center(
                    child: Text(
                      selected.token.symbol[0],
                      style: AppTheme.bodyLarge.copyWith(
                        color: AppTheme.primaryColor,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
            )
          else
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: AppTheme.primaryColor.withOpacity(0.2),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Center(
                child: Text(
                  selected.token.symbol[0],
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
                  selected.token.symbol.toUpperCase(),
                  style: AppTheme.bodyLarge.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  selected.token.name,
                  style: AppTheme.bodySmall,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          SizedBox(
            width: 80,
            child: TextFormField(
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                hintText: '0',
                suffixText: '%',
                isDense: true,
                contentPadding: EdgeInsets.symmetric(horizontal: 8, vertical: 8),
              ),
              initialValue: selected.allocation > 0
                  ? selected.allocation.toStringAsFixed(0)
                  : '',
              onChanged: (value) {
                final allocation = double.tryParse(value) ?? 0;
                selected.allocation = allocation.clamp(0, 100);
              },
            ),
          ),
          const SizedBox(width: AppTheme.spacingS),
          IconButton(
            icon: const Icon(Icons.close, size: 20),
            onPressed: () {
              setState(() {
                _selectedTokens.remove(selected);
              });
            },
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
          ),
        ],
      ),
    );
  }

  Widget _buildConfirmationStep() {
    final totalAllocation = _selectedTokens.fold<double>(
      0,
      (sum, item) => sum + item.allocation,
    );
    final isAllocationValid = (totalAllocation - 100).abs() < 0.01;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppTheme.spacingL),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Confirm & Invest',
            style: AppTheme.headingLarge,
          ),
          const SizedBox(height: AppTheme.spacingM),
          Text(
            'Review your index and enter investment amount',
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
                  style: AppTheme.bodySmall.copyWith(
                    color: AppTheme.textTertiary,
                  ),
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
          
          // Allocation Status
          Container(
            padding: const EdgeInsets.all(AppTheme.spacingM),
            decoration: BoxDecoration(
              color: isAllocationValid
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
                    color: isAllocationValid ? AppTheme.successColor : AppTheme.warningColor,
                  ),
                ),
                Text(
                  '${totalAllocation.toStringAsFixed(1)}%',
                  style: AppTheme.headingMedium.copyWith(
                    color: isAllocationValid ? AppTheme.successColor : AppTheme.warningColor,
                  ),
                ),
              ],
            ),
          ),
          if (!isAllocationValid)
            Padding(
              padding: const EdgeInsets.only(top: AppTheme.spacingS),
              child: Text(
                'Allocations must total 100%',
                style: AppTheme.bodySmall.copyWith(
                  color: AppTheme.errorColor,
                ),
              ),
            ),
          const SizedBox(height: AppTheme.spacingM),
          
          // Token Allocations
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
                  style: AppTheme.bodySmall.copyWith(
                    color: AppTheme.textTertiary,
                  ),
                ),
                const SizedBox(height: AppTheme.spacingM),
                ..._selectedTokens.map((selected) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            selected.token.symbol.toUpperCase(),
                            style: AppTheme.bodyLarge,
                          ),
                        ),
                        Text(
                          '${selected.allocation.toStringAsFixed(1)}%',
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
          
          // Investment Amount
          TextField(
            controller: _investmentController,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'Investment Amount (USD)',
              hintText: 'Enter amount to invest',
              prefixIcon: Icon(Icons.attach_money),
            ),
            onChanged: (value) {
              setState(() {
                // This will trigger a rebuild with the latest input
                _investmentController.text = value;
              });
            },
          ),
          const SizedBox(height: AppTheme.spacingL),
          
          // Make Index Public Toggle
          Container(
            padding: const EdgeInsets.all(AppTheme.spacingM),
            decoration: BoxDecoration(
              color: AppTheme.cardColor,
              borderRadius: BorderRadius.circular(AppTheme.radiusM),
              boxShadow: AppTheme.cardShadow,
            ),
            child: Row(
              children: [
                Expanded(
                  child: Row(
                    children: [
                      Text(
                        'Make Index Public',
                        style: AppTheme.bodyLarge.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(width: 8),
                      GestureDetector(
                        onTap: _showPublicIndexInfo,
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: AppTheme.primaryColor.withOpacity(0.1),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.help_outline,
                            size: 18,
                            color: AppTheme.primaryColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Switch(
                  value: _isPublic,
                  onChanged: (value) {
                    setState(() {
                      _isPublic = value;
                    });
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: AppTheme.spacingM),
          Container(
            padding: const EdgeInsets.all(AppTheme.spacingM),
            decoration: BoxDecoration(
              color: AppTheme.primaryColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(AppTheme.radiusM),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.info_outline,
                  color: AppTheme.primaryColor,
                  size: 20,
                ),
                const SizedBox(width: AppTheme.spacingM),
                Expanded(
                  child: Text(
                    'Your tokens will be purchased according to the allocations above',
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

  void _showPublicIndexInfo() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTheme.radiusL),
        ),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppTheme.primaryColor.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.public,
                color: AppTheme.primaryColor,
                size: 24,
              ),
            ),
            const SizedBox(width: 12),
            const Text('Public Index'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'If you make your index public, others will be able to invest in your strategy.',
              style: AppTheme.bodyMedium,
            ),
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
                    Icons.monetization_on,
                    color: AppTheme.successColor,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Earn 1% commission on each investment made in your index',
                      style: AppTheme.bodyMedium.copyWith(
                        color: AppTheme.successColor,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Got it'),
          ),
        ],
      ),
    );
  }

  String _getButtonText() {
    switch (_currentStep) {
      case 0:
        return 'Continue';
      case 1:
        return 'Confirm & Invest';
      case 2:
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
        // Just check that tokens are selected, validation happens on next click
        return _selectedTokens.isNotEmpty;
      case 2:
        final totalAllocation = _selectedTokens.fold<double>(
          0,
          (sum, item) => sum + item.allocation,
        );
        final isAllocationValid = (totalAllocation - 100).abs() < 0.01;
        final hasInvestmentAmount = _investmentController.text.trim().isNotEmpty &&
            (double.tryParse(_investmentController.text) ?? 0) > 0;
        return isAllocationValid && hasInvestmentAmount;
      default:
        return false;
    }
  }

  String? _validateAllocations() {
    if (_selectedTokens.isEmpty) {
      setState(() {
        _isSearching = false;
        _searchResults = [];
        _searchController.text = '';
      });
      return 'Please select at least one token';
    }

    // Check for zero allocations
    final hasZeroAllocation = _selectedTokens.any((token) => token.allocation <= 0);
    if (hasZeroAllocation) {
      setState(() {
        _isSearching = false;
        _searchResults = [];
        _searchController.text = '';
      });
      return 'All tokens must have an allocation greater than 0%';
    }

    // Check total allocation
    final totalAllocation = _selectedTokens.fold<double>(
      0,
      (sum, item) => sum + item.allocation,
    );

    if (totalAllocation < 100) {
      setState(() {
        _isSearching = false;
        _searchResults = [];
        _searchController.text = '';
      });
      return 'Total allocation is ${totalAllocation.toStringAsFixed(1)}%. Must equal 100%';
    } else if (totalAllocation > 100) {
      setState(() {
        _isSearching = false;
        _searchResults = [];
        _searchController.text = '';
      });
      return 'Total allocation is ${totalAllocation.toStringAsFixed(1)}%. Must equal 100%';
    }

    return null; // Valid
  }

  Future<void> _handleNext() async {
    if (_currentStep < 2) {
      // Validate allocations when moving from step 1 to step 2
      if (_currentStep == 1) {
        final error = _validateAllocations();
        if (error != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(error),
              backgroundColor: AppTheme.errorColor,
              behavior: SnackBarBehavior.floating,
            ),
          );
          return;
        }
      }
      
      setState(() {
        _currentStep++;
      });
    } else {
      // Create index and invest
      setState(() {
        _isLoading = true;
      });

      try {
        // Prepare tokens data
        final tokens = _selectedTokens.map((selected) => {
          'mintAddress': selected.token.id,
          'symbol': selected.token.symbol,
          'name': selected.token.name,
          'allocation': selected.allocation,
        }).toList();

        // Parse investment amount
        final investmentAmount = double.parse(_investmentController.text);

        // Call Privy service to create index with client-side signing
        await PrivyService.createIndexWithSigning(
          indexName: _nameController.text.trim(),
          tokens: tokens,
          investmentAmount: investmentAmount,
          isPublic: _isPublic,
        );

        if (mounted) {
          setState(() {
            _isLoading = false;
          });
          
          _showSuccessDialog();
        }
      } catch (e) {
        if (mounted) {
          setState(() {
            _isLoading = false;
          });
          
          // Show error message
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Index not created: ${e.toString().replaceAll('Exception: ', '')}'),
              backgroundColor: AppTheme.errorColor,
              behavior: SnackBarBehavior.floating,
              duration: const Duration(seconds: 5),
            ),
          );
        }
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
              'Your index has been created and investment executed successfully',
              style: AppTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
          ],
        ),
        actions: [
          CustomButton(
            text: 'View Portfolio',
            onPressed: () {
              Navigator.pop(context);
              context.go('/portfolio');
            },
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _searchController.dispose();
    _investmentController.dispose();
    _debounce?.cancel();
    super.dispose();
  }
}
