import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/job_card.dart';
import '../services/mock_data_service.dart';
import '../providers/production_provider.dart';

class JobCardSelector extends StatelessWidget {
  const JobCardSelector({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<ProductionProvider>(
      builder: (context, provider, child) {
        if (provider.selectedJobCard != null) {
          final job = provider.selectedJobCard!;
          return Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.green.shade50,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.green),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Selected Job Card:',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Text('ID: ${job.id}', style: const TextStyle(fontSize: 16)),
                Text('Product: ${job.productName}',
                    style: const TextStyle(fontSize: 16)),
                Text('Target: ${job.targetQty} units',
                    style: const TextStyle(fontSize: 16)),
              ],
            ),
          );
        }

        return ElevatedButton.icon(
          onPressed: () => _showJobCardSelection(context),
          icon: const Icon(Icons.work),
          label: const Text('Select Job Card'),
          style: ElevatedButton.styleFrom(
            padding: const EdgeInsets.all(20),
            textStyle: const TextStyle(fontSize: 18),
          ),
        );
      },
    );
  }

  Future<void> _showJobCardSelection(BuildContext context) async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(child: CircularProgressIndicator()),
    );

    final jobCards = await MockDataService.fetchJobCards();
    
    if (!context.mounted) return;
    Navigator.pop(context);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Select Job Card'),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView.builder(
            shrinkWrap: true,
            itemCount: jobCards.length,
            itemBuilder: (context, index) {
              final job = jobCards[index];
              return Card(
                child: ListTile(
                  title: Text(job.productName),
                  subtitle: Text('${job.id} - Target: ${job.targetQty} units'),
                  onTap: () {
                    context.read<ProductionProvider>().selectJobCard(job);
                    Navigator.pop(context);
                  },
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
