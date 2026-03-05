import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:personal_finance_tower/core/providers/providers.dart';
import 'package:personal_finance_tower/core/models/account.dart';
import 'package:personal_finance_tower/core/models/obligation.dart';
import 'package:personal_finance_tower/core/models/investment.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  String? _selectedCurrency;
  double? _safetyThreshold;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final userProfileAsync = ref.watch(userProfileProvider);

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          const SliverAppBar.large(
            title: Text('Settings'),
            floating: false,
            pinned: true,
          ),
          SliverPadding(
            padding: const EdgeInsets.all(24),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                userProfileAsync.when(
                  data: (profile) {
                    if (profile != null && _selectedCurrency == null) {
                      _selectedCurrency = profile.baseCurrency;
                      _safetyThreshold = profile.monthlySafetyThreshold;
                    }

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Preferences Section
                        Text(
                          'Preferences',
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        const SizedBox(height: 16),

                        Card(
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                            side: BorderSide(
                              color: theme.colorScheme.outlineVariant
                                  .withOpacity(0.5),
                            ),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(24),
                            child: Column(
                              children: [
                                DropdownButtonFormField<String>(
                                  initialValue: _selectedCurrency,
                                  decoration: const InputDecoration(
                                    labelText: 'Base Currency',
                                    border: OutlineInputBorder(),
                                    helperText:
                                        'Primary currency for calculations',
                                  ),
                                  items: ['USD', 'EUR', 'GBP', 'INR', 'JPY']
                                      .map((currency) {
                                    return DropdownMenuItem(
                                      value: currency,
                                      child: Text(currency),
                                    );
                                  }).toList(),
                                  onChanged: (value) {
                                    if (value != null) {
                                      setState(
                                          () => _selectedCurrency = value);
                                    }
                                  },
                                ),

                                const SizedBox(height: 24),

                                TextField(
                                  decoration: const InputDecoration(
                                    labelText: 'Monthly Safety Threshold',
                                    border: OutlineInputBorder(),
                                    helperText:
                                        'Minimum safe monthly obligations',
                                  ),
                                  keyboardType:
                                      const TextInputType.numberWithOptions(
                                          decimal: true),
                                  controller: TextEditingController(
                                    text:
                                        _safetyThreshold?.toString() ?? '0',
                                  ),
                                  onChanged: (value) {
                                    _safetyThreshold =
                                        double.tryParse(value) ?? 0.0;
                                  },
                                ),

                                const SizedBox(height: 24),

                                FilledButton.icon(
                                  onPressed: _saveSettings,
                                  icon: const Icon(Icons.save),
                                  label: const Text('Save Settings'),
                                ),
                              ],
                            ),
                          ),
                        ),

                        const SizedBox(height: 32),

                        // Sample Data
                        Text(
                          'Developer Tools',
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        const SizedBox(height: 16),

                        Card(
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                            side: BorderSide(
                              color: theme.colorScheme.outlineVariant
                                  .withOpacity(0.5),
                            ),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(24),
                            child: Column(
                              children: [
                                OutlinedButton.icon(
                                  onPressed: _loadSampleData,
                                  icon: const Icon(Icons.data_object),
                                  label: const Text('Load Sample Data'),
                                  style: OutlinedButton.styleFrom(
                                    minimumSize: const Size.fromHeight(48),
                                  ),
                                ),
                                const SizedBox(height: 12),
                                OutlinedButton.icon(
                                  onPressed: _clearAllData,
                                  icon: const Icon(Icons.delete_sweep),
                                  label: const Text('Clear All Data'),
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor:
                                        theme.colorScheme.error,
                                    minimumSize: const Size.fromHeight(48),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                  loading: () =>
                      const Center(child: CircularProgressIndicator()),
                  error: (error, stack) =>
                      Center(child: Text('Error: $error')),
                ),
              ]),
            ),
          ),
        ],
      ),
    );
  }

  void _saveSettings() {
    ref.read(userProfileNotifierProvider.notifier).update(
          baseCurrency: _selectedCurrency,
          monthlySafetyThreshold: _safetyThreshold,
        );
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Settings saved successfully')),
      );
    }
  }

  Future<void> _loadSampleData() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Load Sample Data'),
        content: const Text(
            'This will add sample accounts, obligations, and investments. Continue?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Load Data'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      final accountsNotifier =
          ref.read(accountsNotifierProvider.notifier);
      final obligationsNotifier =
          ref.read(obligationsNotifierProvider.notifier);
      final investmentsNotifier =
          ref.read(investmentsNotifierProvider.notifier);

      // Sample accounts
      accountsNotifier.add(Account(
        id: '',
        name: 'Main Checking',
        type: AccountType.bank,
        currency: 'USD',
        currentBalance: 12500.0,
        isLiquid: true,
        country: 'US',
        updatedAt: DateTime.now(),
      ));
      accountsNotifier.add(Account(
        id: '',
        name: 'Savings Account',
        type: AccountType.bank,
        currency: 'USD',
        currentBalance: 35000.0,
        isLiquid: true,
        country: 'US',
        updatedAt: DateTime.now(),
      ));
      accountsNotifier.add(Account(
        id: '',
        name: 'Credit Card',
        type: AccountType.credit,
        currency: 'USD',
        currentBalance: -2400.0,
        isLiquid: false,
        country: 'US',
        updatedAt: DateTime.now(),
      ));
      accountsNotifier.add(Account(
        id: '',
        name: 'Car Loan',
        type: AccountType.loan,
        currency: 'USD',
        currentBalance: -15000.0,
        isLiquid: false,
        country: 'US',
        updatedAt: DateTime.now(),
      ));

      // Sample obligations
      obligationsNotifier.add(Obligation(
        id: '',
        name: 'Rent',
        amount: 1800.0,
        currency: 'USD',
        dueDay: 1,
        frequency: ObligationFrequency.monthly,
        isActive: true,
        createdAt: DateTime.now(),
      ));
      obligationsNotifier.add(Obligation(
        id: '',
        name: 'Internet',
        amount: 60.0,
        currency: 'USD',
        dueDay: 15,
        frequency: ObligationFrequency.monthly,
        isActive: true,
        createdAt: DateTime.now(),
      ));
      obligationsNotifier.add(Obligation(
        id: '',
        name: 'Car Insurance',
        amount: 450.0,
        currency: 'USD',
        dueDay: 10,
        frequency: ObligationFrequency.quarterly,
        isActive: true,
        createdAt: DateTime.now(),
      ));

      // Sample investments
      investmentsNotifier.add(Investment(
        id: '',
        name: 'Apple Inc.',
        symbol: 'AAPL',
        quantity: 10,
        averageCost: 150.0,
        currency: 'USD',
        currentPrice: 178.0,
        updatedAt: DateTime.now(),
      ));
      investmentsNotifier.add(Investment(
        id: '',
        name: 'S&P 500 ETF',
        symbol: 'VOO',
        quantity: 5,
        averageCost: 380.0,
        currency: 'USD',
        currentPrice: 420.0,
        updatedAt: DateTime.now(),
      ));

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Sample data loaded successfully!')),
        );
      }
    }
  }

  Future<void> _clearAllData() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear All Data'),
        content: const Text(
            'This will remove all accounts, obligations, and investments. Continue?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
            child: const Text('Clear'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      final accounts =
          ref.read(accountsNotifierProvider);
      for (final a in List.from(accounts)) {
        ref.read(accountsNotifierProvider.notifier).delete(a.id);
      }
      final obligations = ref.read(obligationsNotifierProvider);
      for (final o in List.from(obligations)) {
        ref.read(obligationsNotifierProvider.notifier).delete(o.id);
      }
      final investments = ref.read(investmentsNotifierProvider);
      for (final i in List.from(investments)) {
        ref.read(investmentsNotifierProvider.notifier).delete(i.id);
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('All data cleared')),
        );
      }
    }
  }
}
