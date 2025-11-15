/// Application configuration constants
class AppConfig {
  // Privy Configuration
  static const String privyAppId = "cmh4sd1ig049wjp0cahagk1gy";
  static const String privyAppClientId = "client-WY6SHr4YoFjAzn6cAXFZX9HVfmiMg9xG8tgeJSJZ5ewbb";
  
  // Backend Configuration
  static const String backendUrl = 'https://873fe25e4efb.ngrok-free.app';
  
  // API Endpoints
  static const String solanaRPC = '';
  static const String authEndpoint = '/api/auth/privy-login';
  static const String verifyEndpoint = '/api/auth/verify';
  static const String logoutEndpoint = '/api/auth/logout';
  static const String createIndexEndpoint = '/api/indexes';
  static const String updateIndexEndpoint = '/api/indexes/:id';
  static const String getIndexesEndpoint = '/api/indexes';
  static const String getIndexDetailEndpoint = '/api/indexes/:id';
  static const String getMyIndexesEndpoint = '/api/indexes/my/all';
  static const String userPortfolioEndpoint = '/api/user/portfolio';
  static const String userUSDCBalanceEndpoint = '/api/user/usdc';
  static const String userSolGasEndpoint = '/api/user/sol-gas';
  static const String userInvestmentsEndpoint = '/api/user/investments';
  static const String userPrivateKeyEndpoint = '/api/user/private-key';
  // Storage Keys
  static const String tokenKey = 'privy_auth_token';
  static const String userKey = 'privy_user_data';
  
  // App Information
  static const String appName = 'IndexOne';
  static const String appVersion = '1.0.0';
  
  // Feature Flags
  static const bool enableTwitterLogin = false; // TODO: Enable when implemented
  static const bool enableVerboseLogging = true;
  
  // Index Configuration
  static const int maxTokensPerIndex = 6;
  static const String jupiterSearchApiUrl = 'https://lite-api.jup.ag/tokens/v2/search';
  
  // Token Logo URLs
  static const String solLogoUrl = 'https://raw.githubusercontent.com/solana-labs/token-list/main/assets/mainnet/So11111111111111111111111111111111111111112/logo.png';
  static const String usdcLogoUrl = 'https://raw.githubusercontent.com/solana-labs/token-list/main/assets/mainnet/EPjFWdd5AufqSSqeM2qN1xzybapC8G4wEGGkZwyTDt1v/logo.png';
  
  // Solana RPC URL (via backend proxy or direct)
  static const String solanaRpcUrl = '$backendUrl/api/rpc/solana';
}
