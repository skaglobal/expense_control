import 'package:flutter/material.dart';
import 'package:personal_finance_tower/core/providers/metrics_providers.dart';

class HealthIndicator extends StatelessWidget {
  final FinancialHealth health;

  const HealthIndicator({
    super.key,
    required this.health,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    Color color;
    IconData icon;
    String label;
    String description;
    
    switch (health) {
      case FinancialHealth.safe:
        color = Colors.green.shade600;
        icon = Icons.check_circle;
        label = 'SAFE';
        description = 'Your finances are in good shape';
        break;
      case FinancialHealth.watch:
        color = Colors.amber.shade700;
        icon = Icons.warning;
        label = 'WATCH';
        description = 'Monitor your spending carefully';
        break;
      case FinancialHealth.tight:
        color = Colors.red.shade600;
        icon = Icons.error;
        label = 'TIGHT';
        description = 'Immediate attention needed';
        break;
    }
    
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: color.withOpacity(0.3),
          width: 2,
        ),
      ),
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              color.withOpacity(0.1),
              color.withOpacity(0.05),
            ],
          ),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              color: color,
              size: 48,
            ),
            const SizedBox(width: 20),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Financial Health',
                    style: theme.textTheme.titleSmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    label,
                    style: theme.textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: color,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    description,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
