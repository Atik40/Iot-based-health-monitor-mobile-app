class AiPredictionService {
  static Map<String, dynamic> predict({
    required int heartRate,
    required int spo2,
    required double temperature,
  }) {
    int riskScore = 0;
    String riskLevel = 'NORMAL';
    String prediction = 'Vitals are stable';
    String recommendation = 'Continue normal monitoring';

    if (heartRate > 110) riskScore += 35;
    if (heartRate < 55) riskScore += 25;
    if (spo2 < 90) riskScore += 40;
    if (spo2 >= 90 && spo2 < 94) riskScore += 20;
    if (temperature > 101) riskScore += 35;
    if (temperature >= 99.5 && temperature <= 101) riskScore += 15;

    if (riskScore >= 60) {
      riskLevel = 'CRITICAL';
      prediction = 'High health risk detected';
      recommendation = 'Contact doctor immediately';
    } else if (riskScore >= 25) {
      riskLevel = 'WARNING';
      prediction = 'Possible abnormal health condition';
      recommendation = 'Monitor closely and take rest';
    }

    return {
      'riskScore': riskScore.clamp(0, 100),
      'riskLevel': riskLevel,
      'prediction': prediction,
      'recommendation': recommendation,
    };
  }
}