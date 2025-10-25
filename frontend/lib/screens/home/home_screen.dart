import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../config/theme.dart';
import '../../models/index_model.dart';
import '../../models/token_model.dart';
import '../../widgets/common/index_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedTab = 0;
  bool _isLoading = false;
  List<CryptoIndex> _indexes = [];
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _loadIndexes();
  }

  Future<void> _loadIndexes() async {
    setState(() {
      _isLoading = true;
    });

    // TODO: Replace with actual API call
    await Future.delayed(const Duration(seconds: 1));
    
    // Mock data
    setState(() {
      _indexes = _getMockIndexes();
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            _buildSearchBar(),
            _buildTabBar(),
            Expanded(
              child: _buildContent(),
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

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.all(AppTheme.spacingL),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Explore Indexes',
                style: AppTheme.headingLarge,
              ),
              const SizedBox(height: 4),
              Text(
                'Discover and invest in curated portfolios',
                style: AppTheme.bodyMedium,
              ),
            ],
          ),
          IconButton(
            icon: const Icon(Icons.notifications_outlined),
            onPressed: () {
              // TODO: Navigate to notifications
            },
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppTheme.spacingL),
      child: TextField(
        decoration: InputDecoration(
          hintText: 'Search indexes...',
          prefixIcon: const Icon(Icons.search),
          suffixIcon: _searchQuery.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () {
                    setState(() {
                      _searchQuery = '';
                    });
                  },
                )
              : null,
        ),
        onChanged: (value) {
          setState(() {
            _searchQuery = value;
          });
        },
      ),
    );
  }

  Widget _buildTabBar() {
    return Padding(
      padding: const EdgeInsets.all(AppTheme.spacingL),
      child: Row(
        children: [
          _buildTab('All', 0),
          const SizedBox(width: AppTheme.spacingM),
          _buildTab('Top Performing', 1),
          const SizedBox(width: AppTheme.spacingM),
          _buildTab('New', 2),
        ],
      ),
    );
  }

  Widget _buildTab(String label, int index) {
    final isSelected = _selectedTab == index;
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedTab = index;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppTheme.spacingM,
          vertical: AppTheme.spacingS,
        ),
        decoration: BoxDecoration(
          color: isSelected
              ? AppTheme.primaryColor
              : AppTheme.backgroundColor,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected
                ? AppTheme.primaryColor
                : AppTheme.dividerColor,
          ),
        ),
        child: Text(
          label,
          style: AppTheme.bodyMedium.copyWith(
            color: isSelected ? Colors.white : AppTheme.textSecondary,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
          ),
        ),
      ),
    );
  }

  Widget _buildContent() {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    final filteredIndexes = _indexes.where((index) {
      if (_searchQuery.isEmpty) return true;
      return index.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          index.creatorName.toLowerCase().contains(_searchQuery.toLowerCase());
    }).toList();

    if (filteredIndexes.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.search_off,
              size: 64,
              color: AppTheme.textTertiary,
            ),
            const SizedBox(height: AppTheme.spacingM),
            Text(
              'No indexes found',
              style: AppTheme.headingSmall.copyWith(
                color: AppTheme.textSecondary,
              ),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadIndexes,
      child: ListView.builder(
        padding: const EdgeInsets.only(bottom: 80),
        itemCount: filteredIndexes.length,
        itemBuilder: (context, index) {
          return IndexCard(
            index: filteredIndexes[index],
            onTap: () {
              context.go('/index-detail/${filteredIndexes[index].id}');
            },
          );
        },
      ),
    );
  }

  Widget _buildBottomNav() {
    return BottomNavigationBar(
      currentIndex: 0,
      onTap: (index) {
        switch (index) {
          case 0:
            // Already on home
            break;
          case 1:
            context.go('/portfolio');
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

  List<CryptoIndex> _getMockIndexes() {
    // Mock data for demonstration
    return [
      CryptoIndex(
        id: '1',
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
      ),
      CryptoIndex(
        id: '2',
        name: 'DeFi Leaders',
        creatorId: 'user2',
        creatorName: 'Mike Johnson',
        tokens: [
          Token(
            id: 'uni',
            symbol: 'UNI',
            name: 'Uniswap',
            iconUrl: '',
            currentPrice: 25,
            priceChange24h: 5.1,
          ),
          Token(
            id: 'aave',
            symbol: 'AAVE',
            name: 'Aave',
            iconUrl: '',
            currentPrice: 180,
            priceChange24h: 4.3,
          ),
          Token(
            id: 'comp',
            symbol: 'COMP',
            name: 'Compound',
            iconUrl: '',
            currentPrice: 120,
            priceChange24h: 2.8,
          ),
        ],
        totalInvested: 850000,
        roiPercentage: 18.3,
        isPublished: true,
        createdAt: DateTime.now().subtract(const Duration(days: 15)),
        investorCount: 89,
      ),
      CryptoIndex(
        id: '3',
        name: 'Layer 2 Ecosystem',
        creatorId: 'user3',
        creatorName: 'Alex Rivera',
        tokens: [
          Token(
            id: 'matic',
            symbol: 'MATIC',
            name: 'Polygon',
            iconUrl: '',
            currentPrice: 0.85,
            priceChange24h: -1.2,
          ),
          Token(
            id: 'op',
            symbol: 'OP',
            name: 'Optimism',
            iconUrl: '',
            currentPrice: 2.5,
            priceChange24h: 6.7,
          ),
        ],
        totalInvested: 420000,
        roiPercentage: -3.5,
        isPublished: true,
        createdAt: DateTime.now().subtract(const Duration(days: 7)),
        investorCount: 56,
      ),
    ];
  }
}
