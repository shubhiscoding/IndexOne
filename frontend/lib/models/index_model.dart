import 'token_model.dart';

class CryptoIndex {
  final String id;
  final String name;
  final String creatorId;
  final String creatorName;
  final List<Token> tokens; // Public: tokens included (no percentages)
  final double totalInvested;
  final double roiPercentage;
  final bool isPublished;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final int investorCount;

  CryptoIndex({
    required this.id,
    required this.name,
    required this.creatorId,
    required this.creatorName,
    required this.tokens,
    required this.totalInvested,
    required this.roiPercentage,
    required this.isPublished,
    required this.createdAt,
    this.updatedAt,
    required this.investorCount,
  });

  factory CryptoIndex.fromJson(Map<String, dynamic> json) {
    return CryptoIndex(
      id: json['id'] as String,
      name: json['name'] as String,
      creatorId: json['creator_id'] as String,
      creatorName: json['creator_name'] as String,
      tokens: (json['tokens'] as List)
          .map((token) => Token.fromJson(token as Map<String, dynamic>))
          .toList(),
      totalInvested: (json['total_invested'] as num).toDouble(),
      roiPercentage: (json['roi_percentage'] as num).toDouble(),
      isPublished: json['is_published'] as bool,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'] as String)
          : null,
      investorCount: json['investor_count'] as int,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'creator_id': creatorId,
      'creator_name': creatorName,
      'tokens': tokens.map((token) => token.toJson()).toList(),
      'total_invested': totalInvested,
      'roi_percentage': roiPercentage,
      'is_published': isPublished,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
      'investor_count': investorCount,
    };
  }

  bool get isPositiveROI => roiPercentage >= 0;
}

class IndexDetail extends CryptoIndex {
  final List<TokenAllocation>? allocations; // Private: only for creator
  final List<PerformanceDataPoint> performanceHistory;

  IndexDetail({
    required super.id,
    required super.name,
    required super.creatorId,
    required super.creatorName,
    required super.tokens,
    required super.totalInvested,
    required super.roiPercentage,
    required super.isPublished,
    required super.createdAt,
    super.updatedAt,
    required super.investorCount,
    this.allocations,
    required this.performanceHistory,
  });

  factory IndexDetail.fromJson(Map<String, dynamic> json) {
    return IndexDetail(
      id: json['id'] as String,
      name: json['name'] as String,
      creatorId: json['creator_id'] as String,
      creatorName: json['creator_name'] as String,
      tokens: (json['tokens'] as List)
          .map((token) => Token.fromJson(token as Map<String, dynamic>))
          .toList(),
      totalInvested: (json['total_invested'] as num).toDouble(),
      roiPercentage: (json['roi_percentage'] as num).toDouble(),
      isPublished: json['is_published'] as bool,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'] as String)
          : null,
      investorCount: json['investor_count'] as int,
      allocations: json['allocations'] != null
          ? (json['allocations'] as List)
              .map((alloc) =>
                  TokenAllocation.fromJson(alloc as Map<String, dynamic>))
              .toList()
          : null,
      performanceHistory: (json['performance_history'] as List)
          .map((point) =>
              PerformanceDataPoint.fromJson(point as Map<String, dynamic>))
          .toList(),
    );
  }
}

class PerformanceDataPoint {
  final DateTime date;
  final double value;

  PerformanceDataPoint({
    required this.date,
    required this.value,
  });

  factory PerformanceDataPoint.fromJson(Map<String, dynamic> json) {
    return PerformanceDataPoint(
      date: DateTime.parse(json['date'] as String),
      value: (json['value'] as num).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'date': date.toIso8601String(),
      'value': value,
    };
  }
}

class Investment {
  final String id;
  final String indexId;
  final String indexName;
  final double amount;
  final double currentValue;
  final double roiPercentage;
  final DateTime investedAt;

  Investment({
    required this.id,
    required this.indexId,
    required this.indexName,
    required this.amount,
    required this.currentValue,
    required this.roiPercentage,
    required this.investedAt,
  });

  factory Investment.fromJson(Map<String, dynamic> json) {
    return Investment(
      id: json['id'] as String,
      indexId: json['index_id'] as String,
      indexName: json['index_name'] as String,
      amount: (json['amount'] as num).toDouble(),
      currentValue: (json['current_value'] as num).toDouble(),
      roiPercentage: (json['roi_percentage'] as num).toDouble(),
      investedAt: DateTime.parse(json['invested_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'index_id': indexId,
      'index_name': indexName,
      'amount': amount,
      'current_value': currentValue,
      'roi_percentage': roiPercentage,
      'invested_at': investedAt.toIso8601String(),
    };
  }
}
