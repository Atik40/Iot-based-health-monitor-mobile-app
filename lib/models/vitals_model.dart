class VitalsModel {
  final int heartRate;
  final int spo2;
  final double temperature;
  final String ecgStatus;

  VitalsModel({
    required this.heartRate,
    required this.spo2,
    required this.temperature,
    required this.ecgStatus,
  });
}