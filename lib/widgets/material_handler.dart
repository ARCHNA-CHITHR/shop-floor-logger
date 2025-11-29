import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/production_provider.dart';

class MaterialHandler extends StatelessWidget {
  const MaterialHandler({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<ProductionProvider>(
      builder: (context, provider, child) {
        if (provider.selectedJobCard == null) {
          return const SizedBox.shrink();
        }

        switch (provider.materialStatus) {
          case MaterialStatus.notRequested:
            return ElevatedButton.icon(
              onPressed: provider.requestMaterial,
              icon: const Icon(Icons.inventory_2),
              label: const Text('Request Raw Material'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.all(20),
                textStyle: const TextStyle(fontSize: 18),
                backgroundColor: Colors.orange,
                foregroundColor: Colors.white,
              ),
            );

          case MaterialStatus.pending:
            return Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.orange.shade50,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.orange),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.hourglass_empty, color: Colors.orange),
                      SizedBox(width: 8),
                      Text(
                        'Material Requested (Pending Warehouse)',
                        style: TextStyle(fontSize: 16),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                ElevatedButton.icon(
                  onPressed: provider.confirmMaterialReceipt,
                  icon: const Icon(Icons.check_circle),
                  label: const Text('Confirm Material Receipt'),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.all(20),
                    textStyle: const TextStyle(fontSize: 18),
                  ),
                ),
              ],
            );

          case MaterialStatus.onHand:
            return Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.green.shade50,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.green),
              ),
              child: const Row(
                children: [
                  Icon(Icons.check_circle, color: Colors.green),
                  SizedBox(width: 8),
                  Text(
                    'Material On-Hand ✓',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.green,
                    ),
                  ),
                ],
              ),
            );
        }
      },
    );
  }
}