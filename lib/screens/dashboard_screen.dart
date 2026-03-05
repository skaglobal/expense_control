import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:personal_finance_tower/core/providers/providers.dart';
import 'package:personal_finance_tower/core/providers/metrics_providers.dart';
import 'package:personal_finance_tower/core/services/pdf_service.dart';
import 'package:personal_finance_tower/widgets/metric_card.dart';
import 'package:personal_finance_tower/widgets/health_indicator.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    
    final netWorth = ref.watch(netWorthProvider);
    final liquidCash = ref.watch(liquidCashProvider);
    final thirtyDayObligations = ref.watch(thirtyDayObligationsProvider);
    final runway = ref.watch(runwayProvider);
    final totalDebt = ref.watch(totalDebtProvider);
    final health = ref.watch(financialHealthProvider);
    final userProfileAsync = ref.watch(userProfileProvider);
    
    final currency = userProfileAsync.value?.baseCurrency ?? 'USD';

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _exportPdf(context, ref, currency),
        icon: const Icon(Icons.picture_as_pdf),
        label: const Text('Export PDF'),
        backgroundColor: theme.colorScheme.primary,
        foregroundColor: Colors.white,
      ),
      body: CustomScrollView(
        slivers: [
          const SliverAppBar.large(
            title: Text('Dashboard'),
            floating: false,
            pinned: true,
          ),
          SliverPadding(
            padding: const EdgeInsets.all(24),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                // Financial Health Indicator
                HealthIndicator(health: health),
                
                const SizedBox(height: 32),
                
                // Metrics Grid
                LayoutBuilder(
                  builder: (context, constraints) {
                    final crossAxisCount = constraints.maxWidth > 1200 ? 3 : 
                                          constraints.maxWidth > 800 ? 2 : 1;
                    
                    return GridView.count(
                      crossAxisCount: crossAxisCount,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisSpacing: 16,
                      mainAxisSpacing: 16,
                      childAspectRatio: 2.5,
                      children: [
                        MetricCard(
                          title: 'Total Net Worth',
                          value: formatCurrency(netWorth, currency: currency),
                          icon: Icons.account_balance_wallet,
                          color: theme.colorScheme.primary,
                        ),
                        MetricCard(
                          title: 'Liquid Cash',
                          value: formatCurrency(liquidCash, currency: currency),
                          icon: Icons.water_drop,
                          color: Colors.blue.shade600,
                        ),
                        MetricCard(
                          title: '30-Day Obligations',
                          value: formatCurrency(thirtyDayObligations, currency: currency),
                          icon: Icons.calendar_today,
                          color: Colors.orange.shade600,
                        ),
                        MetricCard(
                          title: 'Runway',
                          value: runway.isInfinite 
                              ? '∞' 
                              : '${runway.toStringAsFixed(1)} months',
                          icon: Icons.flight_takeoff,
                          color: Colors.green.shade600,
                        ),
                        MetricCard(
                          title: 'Total Debt',
                          value: formatCurrency(totalDebt, currency: currency),
                          icon: Icons.credit_card,
                          color: Colors.red.shade600,
                        ),
                      ],
                    );
                  },
                ),
                
                const SizedBox(height: 32),
                
                // Charts Section Header
                Text(
                  'Overview',
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                
                const SizedBox(height: 16),
                
                // Asset Allocation Chart
                _buildAssetAllocationCard(context, ref, currency),
                
                const SizedBox(height: 24),
              ]),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _exportPdf(
      BuildContext context, WidgetRef ref, String currency) async {
    final accounts = ref.read(accountsNotifierProvider);
    final obligations = ref.read(obligationsNotifierProvider);
    final investments = ref.read(investmentsNotifierProvider);

    await PdfSummaryService.generateAndShare(
      context: context,
      accounts: accounts,
      obligations: obligations,
      investments: investments,
      currency: currency,
    );
  }

  Widget _buildAssetAllocationCard(BuildContext context, WidgetRef ref, String currency) {
    final theme = Theme.of(context);
    final accountsAsync = ref.watch(accountsProvider);
    
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: theme.colorScheme.outlineVariant.withOpacity(0.5),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Asset Allocation',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 24),
            accountsAsync.when(
              data: (accounts) {
                if (accounts.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(32),
                      child: Text(
                        'No accounts yet',
                        style: theme.textTheme.bodyLarge?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  );
                }
                
                final accountsByType = <String, double>{};
                for (final account in accounts) {
                  final type = account.type.displayName;
                  accountsByType[type] = (accountsByType[type] ?? 0) + account.currentBalance;
                }
                
                return Column(
                  children: accountsByType.entries.map((entry) {
                    final percentage = (entry.value / ref.read(netWorthProvider) * 100);
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                entry.key,
                                style: theme.textTheme.titleMedium,
                              ),
                              Text(
                                '${formatCurrency(entry.value, currency: currency)} (${percentage.toStringAsFixed(1)}%)',
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          LinearProgressIndicator(
                            value: percentage / 100,
                            minHeight: 8,
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, stack) => Center(
                child: Text('Error: $error'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
