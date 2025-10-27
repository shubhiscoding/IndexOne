import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../config/theme.dart';
import '../../models/index_model.dart';

class InvestmentsScreen extends StatefulWidget {
  const InvestmentsScreen({Key? key}) : super(key: key);

  @override
  State<InvestmentsScreen> createState() => _InvestmentsScreenState();
}

class _InvestmentsScreenState extends State<InvestmentsScreen> {
  bool _isLoading = true;
  List<Investment> _investments = [];
  double _totalInvested = 0.0;
  double _totalCurrentValue = 0.0;

  @override
  void initState() {
    super.initState();
    _loadInvestments();
  }

  Future<void> _loadInvestments() async {
    setState(() {
      _isLoading = true;
    });

    try {
      // TODO: Replace with actual API call when backend endpoint is ready
      // final data = await ApiService.getUserInvestments();
      
      // Mock data for now
      await Future.delayed(const Duration(seconds: 1));
      
      setState(() {
        _investments = _getMockInvestments();
        _totalInvested = _investments.fold(0.0, (sum, inv) => sum + inv.amount);
        _totalCurrentValue = _investments.fold(0.0, (sum, inv) => sum + inv.currentValue);
        _isLoading = false;
      });
    } catch (e) {
      print('Error loading investments: $e');
      setState(() {
        _isLoading = false;
      });
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to load investments: ${e.toString()}'),
            backgroundColor: AppTheme.errorColor,
          ),
        );
      }
    }
  }

  List<Investment> _getMockInvestments() {
    return [
      Investment(
        id: '1',
        indexId: 'idx1',
        indexName: 'DeFi Leaders',
        amount: 500.0,
        currentValue: 575.0,
        roiPercentage: 15.0,
        investedAt: DateTime.now().subtract(const Duration(days: 30)),
      ),
      Investment(
        id: '2',
        indexId: 'idx2',
        indexName: 'Solana Ecosystem',
        amount: 300.0,
        currentValue: 285.0,
        roiPercentage: -5.0,
        investedAt: DateTime.now().subtract(const Duration(days: 15)),
      ),
      Investment(
        id: '3',
        indexId: 'idx3',
        indexName: 'Gaming Tokens',
        amount: 200.0,
        currentValue: 240.0,
        roiPercentage: 20.0,
        investedAt: DateTime.now().subtract(const Duration(days: 7)),
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Investments'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadInvestments,
              child: _investments.isEmpty
                  ? _buildEmptyState()
                  : SingleChildScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.all(AppTheme.spacingL),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildSummaryCard(),
                          const SizedBox(height: AppTheme.spacingL),
                          Text(
                            'All Investments',
                            style: AppTheme.headingMedium,
                          ),
                          const SizedBox(height: AppTheme.spacingM),
                          ..._investments.map((investment) => Padding(
                                padding: const EdgeInsets.only(bottom: AppTheme.spacingM),
                                child: _buildInvestmentCard(investment),
                              )),
                          const SizedBox(height: 100),
                        ],
                      ),
                    ),
            ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.account_balance_wallet_outlined,
            size: 80,
            color: AppTheme.textSecondary.withOpacity(0.5),
          ),
          const SizedBox(height: AppTheme.spacingL),
          Text(
            'No Investments Yet',
            style: AppTheme.headingMedium.copyWith(
              color: AppTheme.textSecondary,
            ),
          ),
          const SizedBox(height: AppTheme.spacingS),
          Text(
            'Start investing in indexes to see them here',
            style: AppTheme.bodyMedium.copyWith(
              color: AppTheme.textSecondary,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppTheme.spacingL),
          ElevatedButton(
            onPressed: () => context.go('/home'),
            child: const Text('Explore Indexes'),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryCard() {
    final totalProfit = _totalCurrentValue - _totalInvested;
    final totalROI = _totalInvested > 0 ? (totalProfit / _totalInvested) * 100 : 0.0;

    return Container(
      padding: const EdgeInsets.all(AppTheme.spacingL),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppTheme.primaryColor,
            AppTheme.primaryColor.withOpacity(0.8),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(AppTheme.radiusL),
        boxShadow: AppTheme.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Total Portfolio Value',
            style: AppTheme.bodyMedium.copyWith(
              color: Colors.white.withOpacity(0.9),
            ),
          ),
          const SizedBox(height: AppTheme.spacingS),
          Text(
            '\$${_totalCurrentValue.toStringAsFixed(2)}',
            style: AppTheme.headingLarge.copyWith(
              color: Colors.white,
              fontSize: 32,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: AppTheme.spacingM),
          Row(
            children: [
              Expanded(
                child: _buildSummaryItem(
                  'Invested',
                  '\$${_totalInvested.toStringAsFixed(2)}',
                ),
              ),
              Expanded(
                child: _buildSummaryItem(
                  'Profit/Loss',
                  '${totalProfit >= 0 ? '+' : ''}\$${totalProfit.toStringAsFixed(2)}',
                ),
              ),
              Expanded(
                child: _buildSummaryItem(
                  'ROI',
                  '${totalROI >= 0 ? '+' : ''}${totalROI.toStringAsFixed(2)}%',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryItem(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTheme.bodySmall.copyWith(
            color: Colors.white.withOpacity(0.8),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: AppTheme.bodyLarge.copyWith(
            color: Colors.white,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _buildInvestmentCard(Investment investment) {
    final profit = investment.currentValue - investment.amount;
    final isPositive = investment.roiPercentage >= 0;

    return InkWell(
      onTap: () => context.push('/index-detail/${investment.indexId}'),
      child: Container(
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
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: isPositive
                        ? AppTheme.successColor.withOpacity(0.1)
                        : AppTheme.errorColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(AppTheme.radiusS),
                  ),
                  child: Text(
                    '${isPositive ? '+' : ''}${investment.roiPercentage.toStringAsFixed(2)}%',
                    style: AppTheme.bodySmall.copyWith(
                      color: isPositive ? AppTheme.successColor : AppTheme.errorColor,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppTheme.spacingM),
            Row(
              children: [
                Expanded(
                  child: _buildInvestmentDetail(
                    'Invested',
                    '\$${investment.amount.toStringAsFixed(2)}',
                  ),
                ),
                Expanded(
                  child: _buildInvestmentDetail(
                    'Current Value',
                    '\$${investment.currentValue.toStringAsFixed(2)}',
                  ),
                ),
                Expanded(
                  child: _buildInvestmentDetail(
                    'Profit/Loss',
                    '${profit >= 0 ? '+' : ''}\$${profit.toStringAsFixed(2)}',
                    color: profit >= 0 ? AppTheme.successColor : AppTheme.errorColor,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppTheme.spacingM),
            Row(
              children: [
                Icon(
                  Icons.calendar_today,
                  size: 14,
                  color: AppTheme.textSecondary,
                ),
                const SizedBox(width: 4),
                Text(
                  'Invested ${_formatDate(investment.investedAt)}',
                  style: AppTheme.bodySmall.copyWith(
                    color: AppTheme.textSecondary,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInvestmentDetail(String label, String value, {Color? color}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTheme.bodySmall.copyWith(
            color: AppTheme.textSecondary,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: AppTheme.bodyMedium.copyWith(
            fontWeight: FontWeight.w600,
            color: color,
          ),
        ),
      ],
    );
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
      final weeks = (difference.inDays / 7).floor();
      return '$weeks ${weeks == 1 ? 'week' : 'weeks'} ago';
    } else if (difference.inDays < 365) {
      final months = (difference.inDays / 30).floor();
      return '$months ${months == 1 ? 'month' : 'months'} ago';
    } else {
      return DateFormat('MMM d, yyyy').format(date);
    }
  }
}
