import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:personal_finance_tower/core/models/user_profile.dart';
import 'package:personal_finance_tower/core/models/account.dart';
import 'package:personal_finance_tower/core/models/obligation.dart';
import 'package:personal_finance_tower/core/models/investment.dart';

// ---------------------------------------------------------------------------
// User Profile (local settings)
// ---------------------------------------------------------------------------

class UserProfileNotifier extends StateNotifier<UserProfile> {
  UserProfileNotifier() : super(UserProfile.defaults());

  void update({String? baseCurrency, double? monthlySafetyThreshold}) {
    state = state.copyWith(
      baseCurrency: baseCurrency,
      monthlySafetyThreshold: monthlySafetyThreshold,
    );
  }
}

final userProfileNotifierProvider =
    StateNotifierProvider<UserProfileNotifier, UserProfile>(
  (ref) => UserProfileNotifier(),
);

// Exposed as AsyncValue<UserProfile?> so existing screens compile unchanged
final userProfileProvider = Provider<AsyncValue<UserProfile?>>((ref) {
  return AsyncValue.data(ref.watch(userProfileNotifierProvider));
});

// ---------------------------------------------------------------------------
// Accounts (local in-memory state)
// ---------------------------------------------------------------------------

class AccountsNotifier extends StateNotifier<List<Account>> {
  AccountsNotifier() : super([]);

  void add(Account account) {
    final id = DateTime.now().millisecondsSinceEpoch.toString();
    state = [...state, account.copyWith(id: id)];
  }

  void update(Account account) {
    state = state.map((a) => a.id == account.id ? account : a).toList();
  }

  void delete(String id) {
    state = state.where((a) => a.id != id).toList();
  }
}

final accountsNotifierProvider =
    StateNotifierProvider<AccountsNotifier, List<Account>>(
  (ref) => AccountsNotifier(),
);

// Exposed as AsyncValue<List<Account>> so existing screens compile unchanged
final accountsProvider = Provider<AsyncValue<List<Account>>>((ref) {
  return AsyncValue.data(ref.watch(accountsNotifierProvider));
});

// ---------------------------------------------------------------------------
// Obligations (local in-memory state)
// ---------------------------------------------------------------------------

class ObligationsNotifier extends StateNotifier<List<Obligation>> {
  ObligationsNotifier() : super([]);

  void add(Obligation obligation) {
    final id = DateTime.now().millisecondsSinceEpoch.toString();
    state = [...state, obligation.copyWith(id: id)];
  }

  void update(Obligation obligation) {
    state =
        state.map((o) => o.id == obligation.id ? obligation : o).toList();
  }

  void delete(String id) {
    state = state.where((o) => o.id != id).toList();
  }
}

final obligationsNotifierProvider =
    StateNotifierProvider<ObligationsNotifier, List<Obligation>>(
  (ref) => ObligationsNotifier(),
);

// Exposed as AsyncValue<List<Obligation>> so existing screens compile unchanged
final obligationsProvider = Provider<AsyncValue<List<Obligation>>>((ref) {
  return AsyncValue.data(ref.watch(obligationsNotifierProvider));
});

// ---------------------------------------------------------------------------
// Investments (local in-memory state)
// ---------------------------------------------------------------------------

class InvestmentsNotifier extends StateNotifier<List<Investment>> {
  InvestmentsNotifier() : super([]);

  void add(Investment investment) {
    final id = DateTime.now().millisecondsSinceEpoch.toString();
    state = [...state, investment.copyWith(id: id)];
  }

  void update(Investment investment) {
    state =
        state.map((i) => i.id == investment.id ? investment : i).toList();
  }

  void delete(String id) {
    state = state.where((i) => i.id != id).toList();
  }
}

final investmentsNotifierProvider =
    StateNotifierProvider<InvestmentsNotifier, List<Investment>>(
  (ref) => InvestmentsNotifier(),
);

// Exposed as AsyncValue<List<Investment>> so existing screens compile unchanged
final investmentsProvider = Provider<AsyncValue<List<Investment>>>((ref) {
  return AsyncValue.data(ref.watch(investmentsNotifierProvider));
});
