import React, { useState, useEffect } from 'react';
import {
  View,
  Text,
  StyleSheet,
  SafeAreaView,
  FlatList,
  TextInput,
  TouchableOpacity,
  RefreshControl,
  ActivityIndicator,
} from 'react-native';
import { Ionicons } from '@expo/vector-icons';
import { IndexCard } from '../components/IndexCard';
import { colors, spacing, borderRadius, typography } from '../config/theme';
import { apiService } from '../services/api.service';
import { CryptoIndex } from '../types';

interface HomeScreenProps {
  onIndexPress: (indexId: string) => void;
  onCreatePress: () => void;
}

export const HomeScreen: React.FC<HomeScreenProps> = ({
  onIndexPress,
  onCreatePress,
}) => {
  const [indexes, setIndexes] = useState<CryptoIndex[]>([]);
  const [filteredIndexes, setFilteredIndexes] = useState<CryptoIndex[]>([]);
  const [isLoading, setIsLoading] = useState(true);
  const [isRefreshing, setIsRefreshing] = useState(false);
  const [searchQuery, setSearchQuery] = useState('');
  const [selectedTab, setSelectedTab] = useState(0);

  useEffect(() => {
    loadIndexes();
  }, []);

  useEffect(() => {
    filterIndexes();
  }, [searchQuery, indexes, selectedTab]);

  const loadIndexes = async () => {
    try {
      setIsLoading(true);
      // TODO: Replace with actual API call
      // const data = await apiService.getPublishedIndexes();
      
      // Mock data for now
      await new Promise(resolve => setTimeout(resolve, 1000));
      const mockData = getMockIndexes();
      setIndexes(mockData);
    } catch (error) {
      console.error('Error loading indexes:', error);
    } finally {
      setIsLoading(false);
    }
  };

  const handleRefresh = async () => {
    setIsRefreshing(true);
    await loadIndexes();
    setIsRefreshing(false);
  };

  const filterIndexes = () => {
    let filtered = [...indexes];

    // Apply search filter
    if (searchQuery.trim()) {
      filtered = filtered.filter(
        (index) =>
          index.name.toLowerCase().includes(searchQuery.toLowerCase()) ||
          index.creatorName.toLowerCase().includes(searchQuery.toLowerCase())
      );
    }

    // Apply tab filter
    if (selectedTab === 1) {
      // Top Performing
      filtered = filtered.filter((index) => index.roiPercentage > 10);
      filtered.sort((a, b) => b.roiPercentage - a.roiPercentage);
    } else if (selectedTab === 2) {
      // New
      filtered.sort(
        (a, b) =>
          new Date(b.createdAt).getTime() - new Date(a.createdAt).getTime()
      );
    }

    setFilteredIndexes(filtered);
  };

  const renderHeader = () => (
    <View style={styles.header}>
      <View style={styles.headerLeft}>
        <Text style={styles.headerTitle}>Explore Indexes</Text>
        <Text style={styles.headerSubtitle}>
          Discover and invest in curated portfolios
        </Text>
      </View>
      <TouchableOpacity style={styles.notificationButton}>
        <Ionicons name="notifications-outline" size={24} color={colors.textPrimary} />
      </TouchableOpacity>
    </View>
  );

  const renderSearchBar = () => (
    <View style={styles.searchContainer}>
      <View style={styles.searchBar}>
        <Ionicons name="search" size={20} color={colors.textSecondary} />
        <TextInput
          style={styles.searchInput}
          placeholder="Search indexes..."
          placeholderTextColor={colors.textTertiary}
          value={searchQuery}
          onChangeText={setSearchQuery}
        />
        {searchQuery.length > 0 && (
          <TouchableOpacity onPress={() => setSearchQuery('')}>
            <Ionicons name="close-circle" size={20} color={colors.textSecondary} />
          </TouchableOpacity>
        )}
      </View>
    </View>
  );

  const renderTabs = () => (
    <View style={styles.tabsContainer}>
      <TouchableOpacity
        style={[styles.tab, selectedTab === 0 && styles.tabActive]}
        onPress={() => setSelectedTab(0)}
      >
        <Text
          style={[styles.tabText, selectedTab === 0 && styles.tabTextActive]}
        >
          All
        </Text>
      </TouchableOpacity>
      
      <TouchableOpacity
        style={[styles.tab, selectedTab === 1 && styles.tabActive]}
        onPress={() => setSelectedTab(1)}
      >
        <Text
          style={[styles.tabText, selectedTab === 1 && styles.tabTextActive]}
        >
          Top Performing
        </Text>
      </TouchableOpacity>
      
      <TouchableOpacity
        style={[styles.tab, selectedTab === 2 && styles.tabActive]}
        onPress={() => setSelectedTab(2)}
      >
        <Text
          style={[styles.tabText, selectedTab === 2 && styles.tabTextActive]}
        >
          New
        </Text>
      </TouchableOpacity>
    </View>
  );

  const renderEmptyState = () => (
    <View style={styles.emptyState}>
      <Ionicons name="search-off" size={64} color={colors.textTertiary} />
      <Text style={styles.emptyStateText}>No indexes found</Text>
      <Text style={styles.emptyStateSubtext}>
        Try adjusting your search or filters
      </Text>
    </View>
  );

  const renderCreateButton = () => (
    <TouchableOpacity style={styles.fab} onPress={onCreatePress}>
      <Ionicons name="add" size={24} color={colors.white} />
      <Text style={styles.fabText}>Create Index</Text>
    </TouchableOpacity>
  );

  if (isLoading) {
    return (
      <SafeAreaView style={styles.container}>
        <View style={styles.loadingContainer}>
          <ActivityIndicator size="large" color={colors.primary} />
        </View>
      </SafeAreaView>
    );
  }

  return (
    <SafeAreaView style={styles.container}>
      <FlatList
        data={filteredIndexes}
        keyExtractor={(item) => item.id}
        renderItem={({ item }) => (
          <IndexCard index={item} onPress={() => onIndexPress(item.id)} />
        )}
        ListHeaderComponent={
          <>
            {renderHeader()}
            {renderSearchBar()}
            {renderTabs()}
          </>
        }
        ListEmptyComponent={renderEmptyState}
        contentContainerStyle={styles.listContent}
        refreshControl={
          <RefreshControl
            refreshing={isRefreshing}
            onRefresh={handleRefresh}
            tintColor={colors.primary}
          />
        }
      />
      {renderCreateButton()}
    </SafeAreaView>
  );
};

// Mock data - same as Flutter app
const getMockIndexes = (): CryptoIndex[] => [
  {
    id: '1',
    name: 'Blue Chip Crypto',
    creatorId: 'user1',
    creatorName: 'Sarah Chen',
    tokens: [
      {
        id: 'btc',
        symbol: 'BTC',
        name: 'Bitcoin',
        currentPrice: 45000,
        priceChange24h: 2.5,
      },
      {
        id: 'eth',
        symbol: 'ETH',
        name: 'Ethereum',
        currentPrice: 3000,
        priceChange24h: 3.2,
      },
    ],
    totalInvested: 1250000,
    roiPercentage: 24.5,
    isPublished: true,
    createdAt: new Date(Date.now() - 30 * 24 * 60 * 60 * 1000).toISOString(),
    investorCount: 142,
  },
  {
    id: '2',
    name: 'DeFi Leaders',
    creatorId: 'user2',
    creatorName: 'Mike Johnson',
    tokens: [
      {
        id: 'uni',
        symbol: 'UNI',
        name: 'Uniswap',
        currentPrice: 25,
        priceChange24h: 5.1,
      },
      {
        id: 'aave',
        symbol: 'AAVE',
        name: 'Aave',
        currentPrice: 180,
        priceChange24h: 4.3,
      },
      {
        id: 'comp',
        symbol: 'COMP',
        name: 'Compound',
        currentPrice: 120,
        priceChange24h: 2.8,
      },
    ],
    totalInvested: 850000,
    roiPercentage: 18.3,
    isPublished: true,
    createdAt: new Date(Date.now() - 15 * 24 * 60 * 60 * 1000).toISOString(),
    investorCount: 89,
  },
  {
    id: '3',
    name: 'Layer 2 Ecosystem',
    creatorId: 'user3',
    creatorName: 'Alex Rivera',
    tokens: [
      {
        id: 'matic',
        symbol: 'MATIC',
        name: 'Polygon',
        currentPrice: 0.85,
        priceChange24h: -1.2,
      },
      {
        id: 'op',
        symbol: 'OP',
        name: 'Optimism',
        currentPrice: 2.5,
        priceChange24h: 6.7,
      },
    ],
    totalInvested: 420000,
    roiPercentage: -3.5,
    isPublished: true,
    createdAt: new Date(Date.now() - 7 * 24 * 60 * 60 * 1000).toISOString(),
    investorCount: 56,
  },
];

const styles = StyleSheet.create({
  container: {
    flex: 1,
    backgroundColor: colors.background,
  },
  loadingContainer: {
    flex: 1,
    justifyContent: 'center',
    alignItems: 'center',
  },
  listContent: {
    paddingBottom: 100,
  },
  header: {
    flexDirection: 'row',
    justifyContent: 'space-between',
    alignItems: 'flex-start',
    padding: spacing.l,
  },
  headerLeft: {
    flex: 1,
  },
  headerTitle: {
    ...typography.headingLarge,
    marginBottom: 4,
  },
  headerSubtitle: {
    ...typography.bodyMedium,
    color: colors.textSecondary,
  },
  notificationButton: {
    padding: spacing.s,
  },
  searchContainer: {
    paddingHorizontal: spacing.l,
    marginBottom: spacing.m,
  },
  searchBar: {
    flexDirection: 'row',
    alignItems: 'center',
    backgroundColor: colors.white,
    borderRadius: borderRadius.m,
    paddingHorizontal: spacing.m,
    paddingVertical: spacing.m,
    borderWidth: 1,
    borderColor: colors.divider,
    gap: spacing.s,
  },
  searchInput: {
    flex: 1,
    ...typography.bodyLarge,
    color: colors.textPrimary,
  },
  tabsContainer: {
    flexDirection: 'row',
    paddingHorizontal: spacing.l,
    marginBottom: spacing.m,
    gap: spacing.m,
  },
  tab: {
    paddingHorizontal: spacing.m,
    paddingVertical: spacing.s,
    borderRadius: 20,
    backgroundColor: colors.background,
    borderWidth: 1,
    borderColor: colors.divider,
  },
  tabActive: {
    backgroundColor: colors.primary,
    borderColor: colors.primary,
  },
  tabText: {
    ...typography.bodyMedium,
    color: colors.textSecondary,
  },
  tabTextActive: {
    color: colors.white,
    fontWeight: '600',
  },
  emptyState: {
    flex: 1,
    justifyContent: 'center',
    alignItems: 'center',
    paddingVertical: spacing.xxl * 2,
  },
  emptyStateText: {
    ...typography.headingSmall,
    color: colors.textSecondary,
    marginTop: spacing.m,
  },
  emptyStateSubtext: {
    ...typography.bodyMedium,
    color: colors.textTertiary,
    marginTop: spacing.s,
  },
  fab: {
    position: 'absolute',
    bottom: spacing.l,
    right: spacing.l,
    backgroundColor: colors.primary,
    flexDirection: 'row',
    alignItems: 'center',
    paddingVertical: spacing.m,
    paddingHorizontal: spacing.l,
    borderRadius: 28,
    elevation: 4,
    shadowColor: colors.primary,
    shadowOffset: { width: 0, height: 4 },
    shadowOpacity: 0.3,
    shadowRadius: 8,
    gap: spacing.s,
  },
  fabText: {
    ...typography.button,
    fontSize: 16,
  },
});
