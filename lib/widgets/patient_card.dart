import 'package:flutter/material.dart';

class PatientCard extends StatelessWidget {
  final String name;
  final String hr;
  final String spo2;
  final String status;

  const PatientCard({
    super.key,
    required this.name,
    required this.hr,
    required this.spo2,
    required this.status,
  });

  @override
  Widget build(BuildContext context) {
    final isWarning = status == 'Warning';

    return Card(
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: isWarning ? Colors.orange : Colors.green,
          child: const Icon(Icons.person, color: Colors.white),
        ),
        title: Text(name, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text('HR: $hr BPM | SpO2: $spo2'),
        trailing: Text(
          status,
          style: TextStyle(
            color: isWarning ? Colors.orange : Colors.green,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}