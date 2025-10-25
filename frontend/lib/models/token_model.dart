class Token {
  final String id;
  final String symbol;
  final String name;
  final String iconUrl;
  final double currentPrice;
  final double priceChange24h;

  Token({
    required this.id,
    required this.symbol,
    required this.name,
    required this.iconUrl,
    required this.currentPrice,
    required this.priceChange24h,
  });

  factory Token.fromJson(Map<String, dynamic> json) {
    return Token(
      id: json['id'] as String,
      symbol: json['symbol'] as String,
      name: json['name'] as String,
      iconUrl: json['icon_url'] as String,
      currentPrice: (json['current_price'] as num).toDouble(),
      priceChange24h: (json['price_change_24h'] as num).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'symbol': symbol,
      'name': name,
      'icon_url': iconUrl,
      'current_price': currentPrice,
      'price_change_24h': priceChange24h,
    };
  }
}

class TokenAllocation {
  final Token token;
  final double percentage;

  TokenAllocation({
    required this.token,
    required this.percentage,
  });

  factory TokenAllocation.fromJson(Map<String, dynamic> json) {
    return TokenAllocation(
      token: Token.fromJson(json['token'] as Map<String, dynamic>),
      percentage: (json['percentage'] as num).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'token': token.toJson(),
      'percentage': percentage,
    };
  }
}
