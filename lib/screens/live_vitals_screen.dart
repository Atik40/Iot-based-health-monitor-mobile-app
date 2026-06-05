import 'dart:async';

import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:fl_chart/fl_chart.dart';

class LiveVitalsScreen extends StatefulWidget {
  const LiveVitalsScreen({super.key});

  @override
  State<LiveVitalsScreen> createState() => _LiveVitalsScreenState();
}

class _LiveVitalsScreenState extends State<LiveVitalsScreen> {
  final dbRef = FirebaseDatabase.instance.ref('patients/patient1');

  StreamSubscription<DatabaseEvent>? _vitalsSubscription;

  final List<FlSpot> heartRateData = [];
  final List<FlSpot> spo2Data = [];
  final List<FlSpot> temperatureData = [];

  double time = 0;

  int heartRate = 0;
  int spo2 = 0;
  double temperature = 0;

  @override
  void initState() {
    super.initState();

    _vitalsSubscription = dbRef.onValue.listen((event) {
      if (!mounted) return;
      if (event.snapshot.value == null) return;

      final data = Map<String, dynamic>.from(
        event.snapshot.value as Map,
      );

      if (!mounted) return;

      setState(() {
        heartRate = data['heartRate'] ?? 0;
        spo2 = data['spo2'] ?? 0;
        temperature = (data['temperature'] ?? 0).toDouble();

        time += 1;

        heartRateData.add(FlSpot(time, heartRate.toDouble()));
        spo2Data.add(FlSpot(time, spo2.toDouble()));
        temperatureData.add(FlSpot(time, temperature));

        if (heartRateData.length > 10) heartRateData.removeAt(0);
        if (spo2Data.length > 10) spo2Data.removeAt(0);
        if (temperatureData.length > 10) temperatureData.removeAt(0);
      });
    });
  }

  @override
  void dispose() {
    _vitalsSubscription?.cancel();
    super.dispose();
  }

  Widget chartCard({
    required String title,
    required String value,
    required Color color,
    required List<FlSpot> data,
    required double minY,
    required double maxY,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 18),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 14,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                backgroundColor: color.withOpacity(0.12),
                child: Icon(Icons.show_chart, color: color),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Text(
                value,
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          SizedBox(
            height: 180,
            child: LineChart(
              LineChartData(
                minY: minY,
                maxY: maxY,
                gridData: const FlGridData(show: true),
                borderData: FlBorderData(show: false),
                titlesData: const FlTitlesData(
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(showTitles: true, reservedSize: 38),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  topTitles: AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  rightTitles: AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                ),
                lineBarsData: [
                  LineChartBarData(
                    spots: data.isEmpty ? [const FlSpot(0, 0)] : data,
                    isCurved: true,
                    color: color,
                    barWidth: 4,
                    dotData: const FlDotData(show: true),
                    belowBarData: BarAreaData(
                      show: true,
                      color: color.withOpacity(0.12),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget ecgCard() {
    final ecgSpots = List.generate(20, (index) {
      final y = index % 4 == 0
          ? 2.8
          : index % 4 == 1
              ? 1.0
              : index % 4 == 2
                  ? 2.0
                  : 1.4;

      return FlSpot(index.toDouble(), y);
    });

    return Container(
      margin: const EdgeInsets.only(bottom: 18),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 14,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'ECG Waveform',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 18),
          SizedBox(
            height: 160,
            child: LineChart(
              LineChartData(
                minY: 0,
                maxY: 4,
                gridData: const FlGridData(show: true),
                borderData: FlBorderData(show: false),
                titlesData: const FlTitlesData(show: false),
                lineBarsData: [
                  LineChartBarData(
                    spots: ecgSpots,
                    isCurved: false,
                    color: Colors.green,
                    barWidth: 3,
                    dotData: const FlDotData(show: false),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isCritical = heartRate > 100 || spo2 < 92 || temperature > 100;

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Live Vitals Graph',
              style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6),
            Text(
              isCritical
                  ? 'Warning: Abnormal vital sign detected'
                  : 'Realtime monitoring from Firebase',
              style: TextStyle(
                color: isCritical ? Colors.red : Colors.grey,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 22),
            chartCard(
              title: 'Heart Rate',
              value: '$heartRate BPM',
              color: Colors.red,
              data: heartRateData,
              minY: 50,
              maxY: 130,
            ),
            chartCard(
              title: 'SpO2',
              value: '$spo2%',
              color: Colors.blue,
              data: spo2Data,
              minY: 80,
              maxY: 100,
            ),
            chartCard(
              title: 'Temperature',
              value: '${temperature.toStringAsFixed(1)}°F',
              color: Colors.orange,
              data: temperatureData,
              minY: 95,
              maxY: 103,
            ),
            ecgCard(),
          ],
        ),
      ),
    );
  }
}