class Investment {
  final String id;
  final String name;
  final String symbol;
  final double quantity;
  final double averageCost;
  final String currency;
  final double currentPrice;
  final DateTime updatedAt;

  Investment({
    required this.id,
    required this.name,
    required this.symbol,
    required this.quantity,
    required this.averageCost,
    required this.currency,
    required this.currentPrice,
    required this.updatedAt,
  });

  double get marketValue => quantity * currentPrice;
  double get totalCost => quantity * averageCost;
  double get gainLoss => marketValue - totalCost;
  double get gainLossPercentage => totalCost > 0 ? (gainLoss / totalCost) * 100 : 0;

  factory Investment.fromMap(Map<String, dynamic> data, String id) {
    return Investment(
      id: id,
      name: data['name'] ?? '',
      symbol: data['symbol'] ?? '',
      quantity: (data['quantity'] ?? 0).toDouble(),
      averageCost: (data['averageCost'] ?? 0).toDouble(),
      currency: data['currency'] ?? 'USD',
      currentPrice: (data['currentPrice'] ?? 0).toDouble(),
      updatedAt: DateTime.parse(data['updatedAt'] ?? DateTime.now().toIso8601String()),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'symbol': symbol,
      'quantity': quantity,
      'averageCost': averageCost,
      'currency': currency,
      'currentPrice': currentPrice,
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  Investment copyWith({
    String? id,
    String? name,
    String? symbol,
    double? quantity,
    double? averageCost,
    String? currency,
    double? currentPrice,
    DateTime? updatedAt,
  }) {
    return Investment(
      id: id ?? this.id,
      name: name ?? this.name,
      symbol: symbol ?? this.symbol,
      quantity: quantity ?? this.quantity,
      averageCost: averageCost ?? this.averageCost,
      currency: currency ?? this.currency,
      currentPrice: currentPrice ?? this.currentPrice,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
