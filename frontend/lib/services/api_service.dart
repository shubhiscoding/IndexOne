import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/index_model.dart';
import '../models/token_model.dart';
import '../models/user_model.dart';

class ApiService {
  // TODO: Replace with actual API base URL
  static const String baseUrl = 'https://api.indexone.com';
  
  // TODO: Store token securely using flutter_secure_storage
  static String? _authToken;

  // Headers
  static Map<String, String> get _headers => {
    'Content-Type': 'application/json',
    if (_authToken != null) 'Authorization': 'Bearer $_authToken',
  };

  // Authentication
  static Future<Map<String, dynamic>> signup({
    required String email,
    required String password,
    required String name,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/api/auth/signup'),
      headers: _headers,
      body: jsonEncode({
        'email': email,
        'password': password,
        'name': name,
      }),
    );

    if (response.statusCode == 201) {
      final data = jsonDecode(response.body);
      _authToken = data['token'];
      return data;
    } else {
      throw Exception('Failed to signup: ${response.body}');
    }
  }

  static Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/api/auth/login'),
      headers: _headers,
      body: jsonEncode({
        'email': email,
        'password': password,
      }),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      _authToken = data['token'];
      return data;
    } else {
      throw Exception('Failed to login: ${response.body}');
    }
  }

  static Future<void> logout() async {
    _authToken = null;
    // TODO: Clear stored token from secure storage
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

    final response = await http.get(uri, headers: _headers);

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((json) => CryptoIndex.fromJson(json)).toList();
    } else {
      throw Exception('Failed to load indexes: ${response.body}');
    }
  }

  static Future<IndexDetail> getIndexDetail(String indexId) async {
    final response = await http.get(
      Uri.parse('$baseUrl/api/indexes/$indexId'),
      headers: _headers,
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
    final response = await http.post(
      Uri.parse('$baseUrl/api/indexes'),
      headers: _headers,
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

    final response = await http.put(
      Uri.parse('$baseUrl/api/indexes/$indexId'),
      headers: _headers,
      body: jsonEncode(body),
    );

    if (response.statusCode == 200) {
      return CryptoIndex.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Failed to update index: ${response.body}');
    }
  }

  static Future<void> publishIndex(String indexId, bool publish) async {
    final response = await http.post(
      Uri.parse('$baseUrl/api/indexes/$indexId/publish'),
      headers: _headers,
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
    final response = await http.post(
      Uri.parse('$baseUrl/api/investments'),
      headers: _headers,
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
    final response = await http.get(
      Uri.parse('$baseUrl/api/investments/user'),
      headers: _headers,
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
    final response = await http.get(
      Uri.parse('$baseUrl/api/dashboard/creator'),
      headers: _headers,
    );

    if (response.statusCode == 200) {
      return CreatorStats.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Failed to load creator stats: ${response.body}');
    }
  }

  static Future<List<CryptoIndex>> getMyIndexes() async {
    final response = await http.get(
      Uri.parse('$baseUrl/api/indexes/my'),
      headers: _headers,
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
    final response = await http.get(
      Uri.parse('$baseUrl/api/user/me'),
      headers: _headers,
    );

    if (response.statusCode == 200) {
      return User.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Failed to load user: ${response.body}');
    }
  }

  // Tokens
  static Future<List<Token>> getAvailableTokens() async {
    final response = await http.get(
      Uri.parse('$baseUrl/api/tokens'),
      headers: _headers,
    );

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((json) => Token.fromJson(json)).toList();
    } else {
      throw Exception('Failed to load tokens: ${response.body}');
    }
  }
}
