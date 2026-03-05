import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:personal_finance_tower/core/models/account.dart';
import 'package:personal_finance_tower/core/models/obligation.dart';
import 'package:personal_finance_tower/core/providers/providers.dart';

enum FinancialHealth { safe, watch, tight }

// Total Net Worth Provider
final netWorthProvider = Provider<double>((ref) {
  final accountsAsync = ref.watch(accountsProvider);
  
  return accountsAsync.when(
    data: (accounts) {
      return accounts.fold(0.0, (sum, account) => sum + account.currentBalance);
    },
    loading: () => 0.0,
    error: (_, __) => 0.0,
  );
});

// Total Liquid Cash Provider
final liquidCashProvider = Provider<double>((ref) {
  final accountsAsync = ref.watch(accountsProvider);
  
  return accountsAsync.when(
    data: (accounts) {
      return accounts
          .where((account) => account.isLiquid)
          .fold(0.0, (sum, account) => sum + account.currentBalance);
    },
    loading: () => 0.0,
    error: (_, __) => 0.0,
  );
});

// Total Debt Provider
final totalDebtProvider = Provider<double>((ref) {
  final accountsAsync = ref.watch(accountsProvider);
  
  return accountsAsync.when(
    data: (accounts) {
      return accounts
          .where((account) => 
              (account.type == AccountType.loan || account.type == AccountType.credit) &&
              account.currentBalance < 0)
          .fold(0.0, (sum, account) => sum + account.currentBalance.abs());
    },
    loading: () => 0.0,
    error: (_, __) => 0.0,
  );
});

// 30-Day Obligations Provider
final thirtyDayObligationsProvider = Provider<double>((ref) {
  final obligationsAsync = ref.watch(obligationsProvider);
  
  return obligationsAsync.when(
    data: (obligations) {
      final now = DateTime.now();
      final thirtyDaysFromNow = now.add(const Duration(days: 30));
      
      double total = 0.0;
      
      for (final obligation in obligations.where((o) => o.isActive)) {
        switch (obligation.frequency) {
          case ObligationFrequency.monthly:
            // All monthly obligations due within 30 days
            total += obligation.amount;
            break;
          case ObligationFrequency.quarterly:
            // Check if due within 30 days
            final daysInMonth = DateTime(now.year, now.month + 1, 0).day;
            if (obligation.dueDay <= daysInMonth && 
                _isDueWithin30Days(now, thirtyDaysFromNow, obligation.dueDay)) {
              total += obligation.amount;
            }
            break;
          case ObligationFrequency.yearly:
            // Check if due within 30 days
            if (_isDueWithin30Days(now, thirtyDaysFromNow, obligation.dueDay)) {
              total += obligation.amount;
            }
            break;
        }
      }
      
      return total;
    },
    loading: () => 0.0,
    error: (_, __) => 0.0,
  );
});

bool _isDueWithin30Days(DateTime start, DateTime end, int dueDay) {
  // Simple check if the due day falls within the 30-day window
  final currentDay = start.day;
  if (dueDay >= currentDay && dueDay <= (currentDay + 30)) {
    return true;
  }
  return false;
}

// Monthly Obligations Average Provider (for runway calculation)
final monthlyObligationsProvider = Provider<double>((ref) {
  final obligationsAsync = ref.watch(obligationsProvider);
  
  return obligationsAsync.when(
    data: (obligations) {
      double monthlyTotal = 0.0;
      
      for (final obligation in obligations.where((o) => o.isActive)) {
        switch (obligation.frequency) {
          case ObligationFrequency.monthly:
            monthlyTotal += obligation.amount;
            break;
          case ObligationFrequency.quarterly:
            monthlyTotal += obligation.amount / 3;
            break;
          case ObligationFrequency.yearly:
            monthlyTotal += obligation.amount / 12;
            break;
        }
      }
      
      return monthlyTotal;
    },
    loading: () => 0.0,
    error: (_, __) => 0.0,
  );
});

// Runway Provider (in months)
final runwayProvider = Provider<double>((ref) {
  final liquidCash = ref.watch(liquidCashProvider);
  final monthlyObligations = ref.watch(monthlyObligationsProvider);
  
  if (monthlyObligations <= 0) {
    return double.infinity;
  }
  
  return liquidCash / monthlyObligations;
});

// Financial Health Status Provider
final financialHealthProvider = Provider<FinancialHealth>((ref) {
  final runway = ref.watch(runwayProvider);
  
  if (runway >= 3) {
    return FinancialHealth.safe;
  } else if (runway >= 1) {
    return FinancialHealth.watch;
  } else {
    return FinancialHealth.tight;
  }
});

// Total Investment Value Provider
final totalInvestmentValueProvider = Provider<double>((ref) {
  final investmentsAsync = ref.watch(investmentsProvider);
  
  return investmentsAsync.when(
    data: (investments) {
      return investments.fold(0.0, (sum, investment) => sum + investment.marketValue);
    },
    loading: () => 0.0,
    error: (_, __) => 0.0,
  );
});
