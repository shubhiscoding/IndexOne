import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../config/theme.dart';
import '../../models/index_model.dart';
import '../../models/user_model.dart';
import '../../services/api_service.dart';
import '../../services/privy_service.dart';

class PortfolioScreen extends StatefulWidget {
  const PortfolioScreen({Key? key}) : super(key: key);

  @override
  State<PortfolioScreen> createState() => _PortfolioScreenState();
}

class _PortfolioScreenState extends State<PortfolioScreen> {
  bool _isLoading = true;
  bool _isRefreshing = false;
  User? _user;
  List<Investment> _investments = [];
  double _totalPortfolioValue = 0.0;

  @override
  void initState() {
    super.initState();
    _loadPortfolio();
  }

  Future<void> _loadPortfolio() async {
    setState(() {
      _isLoading = true;
    });

    try {
      // Get user data from stored session (from backend)
      final userData = await PrivyService.getUserData();
      
      // Get portfolio data from backend
      final portfolioData = await ApiService.getPortfolio();
      
      setState(() {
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
          // Fallback to default user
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
        
        _investments = _getMockInvestments(); // Keep mock investments for now
        _isLoading = false;
      });
    } catch (e) {
      print('Error loading portfolio: $e');
      setState(() {
        _user = _getMockUser();
        _investments = _getMockInvestments();
        _isLoading = false;
      });
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to load portfolio: ${e.toString()}'),
            backgroundColor: AppTheme.errorColor,
          ),
        );
      }
    }
  }

  Future<void> _refreshPortfolio() async {
    setState(() {
      _isRefreshing = true;
    });

    try {
      final portfolioData = await ApiService.getPortfolio();
      
      setState(() {
        _totalPortfolioValue = portfolioData['totalValue']?.toDouble() ?? 0.0;
        _isRefreshing = false;
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Portfolio updated!'),
            backgroundColor: AppTheme.successColor,
            duration: Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      print('Error refreshing portfolio: $e');
      setState(() {
        _isRefreshing = false;
      });
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to refresh: ${e.toString()}'),
            backgroundColor: AppTheme.errorColor,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadPortfolio,
              child: CustomScrollView(
                slivers: [
                  _buildAppBar(),
                  SliverToBoxAdapter(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildPortfolioSummary(),
                        _buildInvestmentsList(),
                        const SizedBox(height: 100),
                      ],
                    ),
                  ),
                ],
              ),
            ),
      bottomNavigationBar: _buildBottomNav(),
    );
  }

  Widget _buildAppBar() {
    return SliverAppBar(
      expandedHeight: 120,
      pinned: true,
      backgroundColor: AppTheme.backgroundColor,
      automaticallyImplyLeading: false,
      flexibleSpace: FlexibleSpaceBar(
        title: Text(
          'My Portfolio',
          style: AppTheme.headingMedium.copyWith(fontSize: 20),
        ),
        titlePadding: const EdgeInsets.only(left: 20, bottom: 16),
      ),
      actions: [
        IconButton(
          icon: _isRefreshing
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.refresh),
          onPressed: _isRefreshing ? null : _refreshPortfolio,
          tooltip: 'Refresh portfolio value',
        ),
        IconButton(
          icon: const Icon(Icons.history),
          onPressed: () {
            // TODO: View transaction history
          },
        ),
      ],
    );
  }

  Widget _buildPortfolioSummary() {
    if (_user == null) return const SizedBox.shrink();

    // Use actual portfolio value from API, fallback to mock data
    final portfolioValue = _totalPortfolioValue > 0 ? _totalPortfolioValue : _user!.portfolioValue;
    final totalInvested = _user!.totalInvested;
    final roi = totalInvested > 0 ? ((portfolioValue - totalInvested) / totalInvested) * 100 : 0.0;
    final isPositive = roi >= 0;

    return Padding(
      padding: const EdgeInsets.all(AppTheme.spacingM),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Total Value Card
          Container(
            padding: const EdgeInsets.all(AppTheme.spacingL),
            decoration: BoxDecoration(
              gradient: AppTheme.primaryGradient,
              borderRadius: BorderRadius.circular(AppTheme.radiusL),
              boxShadow: AppTheme.buttonShadow,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Total Portfolio Value',
                      style: AppTheme.bodyMedium.copyWith(
                        color: Colors.white.withOpacity(0.9),
                      ),
                    ),
                    IconButton(
                      icon: _isRefreshing
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Icon(
                              Icons.refresh,
                              color: Colors.white,
                              size: 20,
                            ),
                      onPressed: _isRefreshing ? null : _refreshPortfolio,
                      tooltip: 'Refresh portfolio value',
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                    ),
                  ],
                ),
                // const SizedBox(height: AppTheme.spacingXS),
                Text(
                  _formatCurrency(portfolioValue),
                  style: AppTheme.headingLarge.copyWith(
                    color: Colors.white,
                    fontSize: 36,
                  ),
                ),
                const SizedBox(height: AppTheme.spacingS),
                Row(
                  children: [
                    Icon(
                      isPositive ? Icons.trending_up : Icons.trending_down,
                      color: Colors.white,
                      size: 20,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '${isPositive ? '+' : ''}${roi.toStringAsFixed(2)}% (${_formatCurrency(portfolioValue - totalInvested)})',
                      style: AppTheme.bodyLarge.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: AppTheme.spacingM),

          // Stats Row
          Row(
            children: [
              Expanded(
                child: _buildStatCard(
                  'Total Invested',
                  _formatCurrency(_user!.totalInvested),
                  Icons.account_balance_wallet_outlined,
                ),
              ),
              const SizedBox(width: AppTheme.spacingM),
              Expanded(
                child: _buildStatCard(
                  'Investments',
                  _investments.length.toString(),
                  Icons.pie_chart_outline,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(String label, String value, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(AppTheme.spacingM),
      decoration: BoxDecoration(
        color: AppTheme.cardColor,
        borderRadius: BorderRadius.circular(AppTheme.radiusM),
        boxShadow: AppTheme.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: AppTheme.primaryColor, size: 24),
          const SizedBox(height: AppTheme.spacingS),
          Text(
            value,
            style: AppTheme.headingSmall,
          ),
          Text(
            label,
            style: AppTheme.bodySmall,
          ),
        ],
      ),
    );
  }

  Widget _buildInvestmentsList() {
    return Padding(
      padding: const EdgeInsets.all(AppTheme.spacingM),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'My Investments',
            style: AppTheme.headingMedium,
          ),
          const SizedBox(height: AppTheme.spacingM),
          if (_investments.isEmpty)
            _buildEmptyState()
          else
            ..._investments.map((investment) => _buildInvestmentCard(investment)).toList(),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Container(
      padding: const EdgeInsets.all(AppTheme.spacingXL),
      decoration: BoxDecoration(
        color: AppTheme.cardColor,
        borderRadius: BorderRadius.circular(AppTheme.radiusL),
        boxShadow: AppTheme.cardShadow,
      ),
      child: Column(
        children: [
          Icon(
            Icons.pie_chart_outline,
            size: 64,
            color: AppTheme.textTertiary,
          ),
          const SizedBox(height: AppTheme.spacingM),
          Text(
            'No Investments Yet',
            style: AppTheme.headingSmall.copyWith(
              color: AppTheme.textSecondary,
            ),
          ),
          const SizedBox(height: AppTheme.spacingS),
          Text(
            'Start investing in indexes to build your portfolio',
            style: AppTheme.bodyMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppTheme.spacingL),
          ElevatedButton(
            onPressed: () {
              context.go('/home');
            },
            child: const Text('Explore Indexes'),
          ),
        ],
      ),
    );
  }

  Widget _buildInvestmentCard(Investment investment) {
    final isPositive = investment.roiPercentage >= 0;

    return GestureDetector(
      onTap: () {
        context.go('/index-detail/${investment.indexId}');
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: AppTheme.spacingM),
        padding: const EdgeInsets.all(AppTheme.spacingM),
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
                Expanded(
                  child: Text(
                    investment.indexName,
                    style: AppTheme.headingSmall,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: isPositive
                        ? AppTheme.successColor.withOpacity(0.1)
                        : AppTheme.errorColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        isPositive ? Icons.trending_up : Icons.trending_down,
                        size: 14,
                        color: isPositive ? AppTheme.successColor : AppTheme.errorColor,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '${isPositive ? '+' : ''}${investment.roiPercentage.toStringAsFixed(2)}%',
                        style: AppTheme.bodySmall.copyWith(
                          color: isPositive ? AppTheme.successColor : AppTheme.errorColor,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppTheme.spacingM),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Invested',
                        style: AppTheme.bodySmall,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _formatCurrency(investment.amount),
                        style: AppTheme.bodyLarge.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Current Value',
                        style: AppTheme.bodySmall,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _formatCurrency(investment.currentValue),
                        style: AppTheme.bodyLarge.copyWith(
                          fontWeight: FontWeight.w600,
                          color: isPositive ? AppTheme.successColor : AppTheme.errorColor,
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        'P&L',
                        style: AppTheme.bodySmall,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${isPositive ? '+' : ''}${_formatCurrency(investment.currentValue - investment.amount)}',
                        style: AppTheme.bodyLarge.copyWith(
                          fontWeight: FontWeight.w600,
                          color: isPositive ? AppTheme.successColor : AppTheme.errorColor,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppTheme.spacingS),
            Text(
              'Invested ${_formatDate(investment.investedAt)}',
              style: AppTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomNav() {
    return BottomNavigationBar(
      currentIndex: 1,
      onTap: (index) {
        switch (index) {
          case 0:
            context.go('/home');
            break;
          case 1:
            // Already on portfolio
            break;
          case 2:
            context.go('/dashboard');
            break;
        }
      },
      selectedItemColor: AppTheme.primaryColor,
      unselectedItemColor: AppTheme.textTertiary,
      items: const [
        BottomNavigationBarItem(
          icon: Icon(Icons.explore_outlined),
          activeIcon: Icon(Icons.explore),
          label: 'Explore',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.pie_chart_outline),
          activeIcon: Icon(Icons.pie_chart),
          label: 'Portfolio',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.dashboard_outlined),
          activeIcon: Icon(Icons.dashboard),
          label: 'Dashboard',
        ),
      ],
    );
  }

  String _formatCurrency(double amount) {
    final formatter = NumberFormat.currency(symbol: '\$', decimalDigits: 2);
    return formatter.format(amount);
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inDays == 0) {
      return 'today';
    } else if (difference.inDays == 1) {
      return 'yesterday';
    } else if (difference.inDays < 7) {
      return '${difference.inDays} days ago';
    } else if (difference.inDays < 30) {
      return '${(difference.inDays / 7).floor()} weeks ago';
    } else {
      return DateFormat('MMM d, yyyy').format(date);
    }
  }

  User _getMockUser() {
    return User(
      id: 'user1',
      email: 'user@example.com',
      name: 'John Doe',
      walletAddress: '0x1234...5678',
      createdAt: DateTime.now().subtract(const Duration(days: 60)),
      totalInvested: 15000,
      portfolioValue: 18750,
      totalCommissionsEarned: 0,
    );
  }

  List<Investment> _getMockInvestments() {
    return [
      Investment(
        id: '1',
        indexId: '1',
        indexName: 'Blue Chip Crypto',
        amount: 5000,
        currentValue: 6225,
        roiPercentage: 24.5,
        investedAt: DateTime.now().subtract(const Duration(days: 30)),
      ),
      Investment(
        id: '2',
        indexId: '2',
        indexName: 'DeFi Leaders',
        amount: 10000,
        currentValue: 11830,
        roiPercentage: 18.3,
        investedAt: DateTime.now().subtract(const Duration(days: 15)),
      ),
    ];
  }
}
