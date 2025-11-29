import 'dart:async';
import 'package:flutter/material.dart';
import '../models/job_card.dart';
import '../models/machine.dart';

enum MaterialStatus {
  notRequested,
  pending,
  onHand,
}

enum MachineStatus {
  stopped,
  running,
}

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