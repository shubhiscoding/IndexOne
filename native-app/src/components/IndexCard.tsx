import React from 'react';
import { View, Text, StyleSheet, TouchableOpacity } from 'react-native';
import { Ionicons } from '@expo/vector-icons';
import { colors, spacing, borderRadius, typography, shadows } from '../config/theme';
import { CryptoIndex } from '../types';

interface IndexCardProps {
  index: CryptoIndex;
  onPress: () => void;
}

export const IndexCard: React.FC<IndexCardProps> = ({ index, onPress }) => {
  const isPositiveROI = index.roiPercentage >= 0;
  const roiColor = isPositiveROI ? colors.success : colors.error;
  const roiIcon = isPositiveROI ? 'trending-up' : 'trending-down';

  const formatCurrency = (amount: number): string => {
    if (amount >= 1000000) {
      return `$${(amount / 1000000).toFixed(1)}M`;
    } else if (amount >= 1000) {
      return `$${(amount / 1000).toFixed(1)}K`;
    }
    return `$${amount.toFixed(0)}`;
  };

  return (
    <TouchableOpacity style={styles.card} onPress={onPress} activeOpacity={0.7}>
      {/* Header */}
      <View style={styles.header}>
        <View style={styles.headerLeft}>
          <Text style={styles.indexName} numberOfLines={1}>
            {index.name}
          </Text>
          <Text style={styles.creatorName}>by {index.creatorName}</Text>
        </View>
        
        {/* ROI Badge */}
        <View style={[styles.roiBadge, { backgroundColor: roiColor + '1A' }]}>
          <Ionicons name={roiIcon} size={16} color={roiColor} />
          <Text style={[styles.roiText, { color: roiColor }]}>
            {isPositiveROI ? '+' : ''}{index.roiPercentage.toFixed(2)}%
          </Text>
        </View>
      </View>

      {/* Tokens */}
      <View style={styles.tokensContainer}>
        {index.tokens.slice(0, 5).map((token, idx) => (
          <View key={token.id || idx} style={styles.tokenChip}>
            <Text style={styles.tokenSymbol}>{token.symbol}</Text>
          </View>
        ))}
        {index.tokens.length > 5 && (
          <View style={[styles.tokenChip, styles.moreTokensChip]}>
            <Text style={styles.moreTokensText}>+{index.tokens.length - 5}</Text>
          </View>
        )}
      </View>

      {/* Stats */}
      <View style={styles.statsContainer}>
        <View style={styles.statItem}>
          <Text style={styles.statLabel}>Total Invested</Text>
          <Text style={styles.statValue}>{formatCurrency(index.totalInvested)}</Text>
        </View>
        
        <View style={styles.divider} />
        
        <View style={styles.statItem}>
          <Text style={styles.statLabel}>Investors</Text>
          <Text style={styles.statValue}>{index.investorCount}</Text>
        </View>
      </View>
    </TouchableOpacity>
  );
};

const styles = StyleSheet.create({
  card: {
    backgroundColor: colors.card,
    borderRadius: borderRadius.l,
    padding: spacing.m,
    marginHorizontal: spacing.m,
    marginVertical: spacing.s,
    ...shadows.card,
  },
  header: {
    flexDirection: 'row',
    justifyContent: 'space-between',
    alignItems: 'flex-start',
    marginBottom: spacing.m,
  },
  headerLeft: {
    flex: 1,
    marginRight: spacing.m,
  },
  indexName: {
    ...typography.headingSmall,
    marginBottom: 4,
  },
  creatorName: {
    ...typography.bodySmall,
    color: colors.textSecondary,
  },
  roiBadge: {
    flexDirection: 'row',
    alignItems: 'center',
    paddingHorizontal: 12,
    paddingVertical: 6,
    borderRadius: 20,
    gap: 4,
  },
  roiText: {
    ...typography.bodySmall,
    fontWeight: '600',
    marginLeft: 4,
  },
  tokensContainer: {
    flexDirection: 'row',
    flexWrap: 'wrap',
    gap: 8,
    marginBottom: spacing.m,
  },
  tokenChip: {
    paddingHorizontal: 10,
    paddingVertical: 6,
    backgroundColor: colors.background,
    borderRadius: borderRadius.s,
    borderWidth: 1,
    borderColor: colors.divider,
  },
  tokenSymbol: {
    ...typography.bodySmall,
    fontWeight: '600',
    color: colors.textPrimary,
  },
  moreTokensChip: {
    backgroundColor: colors.primary + '1A',
    borderColor: 'transparent',
  },
  moreTokensText: {
    ...typography.bodySmall,
    fontWeight: '600',
    color: colors.primary,
  },
  statsContainer: {
    flexDirection: 'row',
    alignItems: 'center',
  },
  statItem: {
    flex: 1,
    alignItems: 'center',
  },
  statLabel: {
    ...typography.bodySmall,
    color: colors.textSecondary,
    marginBottom: 4,
    textAlign: 'center',
  },
  statValue: {
    ...typography.bodyLarge,
    fontWeight: '600',
    textAlign: 'center',
  },
  divider: {
    width: 1,
    height: 32,
    backgroundColor: colors.divider,
  },
});
