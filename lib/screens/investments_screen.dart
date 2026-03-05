import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:personal_finance_tower/core/models/investment.dart';
import 'package:personal_finance_tower/core/providers/providers.dart';
import 'package:personal_finance_tower/core/providers/metrics_providers.dart';
import 'package:personal_finance_tower/widgets/metric_card.dart';

class InvestmentsScreen extends ConsumerWidget {
  const InvestmentsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final investmentsAsync = ref.watch(investmentsProvider);
    final userProfileAsync = ref.watch(userProfileProvider);
    final totalValue = ref.watch(totalInvestmentValueProvider);
    
    final currency = userProfileAsync.value?.baseCurrency ?? 'USD';

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          const SliverAppBar.large(
            title: Text('Investments'),
            floating: false,
            pinned: true,
          ),
          SliverPadding(
            padding: const EdgeInsets.all(24),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                // Total Value Card
                Card(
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
                          'Total Investment Value',
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          formatCurrency(totalValue, currency: currency),
                          style: theme.textTheme.displaySmall?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: Colors.green.shade700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),
              ]),
            ),
          ),
          investmentsAsync.when(
            data: (investments) {
              if (investments.isEmpty) {
                return SliverFillRemaining(
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.trending_up_outlined,
                          size: 64,
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'No investments yet',
                          style: theme.textTheme.titleLarge?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Add investments to track performance',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }
              
              return SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final investment = investments[index];
                      return _InvestmentCard(investment: investment);
                    },
                    childCount: investments.length,
                  ),
                ),
              );
            },
            loading: () => const SliverFillRemaining(
              child: Center(child: CircularProgressIndicator()),
            ),
            error: (error, stack) => SliverFillRemaining(
              child: Center(child: Text('Error: $error')),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showInvestmentDialog(context, ref),
        icon: const Icon(Icons.add),
        label: const Text('Add Investment'),
      ),
    );
  }

  void _showInvestmentDialog(BuildContext context, WidgetRef ref, [Investment? investment]) {
    showDialog(
      context: context,
      builder: (context) => _InvestmentDialog(investment: investment),
    );
  }
}

class _InvestmentCard extends ConsumerWidget {
  final Investment investment;

  const _InvestmentCard({required this.investment});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final isGain = investment.gainLoss >= 0;

    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: theme.colorScheme.outlineVariant.withOpacity(0.5),
        ),
      ),
      child: InkWell(
        onTap: () => _showInvestmentDialog(context, ref, investment),
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          investment.name,
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          investment.symbol,
                          style: theme.textTheme.titleSmall?.copyWith(
                            color: theme.colorScheme.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.edit_outlined),
                    onPressed: () => _showInvestmentDialog(context, ref, investment),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Divider(color: theme.colorScheme.outlineVariant),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: _InvestmentMetric(
                      label: 'Quantity',
                      value: investment.quantity.toStringAsFixed(2),
                    ),
                  ),
                  Expanded(
                    child: _InvestmentMetric(
                      label: 'Current Price',
                      value: formatCurrency(
                        investment.currentPrice,
                        currency: investment.currency,
                      ),
                    ),
                  ),
                  Expanded(
                    child: _InvestmentMetric(
                      label: 'Avg. Cost',
                      value: formatCurrency(
                        investment.averageCost,
                        currency: investment.currency,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: _InvestmentMetric(
                      label: 'Market Value',
                      value: formatCurrency(
                        investment.marketValue,
                        currency: investment.currency,
                      ),
                      valueStyle: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: theme.colorScheme.primary,
                      ),
                    ),
                  ),
                  Expanded(
                    child: _InvestmentMetric(
                      label: 'Gain/Loss',
                      value: '${isGain ? '+' : ''}${formatCurrency(
                        investment.gainLoss,
                        currency: investment.currency,
                      )}',
                      valueStyle: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: isGain ? Colors.green.shade700 : Colors.red.shade700,
                      ),
                    ),
                  ),
                  Expanded(
                    child: _InvestmentMetric(
                      label: 'Return',
                      value: '${isGain ? '+' : ''}${investment.gainLossPercentage.toStringAsFixed(2)}%',
                      valueStyle: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: isGain ? Colors.green.shade700 : Colors.red.shade700,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showInvestmentDialog(BuildContext context, WidgetRef ref, Investment? investment) {
    showDialog(
      context: context,
      builder: (context) => _InvestmentDialog(investment: investment),
    );
  }
}

class _InvestmentMetric extends StatelessWidget {
  final String label;
  final String value;
  final TextStyle? valueStyle;

  const _InvestmentMetric({
    required this.label,
    required this.value,
    this.valueStyle,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: valueStyle ?? theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _InvestmentDialog extends ConsumerStatefulWidget {
  final Investment? investment;

  const _InvestmentDialog({this.investment});

  @override
  ConsumerState<_InvestmentDialog> createState() => _InvestmentDialogState();
}

class _InvestmentDialogState extends ConsumerState<_InvestmentDialog> {
  late TextEditingController _nameController;
  late TextEditingController _symbolController;
  late TextEditingController _quantityController;
  late TextEditingController _avgCostController;
  late TextEditingController _currentPriceController;
  late String _selectedCurrency;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.investment?.name ?? '');
    _symbolController = TextEditingController(text: widget.investment?.symbol ?? '');
    _quantityController = TextEditingController(
      text: widget.investment?.quantity.toString() ?? '0',
    );
    _avgCostController = TextEditingController(
      text: widget.investment?.averageCost.toString() ?? '0',
    );
    _currentPriceController = TextEditingController(
      text: widget.investment?.currentPrice.toString() ?? '0',
    );
    _selectedCurrency = widget.investment?.currency ?? 'USD';
  }

  @override
  void dispose() {
    _nameController.dispose();
    _symbolController.dispose();
    _quantityController.dispose();
    _avgCostController.dispose();
    _currentPriceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isEditing = widget.investment != null;

    return AlertDialog(
      title: Text(isEditing ? 'Edit Investment' : 'Add Investment'),
      content: SingleChildScrollView(
        child: SizedBox(
          width: 500,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Name',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _symbolController,
                decoration: const InputDecoration(
                  labelText: 'Symbol',
                  border: OutlineInputBorder(),
                  hintText: 'e.g., AAPL, GOOGL',
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _quantityController,
                      decoration: const InputDecoration(
                        labelText: 'Quantity',
                        border: OutlineInputBorder(),
                      ),
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*')),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      initialValue: _selectedCurrency,
                      decoration: const InputDecoration(
                        labelText: 'Currency',
                        border: OutlineInputBorder(),
                      ),
                      items: ['USD', 'EUR', 'GBP', 'INR', 'JPY'].map((currency) {
                        return DropdownMenuItem(
                          value: currency,
                          child: Text(currency),
                        );
                      }).toList(),
                      onChanged: (value) {
                        if (value != null) {
                          setState(() => _selectedCurrency = value);
                        }
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _avgCostController,
                decoration: const InputDecoration(
                  labelText: 'Average Cost',
                  border: OutlineInputBorder(),
                ),
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*')),
                ],
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _currentPriceController,
                decoration: const InputDecoration(
                  labelText: 'Current Price',
                  border: OutlineInputBorder(),
                ),
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*')),
                ],
              ),
            ],
          ),
        ),
      ),
      actions: [
        if (isEditing)
          TextButton(
            onPressed: () => _deleteInvestment(context),
            style: TextButton.styleFrom(
              foregroundColor: theme.colorScheme.error,
            ),
            child: const Text('Delete'),
          ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _saveInvestment,
          child: Text(isEditing ? 'Update' : 'Add'),
        ),
      ],
    );
  }

  Future<void> _saveInvestment() async {
    if (_nameController.text.isEmpty || _symbolController.text.isEmpty) {
      return;
    }

    final quantity = double.tryParse(_quantityController.text) ?? 0.0;
    final avgCost = double.tryParse(_avgCostController.text) ?? 0.0;
    final currentPrice = double.tryParse(_currentPriceController.text) ?? 0.0;

    final investment = Investment(
      id: widget.investment?.id ?? '',
      name: _nameController.text,
      symbol: _symbolController.text,
      quantity: quantity,
      averageCost: avgCost,
      currency: _selectedCurrency,
      currentPrice: currentPrice,
      updatedAt: DateTime.now(),
    );

    final notifier = ref.read(investmentsNotifierProvider.notifier);
    if (widget.investment == null) {
      notifier.add(investment);
    } else {
      notifier.update(investment);
    }

    if (mounted) {
      Navigator.of(context).pop();
    }
  }

  Future<void> _deleteInvestment(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Investment'),
        content: const Text('Are you sure you want to delete this investment?'),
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
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true && widget.investment != null) {
      ref.read(investmentsNotifierProvider.notifier).delete(widget.investment!.id);
      if (mounted) {
        Navigator.of(context).pop();
      }
    }
  }
}
