import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';

class FirebaseLiveScreen extends StatefulWidget {
  const FirebaseLiveScreen({super.key});

  @override
  State<FirebaseLiveScreen> createState() => _FirebaseLiveScreenState();
}

class _FirebaseLiveScreenState extends State<FirebaseLiveScreen> {
  final dbRef = FirebaseDatabase.instance.ref("patients/patient1");

  int heartRate = 0;
  int spo2 = 0;
  double temperature = 0;
  String ecg = "";

  @override
  void initState() {
    super.initState();

    dbRef.onValue.listen((event) {
      final data = event.snapshot.value as Map;

      setState(() {
        heartRate = data["heartRate"];
        spo2 = data["spo2"];
        temperature = (data["temperature"]).toDouble();
        ecg = data["ecgStatus"];
      });
    });
  }

  Widget vitalCard(String title, String value, Color color) {
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 22,
              color: color,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Realtime Health Data"),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            vitalCard(
              "Heart Rate",
              "$heartRate BPM",
              Colors.red,
            ),
            vitalCard(
              "SpO2",
              "$spo2 %",
              Colors.blue,
            ),
            vitalCard(
              "Temperature",
              "$temperature °F",
              Colors.orange,
            ),
            vitalCard(
              "ECG",
              ecg,
              Colors.green,
            ),
          ],
        ),
      ),
    );
  }
}