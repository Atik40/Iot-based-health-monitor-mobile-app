import 'package:flutter/material.dart';
import '../widgets/patient_card.dart';

class PatientListScreen extends StatelessWidget {
  const PatientListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const SafeArea(
      child: Padding(
        padding: EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Patients',
                style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold)),
            SizedBox(height: 20),
            PatientCard(name: 'Rahim Ahmed', hr: '78', spo2: '97%', status: 'Normal'),
            PatientCard(name: 'Karim Ali', hr: '110', spo2: '91%', status: 'Warning'),
            PatientCard(name: 'Fatema Begum', hr: '72', spo2: '98%', status: 'Normal'),
          ],
        ),
      ),
    );
  }
}