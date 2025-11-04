/**
 * Privy Authentication Service
 * Handles Privy authentication flow with Expo SDK
 * 
 * This service mirrors the Flutter implementation and provides:
 * - Email OTP authentication
 * - Embedded Solana wallet management
 * - Transaction signing
 * - Backend authentication
 */

import * as SecureStore from 'expo-secure-store';
import { PRIVY_APP_ID, PRIVY_CLIENT_ID } from '../config/privy';
import { API_BASE_URL } from '../config/api';
import { PrivyConfig } from '@privy-io/expo';

// Storage keys
const TOKEN_KEY = 'auth_token';
const USER_KEY = 'user_data';

export interface PrivyUser {
  id: string;
  email?: string;
  walletAddress?: string;
  embeddedSolanaWallets?: Array<{
    address: string;
  }>;
}

export interface AuthResult {
  success: boolean;
  user?: PrivyUser;
  token?: string;
  error?: string;
}

export interface BackendAuthResponse {
  user: any;
  token: string;
}

class PrivyService {
  private currentUser: PrivyUser | null = null;
  private privyInitialized: boolean = false;

  /**
   * Initialize Privy SDK
   * Call this when the app starts
   */
  initialize(): void {
    if (this.privyInitialized) return;

    console.log('Initializing Privy with App ID:', PRIVY_APP_ID);
    
    // TODO: When integrating real Privy Expo SDK, initialize here:
    // import { PrivyProvider } from '@privy-io/expo';
    // Configure Privy with appId and clientId
    
    this.privyInitialized = true;
  }

  /**
   * Send OTP to email
   * Uses Privy's email authentication
   */
  async sendEmailCode(email: string): Promise<AuthResult> {
    try {
      console.log('Sending OTP to:', email);
      
      // TODO: Replace with actual Privy SDK call
      // const result = await privy.email.sendCode(email);
      
      // Mock implementation for now
      await new Promise(resolve => setTimeout(resolve, 1000));
      
      return {
        success: true,
      };
    } catch (error: any) {
      console.error('Send email code error:', error);
      return {
        success: false,
        error: error.message || 'Failed to send OTP',
      };
    }
  }

  /**
   * Verify email OTP and login
   * Returns Privy auth token on success
   */
  async verifyEmailCode(email: string, code: string): Promise<AuthResult> {
    try {
      console.log('Verifying OTP for:', email);
      
      // TODO: Replace with actual Privy SDK call
      // const result = await privy.email.loginWithCode({ email, code });
      // const privyToken = await result.getAccessToken();
      
      // Mock Privy token for now
      const mockPrivyToken = 'privy_token_' + Date.now();
      
      // Authenticate with backend using Privy token
      const backendAuth = await this.authenticateWithBackend(mockPrivyToken);
      
      if (backendAuth) {
        this.currentUser = {
          id: backendAuth.user.id,
          email: backendAuth.user.email,
          walletAddress: backendAuth.user.walletAddress,
        };
        
        return {
          success: true,
          user: this.currentUser,
          token: backendAuth.token,
        };
      }
      
      return {
        success: false,
        error: 'Backend authentication failed',
      };
    } catch (error: any) {
      console.error('Verify email code error:', error);
      return {
        success: false,
        error: error.message || 'Failed to verify OTP',
      };
    }
  }

  /**
   * Get access token from authenticated Privy user
   */
  async getAccessToken(): Promise<string | null> {
    try {
      // TODO: Replace with actual Privy SDK call
      // const user = await privy.getUser();
      // if (user) {
      //   const token = await user.getAccessToken();
      //   return token;
      // }
      
      // For now, return stored token
      return await this.getAuthToken();
    } catch (error) {
      console.error('Get access token error:', error);
      return null;
    }
  }

  /**
   * Send auth token to backend for verification and user creation
   * This creates/updates the user in our database
   */
  async authenticateWithBackend(authToken: string): Promise<BackendAuthResponse | null> {
    try {
      const response = await fetch(`${API_BASE_URL}/api/auth/privy`, {
        method: 'POST',
        headers: {
          'Content-Type': 'application/json',
        },
        body: JSON.stringify({ authToken }),
      });

      if (response.ok) {
        const data = await response.json();
        
        // Store token and user data locally
        await SecureStore.setItemAsync(TOKEN_KEY, authToken);
        await SecureStore.setItemAsync(USER_KEY, JSON.stringify(data.user));
        
        return data;
      } else {
        const errorData = await response.json();
        console.error('Backend authentication failed:', errorData);
        return null;
      }
    } catch (error) {
      console.error('Backend auth error:', error);
      return null;
    }
  }

  /**
   * Check current Privy authentication state
   */
  async checkAuthState(): Promise<boolean> {
    try {
      // TODO: Replace with actual Privy SDK call
      // const authState = await privy.getAuthState();
      // return authState.isAuthenticated;
      
      // For now, check if we have a stored token
      const token = await this.getAuthToken();
      return !!token;
    } catch (error) {
      console.error('Check auth state error:', error);
      return false;
    }
  }

  /**
   * Get current Privy user
   */
  async getCurrentUser(): Promise<PrivyUser | null> {
    if (this.currentUser) {
      return this.currentUser;
    }

    try {
      // TODO: Replace with actual Privy SDK call
      // const user = await privy.getUser();
      // return user;
      
      // For now, get from storage
      const userData = await this.getUserData();
      if (userData) {
        this.currentUser = {
          id: userData.id,
          email: userData.email,
          walletAddress: userData.walletAddress,
        };
        return this.currentUser;
      }
      
      return null;
    } catch (error) {
      console.error('Get current user error:', error);
      return null;
    }
  }

  /**
   * Get stored auth token
   */
  async getAuthToken(): Promise<string | null> {
    try {
      return await SecureStore.getItemAsync(TOKEN_KEY);
    } catch (error) {
      console.error('Get auth token error:', error);
      return null;
    }
  }

  /**
   * Get stored user data
   */
  async getUserData(): Promise<any | null> {
    try {
      const userJson = await SecureStore.getItemAsync(USER_KEY);
      if (userJson) {
        const user = JSON.parse(userJson);
        
        // TODO: Get wallet address from Privy
        // const privyUser = await privy.getUser();
        // if (privyUser?.embeddedSolanaWallets?.length > 0) {
        //   user.walletAddress = privyUser.embeddedSolanaWallets[0].address;
        // }
        
        return user;
      }
      return null;
    } catch (error) {
      console.error('Get user data error:', error);
      return null;
    }
  }

  /**
   * Update stored user data
   */
  async updateStoredUserData(updates: Record<string, any>): Promise<void> {
    try {
      const userJson = await SecureStore.getItemAsync(USER_KEY);
      if (userJson) {
        const userData = JSON.parse(userJson);
        const updatedData = { ...userData, ...updates };
        await SecureStore.setItemAsync(USER_KEY, JSON.stringify(updatedData));
      }
    } catch (error) {
      console.error('Update user data error:', error);
    }
  }

  /**
   * Check if user is authenticated
   */
  async isAuthenticated(): Promise<boolean> {
    const token = await this.getAuthToken();
    return !!token;
  }

  /**
   * Get Solana wallet address
   */
  async getWalletAddress(): Promise<string | null> {
    try {
      // TODO: Replace with actual Privy SDK call
      // const user = await privy.getUser();
      // if (user?.embeddedSolanaWallets?.length > 0) {
      //   return user.embeddedSolanaWallets[0].address;
      // }
      
      const userData = await this.getUserData();
      return userData?.walletAddress || null;
    } catch (error) {
      console.error('Get wallet address error:', error);
      return null;
    }
  }

  /**
   * Sign and send Solana transaction
   * Returns the transaction hash on success
   */
  async signAndSendTransaction(params: {
    base64Transaction: string;
    walletPublicKey: string;
  }): Promise<string> {
    try {
      const { base64Transaction, walletPublicKey } = params;
      
      // TODO: Replace with actual Privy SDK call
      // const user = await privy.getUser();
      // if (!user?.embeddedSolanaWallets?.length) {
      //   throw new Error('No Solana wallet found');
      // }
      // 
      // const solanaWallet = user.embeddedSolanaWallets[0];
      // const signature = await solanaWallet.provider.signMessage(base64Transaction);
      
      console.log('Signing transaction for wallet:', walletPublicKey);
      
      // Mock signature for now
      const mockSignature = 'mock_signature_' + Date.now();
      
      // Send transaction to Solana RPC
      const SOLANA_RPC_URL = 'https://api.devnet.solana.com'; // Use mainnet in production
      
      const response = await fetch(SOLANA_RPC_URL, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({
          jsonrpc: '2.0',
          id: 1,
          method: 'sendTransaction',
          params: [
            base64Transaction,
            {
              encoding: 'base64',
              skipPreflight: false,
              preflightCommitment: 'confirmed',
            },
          ],
        }),
      });

      if (response.ok) {
        const data = await response.json();
        if (data.result) {
          console.log('Transaction sent with hash:', data.result);
          return data.result;
        } else if (data.error) {
          throw new Error(`RPC Error: ${data.error.message}`);
        } else {
          throw new Error('Unknown RPC response');
        }
      } else {
        throw new Error(`Failed to send transaction: ${response.status}`);
      }
    } catch (error) {
      console.error('Sign and send transaction error:', error);
      throw error;
    }
  }

  /**
   * Create index with client-side transaction signing
   * This is the main method to call when creating an index
   */
  async createIndexWithSigning(params: {
    indexName: string;
    tokens: Array<{ symbol: string; allocation: number }>;
    investmentAmount: number;
    isPublic: boolean;
  }): Promise<any> {
    try {
      const { indexName, tokens, investmentAmount, isPublic } = params;
      
      // Step 1: Prepare the transaction on the backend
      console.log('Preparing transaction...');
      const authToken = await this.getAuthToken();
      
      const prepareResponse = await fetch(`${API_BASE_URL}/api/indexes/prepare`, {
        method: 'POST',
        headers: {
          'Content-Type': 'application/json',
          'Authorization': `Bearer ${authToken}`,
        },
        body: JSON.stringify({
          index: {
            name: indexName,
            tokens,
            investmentAmount,
            isPublic,
          },
        }),
      });

      if (!prepareResponse.ok) {
        const errorData = await prepareResponse.json();
        throw new Error(errorData.error?.message || 'Failed to prepare transaction');
      }

      const prepareData = await prepareResponse.json();
      const base64Transaction = prepareData.data.transaction;
      const indexData = prepareData.data.indexData;

      // Step 2: Get user's wallet
      const walletPublicKey = await this.getWalletAddress();
      if (!walletPublicKey) {
        throw new Error('No Solana wallet found');
      }

      // Step 3: Sign and send the transaction
      console.log('Signing and sending transaction...');
      const txHash = await this.signAndSendTransaction({
        base64Transaction,
        walletPublicKey,
      });

      // Step 4: Save the index in the database
      console.log('Saving index to database...');
      const saveResponse = await fetch(`${API_BASE_URL}/api/indexes/save`, {
        method: 'POST',
        headers: {
          'Content-Type': 'application/json',
          'Authorization': `Bearer ${authToken}`,
        },
        body: JSON.stringify({
          indexData,
          transactionHash: txHash,
        }),
      });

      if (!saveResponse.ok) {
        const errorData = await saveResponse.json();
        throw new Error(errorData.error?.message || 'Failed to save index');
      }

      const saveData = await saveResponse.json();
      console.log('Index created successfully!');
      return saveData;
    } catch (error) {
      console.error('Create index error:', error);
      throw error;
    }
  }

  /**
   * Send USDC transaction
   */
  async sendUSDC(params: {
    recipientAddress: string;
    amount: number;
  }): Promise<string> {
    try {
      const { recipientAddress, amount } = params;
      
      // TODO: Implement USDC transfer with Privy
      // 1. Get the user's embedded Solana wallet
      // 2. Create a USDC SPL token transfer instruction
      // 3. Build and sign the transaction using Privy
      // 4. Send the transaction to the Solana network
      
      console.log(`Sending ${amount} USDC to ${recipientAddress}`);
      
      throw new Error(
        'USDC transfer requires Privy SDK integration. ' +
        'You need to:\n' +
        '1. Get the wallet using privy.getUser()\n' +
        '2. Create a USDC transfer instruction\n' +
        '3. Use signAndSendTransaction from Privy'
      );
    } catch (error) {
      console.error('Send USDC error:', error);
      throw error;
    }
  }

  /**
   * Fund wallet (open Privy funding modal)
   */
  async fundWallet(): Promise<void> {
    try {
      // TODO: Implement Privy funding modal
      // await privy.fundWallet();
      
      throw new Error('Fund wallet not yet implemented');
    } catch (error) {
      console.error('Fund wallet error:', error);
      throw error;
    }
  }

  /**
   * Export private key
   */
  async exportPrivateKey(): Promise<string> {
    try {
      // TODO: Implement private key export with Privy
      // const user = await privy.getUser();
      // const privateKey = await user.embeddedSolanaWallets[0].exportPrivateKey();
      
      throw new Error('Export private key not yet implemented');
    } catch (error) {
      console.error('Export private key error:', error);
      throw error;
    }
  }

  /**
   * Logout user
   */
  async logout(): Promise<void> {
    try {
      // TODO: Call Privy logout
      // await privy.logout();
      
      // Clear stored data
      await SecureStore.deleteItemAsync(TOKEN_KEY);
      await SecureStore.deleteItemAsync(USER_KEY);
      
      this.currentUser = null;
      
      console.log('User logged out successfully');
    } catch (error) {
      console.error('Logout error:', error);
      throw error;
    }
  }

  /**
   * Clear auth token
   */
  async clearAuthToken(): Promise<void> {
    try {
      await SecureStore.deleteItemAsync(TOKEN_KEY);
    } catch (error) {
      console.error('Clear auth token error:', error);
    }
  }
}

export const privyService = new PrivyService();
