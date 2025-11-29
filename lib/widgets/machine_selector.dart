import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/machine.dart';
import '../services/mock_data_service.dart';
import '../providers/production_provider.dart';

class MachineSelector extends StatelessWidget {
  const MachineSelector({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<ProductionProvider>(
      builder: (context, provider, child) {
        if (provider.materialStatus != MaterialStatus.onHand) {
          return const SizedBox.shrink();
        }

        if (provider.selectedMachine != null) {
          final machine = provider.selectedMachine!;
          return Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.blue.shade50,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.blue),
            ),
            child: Row(
              children: [
                const Icon(Icons.precision_manufacturing, color: Colors.blue),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Machine: ${machine.name}',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          );
        }

        return ElevatedButton.icon(
          onPressed: () => _showMachineSelection(context),
          icon: const Icon(Icons.precision_manufacturing),
          label: const Text('Select Machine'),
          style: ElevatedButton.styleFrom(
            padding: const EdgeInsets.all(20),
            textStyle: const TextStyle(fontSize: 18),
          ),
        );
      },
    );
  }

  Future<void> _showMachineSelection(BuildContext context) async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(child: CircularProgressIndicator()),
    );

    final machines = await MockDataService.fetchMachines();
    
    if (!context.mounted) return;
    Navigator.pop(context);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Select Machine'),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView.builder(
            shrinkWrap: true,
            itemCount: machines.length,
            itemBuilder: (context, index) {
              final machine = machines[index];
              return Card(
                child: ListTile(
                  leading: const Icon(Icons.precision_manufacturing),
                  title: Text(machine.name),
                  subtitle: Text(machine.id),
                  onTap: () {
                    context.read<ProductionProvider>().selectMachine(machine);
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