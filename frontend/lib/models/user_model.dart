class User {
  final String id;
  final String email;
  final String name;
  final String walletAddress;
  final DateTime createdAt;
  final double totalInvested;
  final double portfolioValue;
  final double totalCommissionsEarned;

  User({
    required this.id,
    required this.email,
    required this.name,
    required this.walletAddress,
    required this.createdAt,
    required this.totalInvested,
    required this.portfolioValue,
    required this.totalCommissionsEarned,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] as String,
      email: json['email'] as String,
      name: json['name'] as String,
      walletAddress: json['wallet_address'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
      totalInvested: (json['total_invested'] as num).toDouble(),
      portfolioValue: (json['portfolio_value'] as num).toDouble(),
      totalCommissionsEarned: (json['total_commissions_earned'] as num).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'name': name,
      'wallet_address': walletAddress,
      'created_at': createdAt.toIso8601String(),
      'total_invested': totalInvested,
      'portfolio_value': portfolioValue,
      'total_commissions_earned': totalCommissionsEarned,
    };
  }

  double get portfolioROI {
    if (totalInvested == 0) return 0;
    return ((portfolioValue - totalInvested) / totalInvested) * 100;
  }
}

class CreatorStats {
  final int totalIndexes;
  final int publishedIndexes;
  final double totalCommissionsEarned;
  final double monthlyCommissions;
  final int totalInvestors;

  CreatorStats({
    required this.totalIndexes,
    required this.publishedIndexes,
    required this.totalCommissionsEarned,
    required this.monthlyCommissions,
    required this.totalInvestors,
  });

  factory CreatorStats.fromJson(Map<String, dynamic> json) {
    return CreatorStats(
      totalIndexes: json['total_indexes'] as int,
      publishedIndexes: json['published_indexes'] as int,
      totalCommissionsEarned: (json['total_commissions_earned'] as num).toDouble(),
      monthlyCommissions: (json['monthly_commissions'] as num).toDouble(),
      totalInvestors: json['total_investors'] as int,
    );
  }
}
