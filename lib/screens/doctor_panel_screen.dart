import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';

class DoctorPanelScreen extends StatefulWidget {
  const DoctorPanelScreen({super.key});

  @override
  State<DoctorPanelScreen> createState() => _DoctorPanelScreenState();
}

class _DoctorPanelScreenState extends State<DoctorPanelScreen> {
  final dbRef = FirebaseDatabase.instance.ref('patients');

  final nameController = TextEditingController();
  final ageController = TextEditingController();
  final phoneController = TextEditingController();

  String searchText = '';

  String getStatus(int hr, int spo2, double temp) {
    if (hr > 110 || spo2 < 90 || temp > 101) {
      return 'Critical';
    } else if (hr > 100 || spo2 < 94 || temp > 99.5) {
      return 'Warning';
    } else {
      return 'Normal';
    }
  }

  Color getStatusColor(String status) {
    if (status == 'Critical') return Colors.red;
    if (status == 'Warning') return Colors.orange;
    return Colors.green;
  }

  Future<void> addPatient() async {
    final name = nameController.text.trim();
    final age = ageController.text.trim();
    final phone = phoneController.text.trim();

    if (name.isEmpty || age.isEmpty || phone.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill all fields')),
      );
      return;
    }

    final newPatientRef = dbRef.push();

    await newPatientRef.set({
      'name': name,
      'age': age,
      'phone': phone,

      // Default vitals. ESP32 later update these values.
      'heartRate': 0,
      'spo2': 0,
      'temperature': 0.0,
      'ecgStatus': 'Waiting',
    });

    nameController.clear();
    ageController.clear();
    phoneController.clear();

    if (!mounted) return;

    Navigator.pop(context);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Patient added successfully')),
    );
  }

  void showAddPatientDialog() {
    showDialog(
      context: context,
      builder: (_) {
        return AlertDialog(
          title: const Text('Add Patient'),
          content: SingleChildScrollView(
            child: Column(
              children: [
                TextField(
                  controller: nameController,
                  decoration: const InputDecoration(
                    labelText: 'Patient Name',
                    prefixIcon: Icon(Icons.person),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: ageController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Age',
                    prefixIcon: Icon(Icons.calendar_month),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: phoneController,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(
                    labelText: 'Phone Number',
                    prefixIcon: Icon(Icons.phone),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: addPatient,
              child: const Text('Save'),
            ),
          ],
        );
      },
    );
  }

  void showPatientDetails(Map<String, dynamic> patient) {
    final status = patient['status'];
    final color = getStatusColor(status);

    showDialog(
      context: context,
      builder: (_) {
        return AlertDialog(
          title: Text(patient['name']),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.calendar_month),
                title: const Text('Age'),
                trailing: Text('${patient['age']}'),
              ),
              ListTile(
                leading: const Icon(Icons.phone),
                title: const Text('Phone'),
                trailing: Text('${patient['phone']}'),
              ),
              ListTile(
                leading: const Icon(Icons.favorite, color: Colors.red),
                title: const Text('Heart Rate'),
                trailing: Text('${patient['heartRate']} BPM'),
              ),
              ListTile(
                leading: const Icon(Icons.air, color: Colors.blue),
                title: const Text('SpO2'),
                trailing: Text('${patient['spo2']}%'),
              ),
              ListTile(
                leading: const Icon(Icons.thermostat, color: Colors.orange),
                title: const Text('Temperature'),
                trailing: Text('${patient['temperature']}°F'),
              ),
              ListTile(
                leading: Icon(Icons.health_and_safety, color: color),
                title: const Text('Status'),
                trailing: Text(
                  status,
                  style: TextStyle(
                    color: color,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget statCard({
    required String title,
    required int count,
    required Color color,
    required IconData icon,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: color.withOpacity(0.12),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withOpacity(0.25)),
        ),
        child: Column(
          children: [
            Icon(icon, color: color),
            const SizedBox(height: 6),
            Text(
              '$count',
              style: TextStyle(
                fontSize: 20,
                color: color,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(title, style: const TextStyle(fontSize: 11)),
          ],
        ),
      ),
    );
  }

  Widget patientTile(Map<String, dynamic> patient) {
    final status = patient['status'];
    final color = getStatusColor(status);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.all(14),
        leading: CircleAvatar(
          backgroundColor: color,
          child: const Icon(Icons.person, color: Colors.white),
        ),
        title: Text(
          patient['name'],
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(
          'Age: ${patient['age']} | HR: ${patient['heartRate']} | SpO2: ${patient['spo2']}%',
        ),
        trailing: Text(
          status,
          style: TextStyle(
            color: color,
            fontWeight: FontWeight.bold,
          ),
        ),
        onTap: () => showPatientDetails(patient),
      ),
    );
  }

  @override
  void dispose() {
    nameController.dispose();
    ageController.dispose();
    phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: StreamBuilder<DatabaseEvent>(
        stream: dbRef.onValue,
        builder: (context, snapshot) {
          List<Map<String, dynamic>> patients = [];

          if (snapshot.hasData && snapshot.data!.snapshot.value != null) {
            final rawData = Map<String, dynamic>.from(
              snapshot.data!.snapshot.value as Map,
            );

            rawData.forEach((key, value) {
              final data = Map<String, dynamic>.from(value as Map);

              final hr = data['heartRate'] ?? 0;
              final spo2 = data['spo2'] ?? 0;
              final temp = (data['temperature'] ?? 0).toDouble();

              patients.add({
                'id': key,
                'name': data['name'] ?? 'Unknown Patient',
                'age': data['age'] ?? 'N/A',
                'phone': data['phone'] ?? 'N/A',
                'heartRate': hr,
                'spo2': spo2,
                'temperature': temp,
                'status': getStatus(hr, spo2, temp),
              });
            });
          }

          final filteredPatients = patients.where((patient) {
            return patient['name']
                .toString()
                .toLowerCase()
                .contains(searchText.toLowerCase());
          }).toList();

          final total = patients.length;
          final critical =
              patients.where((p) => p['status'] == 'Critical').length;
          final warning =
              patients.where((p) => p['status'] == 'Warning').length;
          final normal =
              patients.where((p) => p['status'] == 'Normal').length;

          return Scaffold(
            floatingActionButton: FloatingActionButton.extended(
              onPressed: showAddPatientDialog,
              icon: const Icon(Icons.person_add),
              label: const Text('Add Patient'),
            ),
            body: SingleChildScrollView(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Doctor Panel',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Live patient monitoring dashboard',
                    style: TextStyle(color: Colors.grey),
                  ),
                  const SizedBox(height: 20),

                  Row(
                    children: [
                      statCard(
                        title: 'Total',
                        count: total,
                        color: Colors.blue,
                        icon: Icons.people,
                      ),
                      const SizedBox(width: 8),
                      statCard(
                        title: 'Critical',
                        count: critical,
                        color: Colors.red,
                        icon: Icons.warning,
                      ),
                      const SizedBox(width: 8),
                      statCard(
                        title: 'Warning',
                        count: warning,
                        color: Colors.orange,
                        icon: Icons.info,
                      ),
                      const SizedBox(width: 8),
                      statCard(
                        title: 'Normal',
                        count: normal,
                        color: Colors.green,
                        icon: Icons.check_circle,
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),

                  TextField(
                    decoration: InputDecoration(
                      hintText: 'Search patient',
                      prefixIcon: const Icon(Icons.search),
                      filled: true,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(18),
                        borderSide: BorderSide.none,
                      ),
                    ),
                    onChanged: (value) {
                      setState(() {
                        searchText = value;
                      });
                    },
                  ),

                  const SizedBox(height: 20),

                  if (filteredPatients.isEmpty)
                    const Center(
                      child: Padding(
                        padding: EdgeInsets.all(30),
                        child: Text('No patient found'),
                      ),
                    )
                  else
                    ...filteredPatients.map(patientTile),

                  const SizedBox(height: 80),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}