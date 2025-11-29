import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => ProductionProvider(),
      child: MaterialApp(
        title: 'Shop Floor Logger',
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
          useMaterial3: true,
        ),
        home: const DailyLogScreen(),
      ),
    );
  }
}



class JobCard {
  final String id;
  final String productName;
  final int targetQty;

  JobCard({
    required this.id,
    required this.productName,
    required this.targetQty,
  });

  factory JobCard.fromJson(Map<String, dynamic> json) {
    return JobCard(
      id: json['id'],
      productName: json['productName'],
      targetQty: json['targetQty'],
    );
  }
}

class Machine {
  final String id;
  final String name;

  Machine({
    required this.id,
    required this.name,
  });

  factory Machine.fromJson(Map<String, dynamic> json) {
    return Machine(
      id: json['id'],
      name: json['name'],
    );
  }
}



class MockDataService {
  static Future<List<JobCard>> fetchJobCards() async {
    await Future.delayed(const Duration(seconds: 1));
    
    final mockData = [
      {"id": "JC-101", "productName": "Steel Bracket A4", "targetQty": 500},
      {"id": "JC-102", "productName": "Aluminum Housing Box", "targetQty": 120},
      {"id": "JC-103", "productName": "Plastic Injection Mold #5", "targetQty": 1000}
    ];
    
    return mockData.map((json) => JobCard.fromJson(json)).toList();
  }

  static Future<List<Machine>> fetchMachines() async {
    await Future.delayed(const Duration(milliseconds: 500));
    
    final mockData = [
      {"id": "M-01", "name": "CNC Lathe Alpha"},
      {"id": "M-02", "name": "Hydraulic Press 50T"},
      {"id": "M-03", "name": "Assembly Station B"}
    ];
    
    return mockData.map((json) => Machine.fromJson(json)).toList();
  }
}



enum MaterialStatus { notRequested, pending, onHand }
enum MachineStatus { stopped, running }

class ProductionProvider extends ChangeNotifier {
  JobCard? _selectedJobCard;
  MaterialStatus _materialStatus = MaterialStatus.notRequested;
  Machine? _selectedMachine;
  MachineStatus _machineStatus = MachineStatus.stopped;
  int _unitsCompleted = 0;
  int _elapsedSeconds = 0;
  Timer? _timer;

  
  JobCard? get selectedJobCard => _selectedJobCard;
  MaterialStatus get materialStatus => _materialStatus;
  Machine? get selectedMachine => _selectedMachine;
  MachineStatus get machineStatus => _machineStatus;
  int get unitsCompleted => _unitsCompleted;
  int get elapsedSeconds => _elapsedSeconds;
  
  bool get isPhase1Complete =>
      _selectedJobCard != null &&
      _materialStatus == MaterialStatus.onHand &&
      _selectedMachine != null;

  String get formattedTime {
    final hours = (_elapsedSeconds ~/ 3600).toString().padLeft(2, '0');
    final minutes = ((_elapsedSeconds % 3600) ~/ 60).toString().padLeft(2, '0');
    final seconds = (_elapsedSeconds % 60).toString().padLeft(2, '0');
    return '$hours:$minutes:$seconds';
  }

  void selectJobCard(JobCard jobCard) {
    _selectedJobCard = jobCard;
    notifyListeners();
  }

  void requestMaterial() {
    if (_materialStatus == MaterialStatus.notRequested) {
      _materialStatus = MaterialStatus.pending;
      notifyListeners();
    }
  }

  void confirmMaterialReceipt() {
    if (_materialStatus == MaterialStatus.pending) {
      _materialStatus = MaterialStatus.onHand;
      notifyListeners();
    }
  }

  void selectMachine(Machine machine) {
    _selectedMachine = machine;
    notifyListeners();
  }

  void startMachine() {
    if (!isPhase1Complete) return;
    
    _machineStatus = MachineStatus.running;
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      _elapsedSeconds++;
      notifyListeners();
    });
    notifyListeners();
  }

  void stopMachine() {
    _machineStatus = MachineStatus.stopped;
    _timer?.cancel();
    notifyListeners();
  }

  void incrementUnits() {
    if (_machineStatus == MachineStatus.running) {
      _unitsCompleted++;
      notifyListeners();
    }
  }

  void reset() {
    _selectedJobCard = null;
    _materialStatus = MaterialStatus.notRequested;
    _selectedMachine = null;
    _machineStatus = MachineStatus.stopped;
    _unitsCompleted = 0;
    _elapsedSeconds = 0;
    _timer?.cancel();
    notifyListeners();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}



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
            onPressed: () => context.read<ProductionProvider>().reset(),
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
                        style: TextStyle(fontSize: 16, color: Colors.grey, fontStyle: FontStyle.italic),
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
              child: const SummarySection(),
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
            Text(title, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const Divider(),
            child,
          ],
        ),
      ),
    );
  }
}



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
                const Text('Selected Job Card:', style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Text('ID: ${job.id}', style: const TextStyle(fontSize: 16)),
                Text('Product: ${job.productName}', style: const TextStyle(fontSize: 16)),
                Text('Target: ${job.targetQty} units', style: const TextStyle(fontSize: 16)),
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

class MaterialHandler extends StatelessWidget {
  const MaterialHandler({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<ProductionProvider>(
      builder: (context, provider, child) {
        if (provider.selectedJobCard == null) return const SizedBox.shrink();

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
                      Text('Material Requested (Pending Warehouse)', style: TextStyle(fontSize: 16)),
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
                  Text('Material On-Hand ✓', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.green)),
                ],
              ),
            );
        }
      },
    );
  }
}

class MachineSelector extends StatelessWidget {
  const MachineSelector({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<ProductionProvider>(
      builder: (context, provider, child) {
        if (provider.materialStatus != MaterialStatus.onHand) return const SizedBox.shrink();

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
                Expanded(child: Text('Machine: ${machine.name}', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold))),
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

class MachineControls extends StatelessWidget {
  const MachineControls({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<ProductionProvider>(
      builder: (context, provider, child) {
        final isRunning = provider.machineStatus == MachineStatus.running;

        return Column(
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: isRunning ? Colors.green.shade50 : Colors.red.shade50,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: isRunning ? Colors.green : Colors.red, width: 2),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(isRunning ? Icons.play_circle : Icons.stop_circle, color: isRunning ? Colors.green : Colors.red, size: 32),
                  const SizedBox(width: 12),
                  Text(isRunning ? 'RUNNING' : 'STOPPED', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: isRunning ? Colors.green : Colors.red)),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Text(provider.formattedTime, style: const TextStyle(fontSize: 48, fontWeight: FontWeight.bold, fontFamily: 'monospace')),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 80,
              child: ElevatedButton(
                onPressed: isRunning ? provider.stopMachine : provider.startMachine,
                style: ElevatedButton.styleFrom(
                  backgroundColor: isRunning ? Colors.red : Colors.green,
                  foregroundColor: Colors.white,
                  textStyle: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                ),
                child: Text(isRunning ? 'STOP MACHINE' : 'START MACHINE'),
              ),
            ),
            const SizedBox(height: 24),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: Colors.grey.shade100, borderRadius: BorderRadius.circular(8)),
              child: Column(
                children: [
                  const Text('Units Completed', style: TextStyle(fontSize: 18)),
                  const SizedBox(height: 8),
                  Text('${provider.unitsCompleted}', style: const TextStyle(fontSize: 48, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    height: 60,
                    child: ElevatedButton(
                      onPressed: isRunning ? provider.incrementUnits : null,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue,
                        foregroundColor: Colors.white,
                        disabledBackgroundColor: Colors.grey,
                        textStyle: const TextStyle(fontSize: 32),
                      ),
                      child: const Text('+ ADD UNIT'),
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class SummarySection extends StatelessWidget {
  const SummarySection({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<ProductionProvider>(
      builder: (context, provider, child) {
        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(color: Colors.blue.shade50, borderRadius: BorderRadius.circular(8)),
          child: Column(
            children: [
              _buildSummaryRow(icon: Icons.timer, label: 'Total Running Time', value: provider.formattedTime),
              const Divider(height: 24),
              _buildSummaryRow(icon: Icons.inventory, label: 'Total Units Completed', value: '${provider.unitsCompleted}'),
              if (provider.selectedJobCard != null) ...[
                const Divider(height: 24),
                _buildSummaryRow(
                  icon: Icons.analytics,
                  label: 'Progress',
                  value: '${(provider.unitsCompleted / provider.selectedJobCard!.targetQty * 100).toStringAsFixed(1)}%',
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  Widget _buildSummaryRow({required IconData icon, required String label, required String value}) {
    return Row(
      children: [
        Icon(icon, size: 32, color: Colors.blue),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: const TextStyle(fontSize: 14, color: Colors.grey)),
              Text(value, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            ],
          ),
        ),
      ],
    );
  }
}