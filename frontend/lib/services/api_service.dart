import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/index_model.dart';
import '../models/user_model.dart';
import '../config/app_config.dart';
import 'privy_service.dart';

class ApiService {
  static String get baseUrl => AppConfig.backendUrl;

  // Headers
  static Future<Map<String, String>> _getHeaders() async {
    print("========================================Getting Header============================================");
    final token = await PrivyService.getAuthToken();
    if (token == null){
      print("====================================================================================");
      print('Token is null');
      print("====================================================================================");
    }
    return {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  // Authentication
  static Future<Map<String, dynamic>> signup({
    required String email,
    required String password,
    required String name,
  }) async {
    final headers = await _getHeaders();
    final response = await http.post(
      Uri.parse('$baseUrl/api/auth/signup'),
      headers: headers,
      body: jsonEncode({
        'email': email,
        'password': password,
        'name': name,
      }),
    );

    if (response.statusCode == 201) {
      final data = jsonDecode(response.body);
      return data;
    } else {
      throw Exception('Failed to signup: ${response.body}');
    }
  }

  static Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    final headers = await _getHeaders();
    final response = await http.post(
      Uri.parse('$baseUrl/api/auth/login'),
      headers: headers,
      body: jsonEncode({
        'email': email,
        'password': password,
      }),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data;
    } else {
      throw Exception('Failed to login: ${response.body}');
    }
  }

  static Future<void> logout() async {
    await PrivyService.logout();
  }

  // Indexes
  static Future<List<CryptoIndex>> getIndexes({
    String? filter,
    String? search,
  }) async {
    final queryParams = <String, String>{};
    if (filter != null) queryParams['filter'] = filter;
    if (search != null) queryParams['search'] = search;

    final uri = Uri.parse('$baseUrl/api/indexes').replace(
      queryParameters: queryParams.isEmpty ? null : queryParams,
    );

    final headers = await _getHeaders();
    final response = await http.get(uri, headers: headers);

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((json) => CryptoIndex.fromJson(json)).toList();
    } else {
      throw Exception('Failed to load indexes: ${response.body}');
    }
  }

  static Future<IndexDetail> getIndexDetail(String indexId) async {
    final headers = await _getHeaders();
    final response = await http.get(
      Uri.parse('$baseUrl${AppConfig.getIndexDetailEndpoint.replaceAll(':id', indexId)}'),
      headers: headers,
    );

    if (response.statusCode == 200) {
      return IndexDetail.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Failed to load index detail: ${response.body}');
    }
  }

  // Prepare Index Transaction (returns base64 encoded transaction)
  static Future<Map<String, dynamic>> prepareIndexTransaction({
    required String indexName,
    required List<Map<String, dynamic>> tokens,
    required double investmentAmount,
    required bool isPublic,
  }) async {
    final headers = await _getHeaders();
    final response = await http.post(
      Uri.parse('$baseUrl/api/indexes/prepare'),
      headers: headers,
      body: jsonEncode({
        'index': {
          'name': indexName,
          'tokens': tokens,
          'investmentAmount': investmentAmount,
          'isPublic': isPublic,
        },
      }),
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      final data = jsonDecode(response.body);
      return data;
    } else {
      final errorData = jsonDecode(response.body);
      throw Exception(errorData['error']?['message'] ?? 'Failed to prepare transaction');
    }
  }

  // Save Index After Transaction (called after client signs and sends transaction)
  static Future<Map<String, dynamic>> saveIndexAfterTransaction({
    required Map<String, dynamic> indexData,
    required String transactionHash,
  }) async {
    final headers = await _getHeaders();
    final response = await http.post(
      Uri.parse('$baseUrl/api/indexes/save'),
      headers: headers,
      body: jsonEncode({
        'indexData': indexData,
        'transactionHash': transactionHash,
      }),
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      final data = jsonDecode(response.body);
      return data;
    } else {
      final errorData = jsonDecode(response.body);
      throw Exception(errorData['error']?['message'] ?? 'Failed to save index');
    }
  }

  static Future<Map<String, dynamic>> updateIndex({
    required String indexId,
    required bool isPublic,
    required double totalInvested,
  }) async {
    final headers = await _getHeaders();
    final response = await http.put(
      Uri.parse('$baseUrl${AppConfig.updateIndexEndpoint.replaceAll(':id', indexId)}'),
      headers: headers,
      body: jsonEncode({
        'index': {
          'id': indexId,
          'isPublic': isPublic,
          'totalInvested': totalInvested,
        },
      }),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data;
    } else {
      final errorData = jsonDecode(response.body);
      throw Exception(errorData['error']?['message'] ?? 'Failed to update index');
    }
  }

  // Get user's created indexes
  static Future<List<dynamic>> getMyIndexes() async {
    final headers = await _getHeaders();
    final response = await http.get(
      Uri.parse('$baseUrl${AppConfig.getMyIndexesEndpoint}'),
      headers: headers,
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data['indexes'] ?? [];
    } else {
      throw Exception('Failed to load my indexes: ${response.body}');
    }
  }

  // Investments
  static Future<Investment> investInIndex({
    required String indexId,
    required double amount,
  }) async {
    final headers = await _getHeaders();
    final response = await http.post(
      Uri.parse('$baseUrl/api/investments'),
      headers: headers,
      body: jsonEncode({
        'index_id': indexId,
        'amount': amount,
      }),
    );

    if (response.statusCode == 201) {
      return Investment.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Failed to invest: ${response.body}');
    }
  }

  static Future<List<Investment>> getUserInvestments() async {
    final headers = await _getHeaders();
    final response = await http.get(
      Uri.parse('$baseUrl${AppConfig.userInvestmentsEndpoint}'),
      headers: headers,
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final List<dynamic> investmentsList = data['investments'];
      return investmentsList.map((json) => Investment.fromJson(json)).toList();
    } else {
      throw Exception('Failed to load investments: ${response.body}');
    }
  }

  // Dashboard
  static Future<CreatorStats> getCreatorStats() async {
    final headers = await _getHeaders();
    final response = await http.get(
      Uri.parse('$baseUrl/api/dashboard/creator'),
      headers: headers,
    );

    if (response.statusCode == 200) {
      return CreatorStats.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Failed to load creator stats: ${response.body}');
    }
  }

  static Future<Map<String, dynamic>> getPortfolio() async {
    final headers = await _getHeaders();
    final response = await http.get(
      Uri.parse('$baseUrl${AppConfig.userPortfolioEndpoint}'),
      headers: headers,
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Failed to load portfolio: ${response.body}');
    }
  }

  static Future<Map<String, dynamic>> getUSDCBalance() async {
    final headers = await _getHeaders();
    final response = await http.get(
      Uri.parse('$baseUrl${AppConfig.userUSDCBalanceEndpoint}'),
      headers: headers,
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Failed to load USDC balance: ${response.body}');
    }
  }

  static Future<Map<String, dynamic>> getSolGasBalance() async {
    final headers = await _getHeaders();
    final response = await http.get(
      Uri.parse('$baseUrl${AppConfig.userSolGasEndpoint}'),
      headers: headers,
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Failed to load SOL gas balance: ${response.body}');
    }
  }

  // User
  static Future<User> getCurrentUser() async {
    final headers = await _getHeaders();
    final response = await http.get(
      Uri.parse('$baseUrl/api/user/me'),
      headers: headers,
    );

    if (response.statusCode == 200) {
      return User.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Failed to load user: ${response.body}');
    }
  }

  // User
  static Future<String> exportPrivateKey() async {
    final headers = await _getHeaders();
    final response = await http.get(
      Uri.parse('$baseUrl${AppConfig.userPrivateKeyEndpoint}'),
      headers: headers,
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data['privateKey'];
    } else {
      throw Exception('Failed to export wallet: ${response.body}');
    }
  }

  static Future<Map<String, dynamic>> updateUser({String? name, String? email}) async {
    final headers = await _getHeaders();
    final body = <String, dynamic>{};
    if (name != null) body['name'] = name;
    if (email != null) body['email'] = email;

    final response = await http.put(
      Uri.parse('$baseUrl/api/user/me'),
      headers: headers,
      body: jsonEncode(body),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      final errorData = jsonDecode(response.body);
      throw Exception(errorData['error']?['message'] ?? 'Failed to update user');
    }
  }


  // Jupiter Token Search
  static Future<List<dynamic>> searchJupiterTokens(String query) async {
    if (query.isEmpty) return [];
    
    final response = await http.get(
      Uri.parse('${AppConfig.jupiterSearchApiUrl}?query=$query'),
    );

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data;
    } else {
      throw Exception('Failed to search tokens: ${response.body}');
    }
  }

  // Create Investment
  static Future<Map<String, dynamic>> createInvestment({
    required String indexName,
    required List<Map<String, dynamic>> tokens,
    required double investmentAmount,
    required bool isPublic,
  }) async {
    final headers = await _getHeaders();
    final response = await http.post(
      Uri.parse('$baseUrl/api/investments'),
      headers: headers,
      body: jsonEncode({
        'index': {
          'name': indexName,
          'tokens': tokens,
          'investmentAmount': investmentAmount,
          'isPublic': isPublic,
        },
      }),
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      final data = jsonDecode(response.body);
      return data;
    } else {
      final errorData = jsonDecode(response.body);
      throw Exception(errorData['error']?['message'] ?? 'Failed to create investment');
    }
  }
}
