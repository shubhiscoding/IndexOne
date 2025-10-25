class JupiterToken {
  final String id; // mint address
  final String name;
  final String symbol;
  final String? icon;
  final int decimals;
  final double? usdPrice;
  final double? mcap;
  final double? liquidity;
  final bool isVerified;
  final List<String> tags;

  JupiterToken({
    required this.id,
    required this.name,
    required this.symbol,
    this.icon,
    required this.decimals,
    this.usdPrice,
    this.mcap,
    this.liquidity,
    required this.isVerified,
    required this.tags,
  });

  factory JupiterToken.fromJson(Map<String, dynamic> json) {
    return JupiterToken(
      id: json['id'] as String,
      name: json['name'] as String,
      symbol: json['symbol'] as String,
      icon: json['icon'] as String?,
      decimals: json['decimals'] as int,
      usdPrice: json['usdPrice']?.toDouble(),
      mcap: json['mcap']?.toDouble(),
      liquidity: json['liquidity']?.toDouble(),
      isVerified: json['isVerified'] as bool? ?? false,
      tags: (json['tags'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'symbol': symbol,
      'icon': icon,
      'decimals': decimals,
      'usdPrice': usdPrice,
      'mcap': mcap,
      'liquidity': liquidity,
      'isVerified': isVerified,
      'tags': tags,
    };
  }
}

class SelectedToken {
  final JupiterToken token;
  double allocation; // percentage (0-100)

  SelectedToken({
    required this.token,
    this.allocation = 0.0,
  });
}
