/**
 * TypeScript Type Definitions
 * Matches the backend API and Flutter models
 */

export interface Token {
  id: string;
  symbol: string;
  name: string;
  iconUrl?: string;
  currentPrice: number;
  priceChange24h: number;
}

export interface CryptoIndex {
  id: string;
  name: string;
  creatorId: string;
  creatorName: string;
  tokens: Token[];
  totalInvested: number;
  roiPercentage: number;
  isPublished: boolean;
  createdAt: string;
  updatedAt?: string;
  investorCount: number;
}

export interface TokenAllocation {
  tokenId: string;
  percentage: number;
}

export interface PerformanceDataPoint {
  date: string;
  value: number;
}

export interface IndexDetail extends CryptoIndex {
  allocations?: TokenAllocation[];
  performanceHistory: PerformanceDataPoint[];
}

export interface Investment {
  id: string;
  indexId: string;
  indexName: string;
  amount: number;
  currentValue: number;
  roiPercentage: number;
  investedAt: string;
}

export interface User {
  id: string;
  email?: string;
  walletAddress?: string;
  createdAt: string;
  totalInvested: number;
  portfolioValue: number;
  totalCommissionsEarned: number;
}
