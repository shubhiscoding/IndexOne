import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/index_model.dart';
import '../models/token_model.dart';
import '../models/user_model.dart';
import '../config/app_config.dart';
import 'privy_service.dart';

class ApiService {
  static String get baseUrl => AppConfig.backendUrl;

  // Headers
  static Future<Map<String, String>> _getHeaders() async {
    final token = await PrivyService.getAuthToken();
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
      Uri.parse('$baseUrl/api/indexes/$indexId'),
      headers: headers,
    );

    if (response.statusCode == 200) {
      return IndexDetail.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Failed to load index detail: ${response.body}');
    }
  }

  static Future<CryptoIndex> createIndex({
    required String name,
    required List<TokenAllocation> allocations,
    required bool isPublished,
  }) async {
    final headers = await _getHeaders();
    final response = await http.post(
      Uri.parse('$baseUrl/api/indexes'),
      headers: headers,
      body: jsonEncode({
        'name': name,
        'allocations': allocations.map((a) => a.toJson()).toList(),
        'is_published': isPublished,
      }),
    );

    if (response.statusCode == 201) {
      return CryptoIndex.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Failed to create index: ${response.body}');
    }
  }

  static Future<CryptoIndex> updateIndex({
    required String indexId,
    String? name,
    List<TokenAllocation>? allocations,
    bool? isPublished,
  }) async {
    final body = <String, dynamic>{};
    if (name != null) body['name'] = name;
    if (allocations != null) {
      body['allocations'] = allocations.map((a) => a.toJson()).toList();
    }
    if (isPublished != null) body['is_published'] = isPublished;

    final headers = await _getHeaders();
    final response = await http.put(
      Uri.parse('$baseUrl/api/indexes/$indexId'),
      headers: headers,
      body: jsonEncode(body),
    );

    if (response.statusCode == 200) {
      return CryptoIndex.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Failed to update index: ${response.body}');
    }
  }

  static Future<void> publishIndex(String indexId, bool publish) async {
    final headers = await _getHeaders();
    final response = await http.post(
      Uri.parse('$baseUrl/api/indexes/$indexId/publish'),
      headers: headers,
      body: jsonEncode({'is_published': publish}),
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to publish/unpublish index: ${response.body}');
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
      Uri.parse('$baseUrl/api/investments/user'),
      headers: headers,
    );

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((json) => Investment.fromJson(json)).toList();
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
      Uri.parse('$baseUrl/api/dashboard/portfolio'),
      headers: headers,
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Failed to load portfolio: ${response.body}');
    }
  }

  static Future<List<CryptoIndex>> getMyIndexes() async {
    final headers = await _getHeaders();
    final response = await http.get(
      Uri.parse('$baseUrl/api/indexes/my'),
      headers: headers,
    );

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((json) => CryptoIndex.fromJson(json)).toList();
    } else {
      throw Exception('Failed to load my indexes: ${response.body}');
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

  // Tokens
  static Future<List<Token>> getAvailableTokens() async {
    final headers = await _getHeaders();
    final response = await http.get(
      Uri.parse('$baseUrl/api/tokens'),
      headers: headers,
    );

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((json) => Token.fromJson(json)).toList();
    } else {
      throw Exception('Failed to load tokens: ${response.body}');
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
