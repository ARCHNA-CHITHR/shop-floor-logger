import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/production_provider.dart';

class SummarySect extends StatelessWidget {
  const SummarySect({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<ProductionProvider>(
      builder: (context, provider, child) {
        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.blue.shade50,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Column(
            children: [
              _buildSummaryRow(
                icon: Icons.timer,
                label: 'Total Running Time',
                value: provider.formattedTime,
              ),
              const Divider(height: 24),
              _buildSummaryRow(
                icon: Icons.inventory,
                label: 'Total Units Completed',
                value: '${provider.unitsCompleted}',
              ),
              if (provider.selectedJobCard != null) ...[
                const Divider(height: 24),
                _buildSummaryRow(
                  icon: Icons.analytics,
                  label: 'Progress',
                  value:
                      '${(provider.unitsCompleted / provider.selectedJobCard!.targetQty * 100).toStringAsFixed(1)}%',
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  Widget _buildSummaryRow({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Row(
      children: [
        Icon(icon, size: 32, color: Colors.blue),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(fontSize: 14, color: Colors.grey),
              ),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}