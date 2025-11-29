import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/production_provider.dart';
import '../widgets/job_card_selector.dart';
import '../widgets/material_handler.dart';
import '../widgets/machine_selector.dart';
import '../widgets/machine_controls.dart';
import '../widgets/summary_section.dart';

class DailyLogScreen extends StatelessWidget {
  const DailyLogScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Daily Log Desk'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              context.read<ProductionProvider>().reset();
            },
            tooltip: 'Reset',
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            
            _buildSectionCard(
              title: 'Phase 1: Setup',
              child: Column(
                children: const [
                  JobCardSelector(),
                  SizedBox(height: 16),
                  MaterialHandler(),
                  SizedBox(height: 16),
                  MachineSelector(),
                ],
              ),
            ),
            
            const SizedBox(height: 24),
            
    
            Consumer<ProductionProvider>(
              builder: (context, provider, child) {
                if (!provider.isPhase1Complete) {
                  return _buildSectionCard(
                    title: 'Phase 2: Production',
                    child: const Padding(
                      padding: EdgeInsets.all(16),
                      child: Text(
                        'Complete Phase 1 setup to begin production',
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.grey,
                          fontStyle: FontStyle.italic,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  );
                }
                
                return _buildSectionCard(
                  title: 'Phase 2: Production',
                  child: const MachineControls(),
                );
              },
            ),
            
            const SizedBox(height: 24),
            
            
            _buildSectionCard(
              title: 'Phase 3: Summary',
              child: const SummarySect(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionCard({required String title, required Widget child}) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const Divider(),
            child,
          ],
        ),
      ),
    );
  }
}
