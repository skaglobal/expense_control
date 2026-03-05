enum AccountType {
  bank,
  credit,
  loan,
  investment,
  cash;

  String get displayName {
    switch (this) {
      case AccountType.bank:
        return 'Bank';
      case AccountType.credit:
        return 'Credit';
      case AccountType.loan:
        return 'Loan';
      case AccountType.investment:
        return 'Investment';
      case AccountType.cash:
        return 'Cash';
    }
  }
}

class Account {
  final String id;
  final String name;
  final AccountType type;
  final String currency;
  final double currentBalance;
  final bool isLiquid;
  final String country;
  final DateTime updatedAt;

  Account({
    required this.id,
    required this.name,
    required this.type,
    required this.currency,
    required this.currentBalance,
    required this.isLiquid,
    required this.country,
    required this.updatedAt,
  });

  factory Account.fromMap(Map<String, dynamic> data, String id) {
    return Account(
      id: id,
      name: data['name'] ?? '',
      type: AccountType.values.firstWhere(
        (e) => e.name == data['type'],
        orElse: () => AccountType.bank,
      ),
      currency: data['currency'] ?? 'USD',
      currentBalance: (data['currentBalance'] ?? 0).toDouble(),
      isLiquid: data['isLiquid'] ?? false,
      country: data['country'] ?? '',
      updatedAt: DateTime.parse(data['updatedAt'] ?? DateTime.now().toIso8601String()),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'type': type.name,
      'currency': currency,
      'currentBalance': currentBalance,
      'isLiquid': isLiquid,
      'country': country,
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  Account copyWith({
    String? id,
    String? name,
    AccountType? type,
    String? currency,
    double? currentBalance,
    bool? isLiquid,
    String? country,
    DateTime? updatedAt,
  }) {
    return Account(
      id: id ?? this.id,
      name: name ?? this.name,
      type: type ?? this.type,
      currency: currency ?? this.currency,
      currentBalance: currentBalance ?? this.currentBalance,
      isLiquid: isLiquid ?? this.isLiquid,
      country: country ?? this.country,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
