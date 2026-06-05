import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';

class AlertsScreen extends StatelessWidget {
  const AlertsScreen({super.key});

  String getAlertTitle(int hr, int spo2, double temp) {
    if (spo2 < 90) return 'Critical Oxygen Level';
    if (hr > 110) return 'High Heart Rate Detected';
    if (temp > 101) return 'High Fever Detected';
    if (spo2 < 94) return 'Low SpO2 Warning';
    if (hr > 100) return 'Heart Rate Warning';
    if (temp > 99.5) return 'Temperature Warning';
    return 'Vitals Normal';
  }

  String getSeverity(int hr, int spo2, double temp) {
    if (hr > 110 || spo2 < 90 || temp > 101) return 'Critical';
    if (hr > 100 || spo2 < 94 || temp > 99.5) return 'Warning';
    return 'Normal';
  }

  Color getSeverityColor(String severity) {
    if (severity == 'Critical') return Colors.red;
    if (severity == 'Warning') return Colors.orange;
    return Colors.green;
  }

  IconData getSeverityIcon(String severity) {
    if (severity == 'Critical') return Icons.dangerous;
    if (severity == 'Warning') return Icons.warning;
    return Icons.check_circle;
  }

  Widget summaryCard({
    required String title,
    required int count,
    required Color color,
    required IconData icon,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: color.withOpacity(0.12),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: color.withOpacity(0.25)),
        ),
        child: Column(
          children: [
            Icon(icon, color: color),
            const SizedBox(height: 8),
            Text(
              '$count',
              style: TextStyle(
                color: color,
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(title, style: const TextStyle(fontSize: 12)),
          ],
        ),
      ),
    );
  }

  Widget alertCard({
    required BuildContext context,
    required String patientName,
    required String title,
    required String severity,
    required int heartRate,
    required int spo2,
    required double temperature,
  }) {
    final color = getSeverityColor(severity);

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.25)),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.all(14),
        leading: CircleAvatar(
          backgroundColor: color,
          child: Icon(
            getSeverityIcon(severity),
            color: Colors.white,
          ),
        ),
        title: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(
          '$patientName\nHR: $heartRate BPM | SpO2: $spo2% | Temp: ${temperature.toStringAsFixed(1)}°F',
        ),
        trailing: Text(
          severity,
          style: TextStyle(
            color: color,
            fontWeight: FontWeight.bold,
          ),
        ),
        onTap: () {
          showDialog(
            context: context,
            builder: (_) => AlertDialog(
              title: Text(title),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Patient: $patientName'),
                  Text('Severity: $severity'),
                  const SizedBox(height: 12),
                  Text('Heart Rate: $heartRate BPM'),
                  Text('SpO2: $spo2%'),
                  Text('Temperature: ${temperature.toStringAsFixed(1)}°F'),
                  const SizedBox(height: 12),
                  Text(
                    severity == 'Critical'
                        ? 'Action: Contact doctor immediately.'
                        : severity == 'Warning'
                            ? 'Action: Monitor patient closely.'
                            : 'Action: Patient is currently stable.',
                    style: TextStyle(
                      color: color,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Close'),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final dbRef = FirebaseDatabase.instance.ref('patients');

    return SafeArea(
      child: StreamBuilder<DatabaseEvent>(
        stream: dbRef.onValue,
        builder: (context, snapshot) {
          final alerts = <Map<String, dynamic>>[];

          if (snapshot.hasData && snapshot.data!.snapshot.value != null) {
            final rawData = Map<String, dynamic>.from(
              snapshot.data!.snapshot.value as Map,
            );

            rawData.forEach((key, value) {
              final data = Map<String, dynamic>.from(value as Map);

              final name = data['name'] ?? 'Unknown Patient';
              final hr = data['heartRate'] ?? 0;
              final spo2 = data['spo2'] ?? 0;
              final temp = (data['temperature'] ?? 0).toDouble();

              final severity = getSeverity(hr, spo2, temp);

              alerts.add({
                'name': name,
                'heartRate': hr,
                'spo2': spo2,
                'temperature': temp,
                'severity': severity,
                'title': getAlertTitle(hr, spo2, temp),
              });
            });
          }

          final critical =
              alerts.where((a) => a['severity'] == 'Critical').length;
          final warning =
              alerts.where((a) => a['severity'] == 'Warning').length;
          final normal = alerts.where((a) => a['severity'] == 'Normal').length;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Smart Alerts',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Realtime patient alert monitoring',
                  style: TextStyle(color: Colors.grey),
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    summaryCard(
                      title: 'Critical',
                      count: critical,
                      color: Colors.red,
                      icon: Icons.dangerous,
                    ),
                    const SizedBox(width: 10),
                    summaryCard(
                      title: 'Warning',
                      count: warning,
                      color: Colors.orange,
                      icon: Icons.warning,
                    ),
                    const SizedBox(width: 10),
                    summaryCard(
                      title: 'Normal',
                      count: normal,
                      color: Colors.green,
                      icon: Icons.check_circle,
                    ),
                  ],
                ),
                const SizedBox(height: 22),
                if (alerts.isEmpty)
                  const Center(
                    child: Padding(
                      padding: EdgeInsets.all(30),
                      child: Text('No alerts found'),
                    ),
                  )
                else
                  ...alerts.map(
                    (alert) => alertCard(
                      context: context,
                      patientName: alert['name'],
                      title: alert['title'],
                      severity: alert['severity'],
                      heartRate: alert['heartRate'],
                      spo2: alert['spo2'],
                      temperature: alert['temperature'],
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