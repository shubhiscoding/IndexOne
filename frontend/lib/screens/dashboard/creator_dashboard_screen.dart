import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../config/theme.dart';
import '../../models/index_model.dart';
import '../../models/token_model.dart';
import '../../models/user_model.dart';
import '../../widgets/common/custom_button.dart';

class CreatorDashboardScreen extends StatefulWidget {
  const CreatorDashboardScreen({Key? key}) : super(key: key);

  @override
  State<CreatorDashboardScreen> createState() => _CreatorDashboardScreenState();
}

class _CreatorDashboardScreenState extends State<CreatorDashboardScreen> {
  bool _isLoading = true;
  CreatorStats? _stats;
  List<CryptoIndex> _myIndexes = [];

  @override
  void initState() {
    super.initState();
    _loadDashboardData();
  }

  Future<void> _loadDashboardData() async {
    setState(() {
      _isLoading = true;
    });

    // TODO: Replace with actual API call
    await Future.delayed(const Duration(seconds: 1));

    setState(() {
      _stats = _getMockStats();
      _myIndexes = _getMockIndexes();
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadDashboardData,
              child: CustomScrollView(
                slivers: [
                  _buildAppBar(),
                  SliverToBoxAdapter(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildStatsSection(),
                        _buildMyIndexesSection(),
                        const SizedBox(height: 100),
                      ],
                    ),
                  ),
                ],
              ),
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          context.push('/create-index');
        },
        backgroundColor: AppTheme.primaryColor,
        icon: const Icon(Icons.add),
        label: const Text('Create Index'),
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
          'Creator Dashboard',
          style: AppTheme.headingMedium.copyWith(fontSize: 20),
        ),
        titlePadding: const EdgeInsets.only(left: 20, bottom: 16),
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.settings_outlined),
          onPressed: () {
            // TODO: Navigate to settings
          },
        ),
      ],
    );
  }

  Widget _buildStatsSection() {
    if (_stats == null) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.all(AppTheme.spacingM),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Overview',
            style: AppTheme.headingMedium,
          ),
          const SizedBox(height: AppTheme.spacingM),
          
          // Commission Card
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
                  children: [
                    const Icon(
                      Icons.account_balance_wallet,
                      color: Colors.white,
                      size: 24,
                    ),
                    const SizedBox(width: AppTheme.spacingS),
                    Text(
                      'Total Commissions Earned',
                      style: AppTheme.bodyMedium.copyWith(
                        color: Colors.white.withOpacity(0.9),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppTheme.spacingM),
                Text(
                  _formatCurrency(_stats!.totalCommissionsEarned),
                  style: AppTheme.headingLarge.copyWith(
                    color: Colors.white,
                    fontSize: 36,
                  ),
                ),
                const SizedBox(height: AppTheme.spacingS),
                Text(
                  '${_formatCurrency(_stats!.monthlyCommissions)} this month',
                  style: AppTheme.bodyMedium.copyWith(
                    color: Colors.white.withOpacity(0.9),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppTheme.spacingM),
          
          // Stats Grid
          Row(
            children: [
              Expanded(
                child: _buildStatCard(
                  'Total Indexes',
                  _stats!.totalIndexes.toString(),
                  Icons.dashboard_outlined,
                  AppTheme.primaryColor,
                ),
              ),
              const SizedBox(width: AppTheme.spacingM),
              Expanded(
                child: _buildStatCard(
                  'Published',
                  _stats!.publishedIndexes.toString(),
                  Icons.public,
                  AppTheme.successColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppTheme.spacingM),
          Row(
            children: [
              Expanded(
                child: _buildStatCard(
                  'Total Investors',
                  _stats!.totalInvestors.toString(),
                  Icons.people_outline,
                  AppTheme.secondaryColor,
                ),
              ),
              const SizedBox(width: AppTheme.spacingM),
              Expanded(
                child: _buildStatCard(
                  'Avg. per Index',
                  _stats!.publishedIndexes > 0
                      ? (_stats!.totalInvestors / _stats!.publishedIndexes).toStringAsFixed(1)
                      : '0',
                  Icons.trending_up,
                  AppTheme.accentColor,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(String label, String value, IconData icon, Color color) {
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
          Icon(icon, color: color, size: 24),
          const SizedBox(height: AppTheme.spacingS),
          Text(
            value,
            style: AppTheme.headingMedium,
          ),
          Text(
            label,
            style: AppTheme.bodySmall,
          ),
        ],
      ),
    );
  }

  Widget _buildMyIndexesSection() {
    return Padding(
      padding: const EdgeInsets.all(AppTheme.spacingM),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'My Indexes',
                style: AppTheme.headingMedium,
              ),
              TextButton(
                onPressed: () {
                  // TODO: Filter/sort indexes
                },
                child: const Text('View All'),
              ),
            ],
          ),
          const SizedBox(height: AppTheme.spacingM),
          if (_myIndexes.isEmpty)
            _buildEmptyState()
          else
            ..._myIndexes.map((index) => _buildMyIndexCard(index)).toList(),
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
            Icons.dashboard_outlined,
            size: 64,
            color: AppTheme.textTertiary,
          ),
          const SizedBox(height: AppTheme.spacingM),
          Text(
            'No Indexes Yet',
            style: AppTheme.headingSmall.copyWith(
              color: AppTheme.textSecondary,
            ),
          ),
          const SizedBox(height: AppTheme.spacingS),
          Text(
            'Create your first index to start earning commissions',
            style: AppTheme.bodyMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppTheme.spacingL),
          CustomButton(
            text: 'Create Index',
            onPressed: () {
              context.push('/create-index');
            },
            icon: Icons.add,
            isFullWidth: false,
          ),
        ],
      ),
    );
  }

  Widget _buildMyIndexCard(CryptoIndex index) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppTheme.spacingM),
      decoration: BoxDecoration(
        color: AppTheme.cardColor,
        borderRadius: BorderRadius.circular(AppTheme.radiusL),
        boxShadow: AppTheme.cardShadow,
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(AppTheme.spacingM),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        index.name,
                        style: AppTheme.headingSmall,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    _buildStatusBadge(index.isPublished),
                  ],
                ),
                const SizedBox(height: AppTheme.spacingM),
                
                // Stats Row
                Row(
                  children: [
                    Expanded(
                      child: _buildIndexStat(
                        'ROI',
                        '${index.isPositiveROI ? '+' : ''}${index.roiPercentage.toStringAsFixed(2)}%',
                        index.isPositiveROI ? AppTheme.successColor : AppTheme.errorColor,
                      ),
                    ),
                    Container(
                      width: 1,
                      height: 32,
                      color: AppTheme.dividerColor,
                    ),
                    Expanded(
                      child: _buildIndexStat(
                        'Invested',
                        _formatCurrency(index.totalInvested),
                        AppTheme.textPrimary,
                      ),
                    ),
                    Container(
                      width: 1,
                      height: 32,
                      color: AppTheme.dividerColor,
                    ),
                    Expanded(
                      child: _buildIndexStat(
                        'Investors',
                        index.investorCount.toString(),
                        AppTheme.textPrimary,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.all(AppTheme.spacingM),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () {
                      context.go('/index-detail/${index.id}');
                    },
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    child: const Text('View Details'),
                  ),
                ),
                const SizedBox(width: AppTheme.spacingM),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      _togglePublishStatus(index);
                    },
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      backgroundColor: index.isPublished
                          ? AppTheme.textSecondary
                          : AppTheme.primaryColor,
                    ),
                    child: Text(index.isPublished ? 'Unpublish' : 'Publish'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusBadge(bool isPublished) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: isPublished
            ? AppTheme.successColor.withOpacity(0.1)
            : AppTheme.textTertiary.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isPublished ? Icons.public : Icons.lock_outline,
            size: 14,
            color: isPublished ? AppTheme.successColor : AppTheme.textTertiary,
          ),
          const SizedBox(width: 4),
          Text(
            isPublished ? 'Published' : 'Private',
            style: AppTheme.bodySmall.copyWith(
              color: isPublished ? AppTheme.successColor : AppTheme.textTertiary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildIndexStat(String label, String value, Color valueColor) {
    return Column(
      children: [
        Text(
          label,
          style: AppTheme.bodySmall,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: AppTheme.bodyLarge.copyWith(
            fontWeight: FontWeight.w600,
            color: valueColor,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildBottomNav() {
    return BottomNavigationBar(
      currentIndex: 2,
      onTap: (index) {
        switch (index) {
          case 0:
            context.go('/home');
            break;
          case 1:
            context.go('/portfolio');
            break;
          case 2:
            // Already on dashboard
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

  void _togglePublishStatus(CryptoIndex index) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTheme.radiusL),
        ),
        title: Text(
          index.isPublished ? 'Unpublish Index?' : 'Publish Index?',
          style: AppTheme.headingMedium,
        ),
        content: Text(
          index.isPublished
              ? 'This index will no longer be discoverable by other users. Existing investors will not be affected.'
              : 'Your index will be discoverable by other users. You\'ll earn 1% commission on all investments.',
          style: AppTheme.bodyMedium,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              // TODO: Implement publish/unpublish API call
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    index.isPublished
                        ? 'Index unpublished successfully'
                        : 'Index published successfully',
                  ),
                ),
              );
              _loadDashboardData();
            },
            child: Text(index.isPublished ? 'Unpublish' : 'Publish'),
          ),
        ],
      ),
    );
  }

  String _formatCurrency(double amount) {
    final formatter = NumberFormat.currency(symbol: '\$', decimalDigits: 0);
    if (amount >= 1000000) {
      return '\$${(amount / 1000000).toStringAsFixed(1)}M';
    } else if (amount >= 1000) {
      return '\$${(amount / 1000).toStringAsFixed(1)}K';
    }
    return formatter.format(amount);
  }

  CreatorStats _getMockStats() {
    return CreatorStats(
      totalIndexes: 3,
      publishedIndexes: 2,
      totalCommissionsEarned: 12450.50,
      monthlyCommissions: 3250.75,
      totalInvestors: 287,
    );
  }

  List<CryptoIndex> _getMockIndexes() {
    return [
      CryptoIndex(
        id: '1',
        name: 'Blue Chip Crypto',
        creatorId: 'current_user',
        creatorName: 'You',
        tokens: [
          Token(id: 'btc', symbol: 'BTC', name: 'Bitcoin', iconUrl: '', currentPrice: 45000, priceChange24h: 2.5),
          Token(id: 'eth', symbol: 'ETH', name: 'Ethereum', iconUrl: '', currentPrice: 3000, priceChange24h: 3.2),
        ],
        totalInvested: 1250000,
        roiPercentage: 24.5,
        isPublished: true,
        createdAt: DateTime.now().subtract(const Duration(days: 30)),
        investorCount: 142,
      ),
      CryptoIndex(
        id: '2',
        name: 'DeFi Leaders',
        creatorId: 'current_user',
        creatorName: 'You',
        tokens: [
          Token(id: 'uni', symbol: 'UNI', name: 'Uniswap', iconUrl: '', currentPrice: 25, priceChange24h: 5.1),
          Token(id: 'aave', symbol: 'AAVE', name: 'Aave', iconUrl: '', currentPrice: 180, priceChange24h: 4.3),
        ],
        totalInvested: 850000,
        roiPercentage: 18.3,
        isPublished: true,
        createdAt: DateTime.now().subtract(const Duration(days: 15)),
        investorCount: 89,
      ),
      CryptoIndex(
        id: '3',
        name: 'Experimental Mix',
        creatorId: 'current_user',
        creatorName: 'You',
        tokens: [
          Token(id: 'sol', symbol: 'SOL', name: 'Solana', iconUrl: '', currentPrice: 100, priceChange24h: 5.1),
        ],
        totalInvested: 0,
        roiPercentage: 0,
        isPublished: false,
        createdAt: DateTime.now().subtract(const Duration(days: 2)),
        investorCount: 0,
      ),
    ];
  }
}
