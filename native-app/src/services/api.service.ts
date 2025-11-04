import axios, { AxiosInstance, AxiosError } from 'axios';
import { API_BASE_URL, API_TIMEOUT } from '../config/api';
import * as SecureStore from 'expo-secure-store';

/**
 * API Service
 * Handles all HTTP requests to the backend
 */

class ApiService {
  private api: AxiosInstance;

  constructor() {
    this.api = axios.create({
      baseURL: API_BASE_URL,
      timeout: API_TIMEOUT,
      headers: {
        'Content-Type': 'application/json',
      },
    });

    // Request interceptor to add auth token
    this.api.interceptors.request.use(
      async (config) => {
        const token = await this.getAuthToken();
        if (token) {
          config.headers.Authorization = `Bearer ${token}`;
        }
        return config;
      },
      (error) => {
        return Promise.reject(error);
      }
    );

    // Response interceptor for error handling
    this.api.interceptors.response.use(
      (response) => response,
      (error: AxiosError) => {
        if (error.response?.status === 401) {
          // Handle unauthorized - clear token and redirect to login
          this.clearAuthToken();
        }
        return Promise.reject(error);
      }
    );
  }

  // Auth token management
  async getAuthToken(): Promise<string | null> {
    try {
      return await SecureStore.getItemAsync('auth_token');
    } catch (error) {
      console.error('Error getting auth token:', error);
      return null;
    }
  }

  async setAuthToken(token: string): Promise<void> {
    try {
      await SecureStore.setItemAsync('auth_token', token);
    } catch (error) {
      console.error('Error setting auth token:', error);
    }
  }

  async clearAuthToken(): Promise<void> {
    try {
      await SecureStore.deleteItemAsync('auth_token');
    } catch (error) {
      console.error('Error clearing auth token:', error);
    }
  }

  // Generic request methods
  async get<T>(url: string, params?: any): Promise<T> {
    const response = await this.api.get<T>(url, { params });
    return response.data;
  }

  async post<T>(url: string, data?: any): Promise<T> {
    const response = await this.api.post<T>(url, data);
    return response.data;
  }

  async put<T>(url: string, data?: any): Promise<T> {
    const response = await this.api.put<T>(url, data);
    return response.data;
  }

  async delete<T>(url: string): Promise<T> {
    const response = await this.api.delete<T>(url);
    return response.data;
  }

  // Auth endpoints
  async verifyPrivyToken(privyToken: string): Promise<any> {
    return this.post('/api/auth/verify', { token: privyToken });
  }

  async getCurrentUser(): Promise<any> {
    return this.get('/api/auth/me');
  }

  // User endpoints
  async getUserProfile(): Promise<any> {
    return this.get('/api/users/profile');
  }

  // Index endpoints
  async getPublishedIndexes(): Promise<any> {
    return this.get('/api/indexes/published');
  }

  async getMyIndexes(): Promise<any> {
    return this.get('/api/indexes/my-indexes');
  }

  async getIndexById(id: string): Promise<any> {
    return this.get(`/api/indexes/${id}`);
  }

  // Token endpoints
  async getTokens(): Promise<any> {
    return this.get('/api/tokens');
  }

  async searchTokens(query: string): Promise<any> {
    return this.get('/api/tokens/search', { q: query });
  }

  // Investment endpoints
  async getMyInvestments(): Promise<any> {
    return this.get('/api/investments/my-investments');
  }

  async createInvestment(data: any): Promise<any> {
    return this.post('/api/investments', data);
  }
}

export const apiService = new ApiService();
