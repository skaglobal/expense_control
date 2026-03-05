enum ObligationFrequency {
  monthly,
  quarterly,
  yearly;

  String get displayName {
    switch (this) {
      case ObligationFrequency.monthly:
        return 'Monthly';
      case ObligationFrequency.quarterly:
        return 'Quarterly';
      case ObligationFrequency.yearly:
        return 'Yearly';
    }
  }
}

class Obligation {
  final String id;
  final String name;
  final double amount;
  final String currency;
  final int dueDay;
  final ObligationFrequency frequency;
  final bool isActive;
  final DateTime createdAt;

  Obligation({
    required this.id,
    required this.name,
    required this.amount,
    required this.currency,
    required this.dueDay,
    required this.frequency,
    required this.isActive,
    required this.createdAt,
  });

  factory Obligation.fromMap(Map<String, dynamic> data, String id) {
    return Obligation(
      id: id,
      name: data['name'] ?? '',
      amount: (data['amount'] ?? 0).toDouble(),
      currency: data['currency'] ?? 'USD',
      dueDay: data['dueDay'] ?? 1,
      frequency: ObligationFrequency.values.firstWhere(
        (e) => e.name == data['frequency'],
        orElse: () => ObligationFrequency.monthly,
      ),
      isActive: data['isActive'] ?? true,
      createdAt: DateTime.parse(data['createdAt'] ?? DateTime.now().toIso8601String()),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'amount': amount,
      'currency': currency,
      'dueDay': dueDay,
      'frequency': frequency.name,
      'isActive': isActive,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  Obligation copyWith({
    String? id,
    String? name,
    double? amount,
    String? currency,
    int? dueDay,
    ObligationFrequency? frequency,
    bool? isActive,
    DateTime? createdAt,
  }) {
    return Obligation(
      id: id ?? this.id,
      name: name ?? this.name,
      amount: amount ?? this.amount,
      currency: currency ?? this.currency,
      dueDay: dueDay ?? this.dueDay,
      frequency: frequency ?? this.frequency,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
