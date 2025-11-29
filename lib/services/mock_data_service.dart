import 'dart:async';
import '../models/job_card.dart';
import '../models/machine.dart';

class MockDataService {
  
  static Future<List<JobCard>> fetchJobCards() async {
    await Future.delayed(const Duration(seconds: 1));
    
    final mockData = [
      {
        "id": "JC-101",
        "productName": "Steel Bracket A4",
        "targetQty": 500
      },
      {
        "id": "JC-102",
        "productName": "Aluminum Housing Box",
        "targetQty": 120
      },
      {
        "id": "JC-103",
        "productName": "Plastic Injection Mold #5",
        "targetQty": 1000
      }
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