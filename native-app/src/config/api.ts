/**
 * API Configuration
 * Backend API endpoints and configuration
 */

// Update this with your backend URL
export const API_BASE_URL = __DEV__ 
  ? 'https://9639ca00c15b.ngrok-free.app'  // Development
  : 'https://your-production-api.com';  // Production

export const API_ENDPOINTS = {
  // Auth endpoints
  AUTH: {
    VERIFY: '/api/auth/verify',
    ME: '/api/auth/me',
  },
  
  // User endpoints
  USERS: {
    BASE: '/api/users',
    PROFILE: '/api/users/profile',
  },
  
  // Index endpoints
  INDEXES: {
    BASE: '/api/indexes',
    PUBLISHED: '/api/indexes/published',
    MY_INDEXES: '/api/indexes/my-indexes',
  },
  
  // Token endpoints
  TOKENS: {
    BASE: '/api/tokens',
    SEARCH: '/api/tokens/search',
  },
  
  // Investment endpoints
  INVESTMENTS: {
    BASE: '/api/investments',
    MY_INVESTMENTS: '/api/investments/my-investments',
  },
};

export const API_TIMEOUT = 30000; // 30 seconds
