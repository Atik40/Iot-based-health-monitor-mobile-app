import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';

import '../services/pdf_service.dart';
import '../services/ai_prediction_service.dart';

class ReportScreen extends StatefulWidget {
  const ReportScreen({super.key});

  @override
  State<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends State<ReportScreen> {
  final dbRef = FirebaseDatabase.instance.ref('patients/patient1');

  bool isLoading = false;

  Future<void> generatePdf() async {
    setState(() {
      isLoading = true;
    });

    try {
      final snapshot = await dbRef.get();

      if (!snapshot.exists || snapshot.value == null) {
        throw Exception('No patient data found');
      }

      final data = Map<String, dynamic>.from(snapshot.value as Map);

      final name = data['name'] ?? 'Unknown Patient';
      final age = data['age'].toString();
      final phone = data['phone'] ?? 'N/A';
      final heartRate = data['heartRate'] ?? 0;
      final spo2 = data['spo2'] ?? 0;
      final temperature = (data['temperature'] ?? 0).toDouble();

      final aiResult = AiPredictionService.predict(
        heartRate: heartRate,
        spo2: spo2,
        temperature: temperature,
      );

      await PdfService.generateHealthReport(
        patientName: name,
        age: age,
        phone: phone,
        heartRate: heartRate,
        spo2: spo2,
        temperature: temperature,
        riskLevel: aiResult['riskLevel'],
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('PDF failed: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }

    if (!mounted) return;

    setState(() {
      isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'PDF Health Reports',
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 10),

            const Text(
              'Generate real patient health report from Firebase live data.',
              style: TextStyle(color: Colors.grey),
            ),

            const SizedBox(height: 24),

            StreamBuilder<DatabaseEvent>(
              stream: dbRef.onValue,
              builder: (context, snapshot) {
                if (!snapshot.hasData ||
                    snapshot.data!.snapshot.value == null) {
                  return const Text('No patient data found');
                }

                final data = Map<String, dynamic>.from(
                  snapshot.data!.snapshot.value as Map,
                );

                return Card(
                  child: ListTile(
                    leading: const CircleAvatar(
                      child: Icon(Icons.person),
                    ),
                    title: Text(data['name'] ?? 'Unknown Patient'),
                    subtitle: Text(
                      'HR: ${data['heartRate']} BPM | SpO2: ${data['spo2']}%',
                    ),
                  ),
                );
              },
            ),

            const SizedBox(height: 24),

            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton.icon(
                onPressed: isLoading ? null : generatePdf,
                icon: const Icon(Icons.picture_as_pdf),
                label: Text(
                  isLoading ? 'Generating...' : 'Generate PDF Report',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}