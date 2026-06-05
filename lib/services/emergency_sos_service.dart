import 'package:firebase_database/firebase_database.dart';
import 'package:geolocator/geolocator.dart';
import 'package:url_launcher/url_launcher.dart';

class EmergencySosService {
  static Future<Position> getCurrentLocation() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();

    if (!serviceEnabled) {
      throw Exception('Location service is disabled');
    }

    LocationPermission permission = await Geolocator.checkPermission();

    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    if (permission == LocationPermission.denied) {
      throw Exception('Location permission denied');
    }

    if (permission == LocationPermission.deniedForever) {
      throw Exception('Location permission permanently denied');
    }

    return await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );
  }

  static Future<Map<String, dynamic>> sendEmergencyAlert({
    required int heartRate,
    required int spo2,
    required double temperature,
    required String riskLevel,
  }) async {
    final position = await getCurrentLocation();

    final latitude = position.latitude;
    final longitude = position.longitude;

    final mapsLink =
        'https://www.google.com/maps/search/?api=1&query=$latitude,$longitude';

    final emergencyData = {
      'patientName': 'AR Atik',
      'heartRate': heartRate,
      'spo2': spo2,
      'temperature': temperature,
      'riskLevel': riskLevel,
      'latitude': latitude,
      'longitude': longitude,
      'mapsLink': mapsLink,
      'message':
          'Emergency SOS! Patient AR Atik needs urgent help. Location: $mapsLink',
      'createdAt': DateTime.now().toIso8601String(),
    };

    await FirebaseDatabase.instance
        .ref('emergency_alerts')
        .push()
        .set(emergencyData);

    return emergencyData;
  }

static Future<void> openMap(String mapsLink) async {
  final uri = Uri.parse(mapsLink);

  await launchUrl(
    uri,
    mode: LaunchMode.platformDefault,
  );
}
}