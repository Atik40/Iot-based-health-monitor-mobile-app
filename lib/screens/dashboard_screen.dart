import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';

import '../widgets/vital_card.dart';
import '../services/ai_prediction_service.dart';
import '../services/emergency_sos_service.dart';

import 'live_vitals_screen.dart';
import 'alerts_screen.dart';
import 'doctor_panel_screen.dart';
import 'patient_list_screen.dart';
import 'report_screen.dart';
import '../services/theme_service.dart';



class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int index = 0;

  final screens = const [
  HomeDashboard(),
  LiveVitalsScreen(),
  AlertsScreen(),
  DoctorPanelScreen(),
  ReportScreen(),
];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: screens[index],
      bottomNavigationBar: NavigationBar(
        selectedIndex: index,
        onDestinationSelected: (value) {
          setState(() => index = value);
        },
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home), label: 'Home'),
          NavigationDestination(
            icon: Icon(Icons.monitor_heart),
            label: 'Vitals',
          ),
          NavigationDestination(
            icon: Icon(Icons.notifications),
            label: 'Alerts',
          ),
          NavigationDestination(
  icon: Icon(Icons.medical_services),
  label: 'Doctor',
),
          NavigationDestination(
            icon: Icon(Icons.picture_as_pdf),
            label: 'Reports',
          ),
        ],
      ),
    );
  }
}

class HomeDashboard extends StatelessWidget {
  const HomeDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    final databaseRef = FirebaseDatabase.instance.ref('patients/patient1');

    return SafeArea(
      child: StreamBuilder<DatabaseEvent>(
        stream: databaseRef.onValue,
        builder: (context, snapshot) {
          int heartRate = 0;
          int spo2 = 0;
          double temperature = 0.0;
          String ecgStatus = 'Loading';

          if (snapshot.hasData && snapshot.data!.snapshot.value != null) {
            final data = Map<String, dynamic>.from(
              snapshot.data!.snapshot.value as Map,
            );

            heartRate = data['heartRate'] ?? 0;
            spo2 = data['spo2'] ?? 0;
            temperature = (data['temperature'] ?? 0).toDouble();
            ecgStatus = data['ecgStatus'] ?? 'Stable';
          }

          final isCritical = heartRate > 100 || spo2 < 92 || temperature > 100;

          final aiResult = AiPredictionService.predict(
            heartRate: heartRate,
            spo2: spo2,
            temperature: temperature,
          );

          final riskScore = aiResult['riskScore'];
          final riskLevel = aiResult['riskLevel'];
          final prediction = aiResult['prediction'];
          final recommendation = aiResult['recommendation'];

          final riskColor = riskLevel == 'CRITICAL'
              ? Colors.red
              : riskLevel == 'WARNING'
              ? Colors.orange
              : Colors.green;

          return Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
  mainAxisAlignment: MainAxisAlignment.spaceBetween,
  children: [
    const Text(
      'Assalamu Alaikum',
      style: TextStyle(
        fontSize: 26,
        fontWeight: FontWeight.bold,
      ),
    ),
    IconButton(
      onPressed: () {
        ThemeService.toggleTheme();
      },
      icon: const Icon(Icons.dark_mode),
    ),
  ],
),

                const SizedBox(height: 4),

                const Text(
                  'Patient: AR Atik',
                  style: TextStyle(color: Colors.grey, fontSize: 16),
                ),

                const SizedBox(height: 24),

                Expanded(
                  child: GridView.count(
                    crossAxisCount: 2,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                    children: [
                      VitalCard(
                        title: 'Heart Rate',
                        value: '$heartRate BPM',
                        status: heartRate > 100 ? 'High' : 'Normal',
                        icon: Icons.favorite,
                        color: Colors.red,
                      ),

                      VitalCard(
                        title: 'SpO2',
                        value: '$spo2%',
                        status: spo2 < 92 ? 'Low' : 'Safe',
                        icon: Icons.air,
                        color: Colors.blue,
                      ),

                      VitalCard(
                        title: 'Temperature',
                        value: '${temperature.toStringAsFixed(1)}°F',
                        status: temperature > 100 ? 'Fever' : 'Normal',
                        icon: Icons.thermostat,
                        color: Colors.orange,
                      ),

                      VitalCard(
                        title: 'ECG',
                        value: ecgStatus,
                        status: 'No Risk',
                        icon: Icons.show_chart,
                        color: Colors.green,
                      ),
                    ],
                  ),
                ),

                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(8),
                  margin: const EdgeInsets.only(bottom: 8),
                  decoration: BoxDecoration(
                    color: riskColor.withOpacity(0.10),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: riskColor.withOpacity(0.35)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.psychology, color: riskColor),

                          const SizedBox(width: 10),

                          Text(
                            'AI Health Prediction',
                            style: TextStyle(
                              color: riskColor,
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 10),

                      Text(
                        'Risk Level: $riskLevel',
                        style: const TextStyle(
                          fontSize: 8,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 6),

                      Text('Health Score: $riskScore / 100'),

                      const SizedBox(height: 6),

                      Text('Prediction: $prediction'),

                      const SizedBox(height: 6),

                      Text('Recommendation: $recommendation'),
                    ],
                  ),
                ),

                

                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                      foregroundColor: Colors.white,
                    ),
                    
                    onPressed: () async {
  try {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Getting GPS location...'),
      ),
    );

    final sosData = await EmergencySosService.sendEmergencyAlert(
      heartRate: heartRate,
      spo2: spo2,
      temperature: temperature,
      riskLevel: riskLevel,
    );

    if (!context.mounted) return;

    showDialog(
      context: context,
      builder: (_) {
        return AlertDialog(
          title: const Text('Emergency SOS Sent'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Patient: ${sosData['patientName']}'),
              Text('Risk Level: ${sosData['riskLevel']}'),
              Text('Heart Rate: ${sosData['heartRate']} BPM'),
              Text('SpO2: ${sosData['spo2']}%'),
              Text('Temperature: ${sosData['temperature']}°F'),
              const SizedBox(height: 12),
              const Text(
                'Location saved to Firebase.',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                EmergencySosService.openMap(
                  sosData['mapsLink'],
                );
              },
              child: const Text('Open Map'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text('OK'),
            ),
          ],
        );
      },
    );
  } catch (e) {
    if (!context.mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('SOS failed: $e'),
        backgroundColor: Colors.red,
      ),
    );
  }
},
                    icon: const Icon(Icons.emergency),
                    label: const Text('Emergency SOS'),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
