# IoT-Based Health Monitor Mobile App

An IoT-based Flutter mobile application for real-time ECG, heart rate, and blood oxygen saturation monitoring using ESP32, AD8232, MAX30100, and Firebase.

## Project Overview

This project provides a mobile health-monitoring interface that receives physiological sensor readings from an ESP32 through Firebase and presents them in a Flutter application.

The system is designed as an academic IoT prototype for monitoring basic health indicators and demonstrating real-time communication between biomedical sensors, cloud services, and a mobile application.

## Key Features

- Real-time heart-rate monitoring
- Blood oxygen saturation monitoring
- ECG signal monitoring
- Firebase Realtime Database integration
- Flutter-based mobile interface
- User authentication support
- Health-status visualization
- Rule-based health-risk indication
- Emergency or SOS-oriented interface
- Light and dark theme support
- Splash screen and responsive UI

## Hardware Components

| Component | Purpose |
|---|---|
| ESP32 | Main IoT controller and Wi-Fi communication |
| AD8232 | ECG signal acquisition |
| MAX30100 | Heart-rate and SpO₂ measurement |
| Android Device | Displays readings through the Flutter application |

## Software and Services

- Flutter
- Dart
- Firebase Authentication
- Firebase Realtime Database
- ESP32 Arduino framework
- Firebase ESP Client
- Android Studio
- Visual Studio Code

## System Architecture

```text
AD8232 ECG Sensor ──────┐
                       ├── ESP32 ── Wi-Fi ── Firebase
MAX30100 Pulse/SpO₂ ───┘                    │
                                           ↓
                                  Flutter Mobile App
                                           │
                         Health readings and risk status
```

## Data Flow

1. AD8232 captures the ECG signal.
2. MAX30100 measures heart rate and SpO₂.
3. ESP32 reads and processes the sensor values.
4. ESP32 sends the readings to Firebase through Wi-Fi.
5. The Flutter application retrieves the latest data.
6. The application displays readings and health-status information.

## Rule-Based Risk Assessment

The current health-risk assessment is rule-based. It uses predefined thresholds to interpret physiological measurements.

For example:

- Abnormally low or high heart rate may trigger a warning.
- Low SpO₂ may generate an oxygen-level alert.
- Combined abnormal readings may be shown as a higher-risk condition.

This component is not a trained machine-learning model.

## Project Structure

```text
Health-Monitor/
├── android/
├── ios/
├── lib/
│   └── main.dart
├── test/
├── pubspec.yaml
├── pubspec.lock
├── .gitignore
└── README.md
```

The exact structure may vary according to the current implementation.

## Installation

Clone the repository:

```bash
git clone https://github.com/Atik40/iot-based-health-monitor-mobile-app.git
cd iot-based-health-monitor-mobile-app
```

Install Flutter dependencies:

```bash
flutter pub get
```

Connect an Android device or start an emulator, then run:

```bash
flutter run
```

## Firebase Configuration

To run the application with a separate Firebase project:

1. Create a Firebase project.
2. Register the Android application.
3. Download `google-services.json`.
4. Place it inside:

```text
android/app/google-services.json
```

5. Enable the required Firebase services.
6. Configure appropriate Realtime Database security rules.
7. Update the ESP32 Firebase configuration.

Do not publish Firebase Admin service-account files, private keys, passwords, or keystores.

## ESP32 Integration

The ESP32 should:

1. Connect to the configured Wi-Fi network.
2. Initialize the AD8232 and MAX30100 sensors.
3. Authenticate or connect to Firebase.
4. Upload sensor readings to the database paths expected by the Flutter application.
5. Update readings at a safe and appropriate interval.

## Academic Context

This project was developed for an IoT and mobile-platform laboratory project.

### Team Members

- Md. Talha Zobaer — 2101036
- Md. Atikur Rahman — 2101040
- Md. Rohan Mondol — 2101041

### Supervisor

Md. Rafikul Islam

## Limitations

- It is an academic prototype, not a certified medical device.
- Sensor readings may be affected by placement, movement, noise, and calibration.
- Rule-based alerts do not constitute a medical diagnosis.
- Reliable operation depends on Wi-Fi and Firebase availability.
- The system requires further clinical testing before real-world medical use.

## Safety Disclaimer

This application is intended for education, experimentation, and preliminary monitoring only. It must not be used as a substitute for professional medical evaluation, diagnosis, emergency response, or treatment.

If a user experiences serious symptoms or receives abnormal readings, they should contact a qualified healthcare professional or emergency service.

## Future Improvements

- Improve ECG waveform visualization
- Add historical health-data charts
- Introduce secure role-based access
- Add doctor or caregiver dashboards
- Improve SOS notification functionality
- Add offline data synchronization
- Conduct sensor calibration and validation
- Develop clinically validated risk-assessment methods

## License

No license has been assigned yet. All rights are reserved unless a license is added later.