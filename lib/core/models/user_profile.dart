class UserProfile {
  final String uid;
  final String baseCurrency;
  final double monthlySafetyThreshold;
  final DateTime createdAt;

  UserProfile({
    required this.uid,
    required this.baseCurrency,
    required this.monthlySafetyThreshold,
    required this.createdAt,
  });

  static UserProfile defaults() {
    return UserProfile(
      uid: 'local',
      baseCurrency: 'USD',
      monthlySafetyThreshold: 0,
      createdAt: DateTime.now(),
    );
  }

  UserProfile copyWith({
    String? uid,
    String? baseCurrency,
    double? monthlySafetyThreshold,
    DateTime? createdAt,
  }) {
    return UserProfile(
      uid: uid ?? this.uid,
      baseCurrency: baseCurrency ?? this.baseCurrency,
      monthlySafetyThreshold: monthlySafetyThreshold ?? this.monthlySafetyThreshold,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
