import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../config/theme.dart';
import '../../models/index_model.dart';
import '../../models/token_model.dart';
import '../../widgets/common/custom_button.dart';
import '../../widgets/charts/performance_chart.dart';

class IndexDetailScreen extends StatefulWidget {
  final String indexId;

  const IndexDetailScreen({
    Key? key,
    required this.indexId,
  }) : super(key: key);

  @override
  State<IndexDetailScreen> createState() => _IndexDetailScreenState();
}

class _IndexDetailScreenState extends State<IndexDetailScreen> {
  bool _isLoading = true;
  IndexDetail? _indexDetail;
  String _selectedTimeframe = '1M';

  @override
  void initState() {
    super.initState();
    _loadIndexDetail();
  }

  Future<void> _loadIndexDetail() async {
    setState(() {
      _isLoading = true;
    });

    // TODO: Replace with actual API call
    await Future.delayed(const Duration(seconds: 1));

    setState(() {
      _indexDetail = _getMockIndexDetail();
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : CustomScrollView(
              slivers: [
                _buildAppBar(),
                SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildPerformanceSection(),
                      _buildStatsSection(),
                      _buildTokensSection(),
                      _buildAboutSection(),
                      const SizedBox(height: 100),
                    ],
                  ),
                ),
              ],
            ),
      bottomSheet: _buildInvestButton(),
    );
  }

  Widget _buildAppBar() {
    return SliverAppBar(
      expandedHeight: 120,
      pinned: true,
      backgroundColor: AppTheme.backgroundColor,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back),
        onPressed: () => Navigator.pop(context),
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.share_outlined),
          onPressed: () {
            // TODO: Implement share
          },
        ),
        IconButton(
          icon: const Icon(Icons.bookmark_outline),
          onPressed: () {
            // TODO: Implement bookmark
          },
        ),
      ],
      flexibleSpace: FlexibleSpaceBar(
        title: Text(
          _indexDetail?.name ?? '',
          style: AppTheme.headingMedium.copyWith(fontSize: 20),
        ),
        titlePadding: const EdgeInsets.only(left: 56, bottom: 16),
      ),
    );
  }

  Widget _buildPerformanceSection() {
    if (_indexDetail == null) return const SizedBox.shrink();

    return Container(
      margin: const EdgeInsets.all(AppTheme.spacingM),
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
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Performance',
                    style: AppTheme.bodyMedium,
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Text(
                        '${_indexDetail!.isPositiveROI ? '+' : ''}${_indexDetail!.roiPercentage.toStringAsFixed(2)}%',
                        style: AppTheme.headingLarge.copyWith(
                          color: _indexDetail!.isPositiveROI
                              ? AppTheme.successColor
                              : AppTheme.errorColor,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Icon(
                        _indexDetail!.isPositiveROI
                            ? Icons.trending_up
                            : Icons.trending_down,
                        color: _indexDetail!.isPositiveROI
                            ? AppTheme.successColor
                            : AppTheme.errorColor,
                      ),
                    ],
                  ),
                ],
              ),
              _buildTimeframeSelector(),
            ],
          ),
          const SizedBox(height: AppTheme.spacingL),
          PerformanceChart(
            data: _indexDetail!.performanceHistory,
            isPositive: _indexDetail!.isPositiveROI,
          ),
        ],
      ),
    );
  }

  Widget _buildTimeframeSelector() {
    final timeframes = ['1D', '1W', '1M', '3M', '1Y', 'ALL'];
    return Row(
      children: timeframes.map((tf) {
        final isSelected = tf == _selectedTimeframe;
        return GestureDetector(
          onTap: () {
            setState(() {
              _selectedTimeframe = tf;
            });
          },
          child: Container(
            margin: const EdgeInsets.only(left: 4),
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: isSelected
                  ? AppTheme.primaryColor
                  : AppTheme.backgroundColor,
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              tf,
              style: AppTheme.bodySmall.copyWith(
                color: isSelected ? Colors.white : AppTheme.textSecondary,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildStatsSection() {
    if (_indexDetail == null) return const SizedBox.shrink();

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: AppTheme.spacingM),
      padding: const EdgeInsets.all(AppTheme.spacingL),
      decoration: BoxDecoration(
        color: AppTheme.cardColor,
        borderRadius: BorderRadius.circular(AppTheme.radiusL),
        boxShadow: AppTheme.cardShadow,
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: _buildStatItem(
                  'Total Invested',
                  _formatCurrency(_indexDetail!.totalInvested),
                  Icons.account_balance_wallet_outlined,
                ),
              ),
              Container(
                width: 1,
                height: 48,
                color: AppTheme.dividerColor,
              ),
              Expanded(
                child: _buildStatItem(
                  'Investors',
                  _indexDetail!.investorCount.toString(),
                  Icons.people_outline,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppTheme.spacingM),
          const Divider(),
          const SizedBox(height: AppTheme.spacingM),
          _buildCreatorInfo(),
        ],
      ),
    );
  }

  Widget _buildStatItem(String label, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, color: AppTheme.primaryColor, size: 24),
        const SizedBox(height: 8),
        Text(
          label,
          style: AppTheme.bodySmall,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: AppTheme.headingSmall.copyWith(fontSize: 18),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildCreatorInfo() {
    return Row(
      children: [
        CircleAvatar(
          backgroundColor: AppTheme.primaryColor.withOpacity(0.2),
          child: Text(
            _indexDetail!.creatorName[0].toUpperCase(),
            style: AppTheme.bodyLarge.copyWith(
              color: AppTheme.primaryColor,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        const SizedBox(width: AppTheme.spacingM),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Created by',
                style: AppTheme.bodySmall,
              ),
              Text(
                _indexDetail!.creatorName,
                style: AppTheme.bodyLarge.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
        OutlinedButton(
          onPressed: () {
            // TODO: View creator profile
          },
          style: OutlinedButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          ),
          child: const Text('View Profile'),
        ),
      ],
    );
  }

  Widget _buildTokensSection() {
    if (_indexDetail == null) return const SizedBox.shrink();

    return Container(
      margin: const EdgeInsets.all(AppTheme.spacingM),
      padding: const EdgeInsets.all(AppTheme.spacingL),
      decoration: BoxDecoration(
        color: AppTheme.cardColor,
        borderRadius: BorderRadius.circular(AppTheme.radiusL),
        boxShadow: AppTheme.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Tokens Included',
            style: AppTheme.headingSmall,
          ),
          const SizedBox(height: AppTheme.spacingM),
          ...(_indexDetail!.tokens.map((token) => _buildTokenItem(token))),
        ],
      ),
    );
  }

  Widget _buildTokenItem(Token token) {
    final isPositive = token.priceChange24h >= 0;
    return Container(
      margin: const EdgeInsets.only(bottom: AppTheme.spacingM),
      padding: const EdgeInsets.all(AppTheme.spacingM),
      decoration: BoxDecoration(
        color: AppTheme.backgroundColor,
        borderRadius: BorderRadius.circular(AppTheme.radiusM),
      ),
      child: Row(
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
                token.symbol[0],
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
                _formatCurrency(token.currentPrice),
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
        ],
      ),
    );
  }

  Widget _buildAboutSection() {
    return Container(
      margin: const EdgeInsets.all(AppTheme.spacingM),
      padding: const EdgeInsets.all(AppTheme.spacingL),
      decoration: BoxDecoration(
        color: AppTheme.cardColor,
        borderRadius: BorderRadius.circular(AppTheme.radiusL),
        boxShadow: AppTheme.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'About This Index',
            style: AppTheme.headingSmall,
          ),
          const SizedBox(height: AppTheme.spacingM),
          Text(
            'This index provides diversified exposure to leading cryptocurrencies. The allocation is carefully balanced to optimize risk-adjusted returns.',
            style: AppTheme.bodyMedium,
          ),
          const SizedBox(height: AppTheme.spacingM),
          Container(
            padding: const EdgeInsets.all(AppTheme.spacingM),
            decoration: BoxDecoration(
              color: AppTheme.warningColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(AppTheme.radiusM),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.info_outline,
                  color: AppTheme.warningColor,
                  size: 20,
                ),
                const SizedBox(width: AppTheme.spacingM),
                Expanded(
                  child: Text(
                    'Allocation percentages are private to protect the creator\'s strategy',
                    style: AppTheme.bodySmall.copyWith(
                      color: AppTheme.warningColor,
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

  Widget _buildInvestButton() {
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
          text: 'Invest in This Index',
          onPressed: () {
            _showInvestBottomSheet();
          },
          icon: Icons.account_balance_wallet,
        ),
      ),
    );
  }

  void _showInvestBottomSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => InvestBottomSheet(
        indexDetail: _indexDetail!,
      ),
    );
  }

  String _formatCurrency(double amount) {
    final formatter = NumberFormat.currency(symbol: '\$', decimalDigits: 2);
    return formatter.format(amount);
  }

  IndexDetail _getMockIndexDetail() {
    return IndexDetail(
      id: widget.indexId,
      name: 'Blue Chip Crypto',
      creatorId: 'user1',
      creatorName: 'Sarah Chen',
      tokens: [
        Token(
          id: 'btc',
          symbol: 'BTC',
          name: 'Bitcoin',
          iconUrl: '',
          currentPrice: 45000,
          priceChange24h: 2.5,
        ),
        Token(
          id: 'eth',
          symbol: 'ETH',
          name: 'Ethereum',
          iconUrl: '',
          currentPrice: 3000,
          priceChange24h: 3.2,
        ),
      ],
      totalInvested: 1250000,
      roiPercentage: 24.5,
      isPublished: true,
      createdAt: DateTime.now().subtract(const Duration(days: 30)),
      investorCount: 142,
      performanceHistory: List.generate(30, (index) {
        return PerformanceDataPoint(
          date: DateTime.now().subtract(Duration(days: 29 - index)),
          value: 1000 + (index * 10) + (index % 3 * 20),
        );
      }),
    );
  }
}

class InvestBottomSheet extends StatefulWidget {
  final IndexDetail indexDetail;

  const InvestBottomSheet({
    Key? key,
    required this.indexDetail,
  }) : super(key: key);

  @override
  State<InvestBottomSheet> createState() => _InvestBottomSheetState();
}

class _InvestBottomSheetState extends State<InvestBottomSheet> {
  final _amountController = TextEditingController();
  bool _isLoading = false;
  double _investmentAmount = 0;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      decoration: const BoxDecoration(
        color: AppTheme.cardColor,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(AppTheme.radiusXL),
          topRight: Radius.circular(AppTheme.radiusXL),
        ),
      ),
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(AppTheme.spacingL),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppTheme.dividerColor,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: AppTheme.spacingL),
              Text(
                'Invest in ${widget.indexDetail.name}',
                style: AppTheme.headingMedium,
              ),
              const SizedBox(height: AppTheme.spacingM),
              TextField(
                controller: _amountController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Investment Amount',
                  prefixText: '\$ ',
                  hintText: '0.00',
                ),
                onChanged: (value) {
                  setState(() {
                    _investmentAmount = double.tryParse(value) ?? 0;
                  });
                },
              ),
              const SizedBox(height: AppTheme.spacingM),
              Wrap(
                spacing: 8,
                children: [100, 500, 1000, 5000].map((amount) {
                  return ActionChip(
                    label: Text('\$$amount'),
                    onPressed: () {
                      _amountController.text = amount.toString();
                      setState(() {
                        _investmentAmount = amount.toDouble();
                      });
                    },
                  );
                }).toList(),
              ),
              const SizedBox(height: AppTheme.spacingL),
              Container(
                padding: const EdgeInsets.all(AppTheme.spacingM),
                decoration: BoxDecoration(
                  color: AppTheme.backgroundColor,
                  borderRadius: BorderRadius.circular(AppTheme.radiusM),
                ),
                child: Column(
                  children: [
                    _buildSummaryRow('Investment Amount', '\$${_investmentAmount.toStringAsFixed(2)}'),
                    const SizedBox(height: 8),
                    _buildSummaryRow('Creator Commission (1%)', '\$${(_investmentAmount * 0.01).toStringAsFixed(2)}'),
                    const Divider(height: 16),
                    _buildSummaryRow(
                      'Total',
                      '\$${(_investmentAmount * 1.01).toStringAsFixed(2)}',
                      isTotal: true,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppTheme.spacingL),
              CustomButton(
                text: 'Confirm Investment',
                onPressed: _investmentAmount > 0 ? _handleInvest : () {},
                isLoading: _isLoading,
              ),
              const SizedBox(height: AppTheme.spacingM),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSummaryRow(String label, String value, {bool isTotal = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: isTotal
              ? AppTheme.bodyLarge.copyWith(fontWeight: FontWeight.w600)
              : AppTheme.bodyMedium,
        ),
        Text(
          value,
          style: isTotal
              ? AppTheme.bodyLarge.copyWith(fontWeight: FontWeight.w600)
              : AppTheme.bodyMedium,
        ),
      ],
    );
  }

  Future<void> _handleInvest() async {
    setState(() {
      _isLoading = true;
    });

    // TODO: Implement actual investment logic
    // 1. Call backend API with investment amount
    // 2. Backend fetches private allocations
    // 3. Execute proportional swaps via DFlow
    // 4. Record investment in DB
    // 5. Pay 1% commission to creator

    await Future.delayed(const Duration(seconds: 2));

    if (mounted) {
      setState(() {
        _isLoading = false;
      });
      Navigator.pop(context);
      _showSuccessDialog();
    }
  }

  void _showSuccessDialog() {
    showDialog(
      context: context,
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
              'Investment Successful!',
              style: AppTheme.headingMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppTheme.spacingM),
            Text(
              'Your investment of \$${_investmentAmount.toStringAsFixed(2)} has been processed.',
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
    _amountController.dispose();
    super.dispose();
  }
}
