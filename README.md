# Compass

A beautiful, responsive compass app for **Android** and **iOS**, built with Flutter.

![Flutter](https://img.shields.io/badge/Flutter-3.12+-blue)
![Platform](https://img.shields.io/badge/platform-Android%20%7C%20iOS-lightgrey)

## Features

- **Dark classic UI** — neomorphic dial with degree ring, cardinal markers, and live heading readout
- **Responsive layout** — scales cleanly across phone sizes
- **Stable heading** — exponential moving average smoothing with adjustable levels
- **Haptic feedback** — optional vibration when passing N, E, S, W
- **Calibration hints** — prompts a figure-8 motion when the sensor is jittery
- **Settings** — toggle haptics, calibration hints, and smoothing strength

## Screenshots

The UI includes:
- Large direction header (e.g. **NORTH**)
- Fixed red heading marker at the top
- Rotating compass dial with 45° degree labels
- Center degree readout
- Settings gear at the bottom

## Requirements

- Flutter SDK `^3.12.0`
- Physical device with magnetometer (emulators usually cannot provide real heading data)
- Location permission (required by `flutter_compass` on both platforms)

## Getting Started

```bash
git clone <your-repo-url>
cd compass
flutter pub get
flutter run
```

> **Important:** After adding plugins, do a **full restart** (`flutter run`), not hot reload. Hot reload can cause `MissingPluginException` for native plugins.

## Project Structure

```
lib/
├── main.dart                    # App entry + service bootstrap
├── models/
│   └── compass_settings.dart    # Settings model
├── screens/
│   ├── compass_screen.dart      # Main compass screen
│   └── settings_screen.dart     # App settings
├── services/
│   ├── compass_service.dart     # Sensor stream + smoothing
│   ├── permission_service.dart  # Safe permission wrapper
│   └── settings_service.dart    # Persisted preferences
├── theme/
│   ├── app_colors.dart          # Color palette
│   └── app_theme.dart           # Material theme
├── utils/
│   ├── compass_layout.dart      # Responsive sizing helpers
│   └── compass_math.dart        # Heading math utilities
└── widgets/
    ├── compass/
    │   ├── compass_view.dart    # Full compass layout
    │   ├── compass_header.dart  # Direction title
    │   ├── compass_dial.dart    # Custom-painted dial
    │   └── fixed_heading_marker.dart
    ├── calibration_hint.dart
    └── permission_request_view.dart
```

## Platform Setup

### Android

Permissions in `android/app/src/main/AndroidManifest.xml`:

```xml
<uses-permission android:name="android.permission.INTERNET"/>
<uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION"/>
<uses-permission android:name="android.permission.ACCESS_FINE_LOCATION"/>
```

### iOS

Keys in `ios/Runner/Info.plist`:

```xml
<key>NSLocationWhenInUseUsageDescription</key>
<string>This app uses your location to show compass heading.</string>
<key>NSLocationAlwaysAndWhenInUseUsageDescription</key>
<string>This app uses your location to show compass heading.</string>
```

## Settings

Open the gear icon at the bottom of the compass screen:

| Setting | Description |
|---------|-------------|
| **Haptic feedback** | Vibrate when crossing cardinal directions |
| **Calibration hints** | Show figure-8 calibration banner |
| **Smoothing** | Low / Medium / High — controls needle stability |

## Dependencies

| Package | Purpose |
|---------|---------|
| [`flutter_compass`](https://pub.dev/packages/flutter_compass) | Magnetometer heading stream |
| [`permission_handler`](https://pub.dev/packages/permission_handler) | Location permission requests |
| [`shared_preferences`](https://pub.dev/packages/shared_preferences) | Persist settings |

## Troubleshooting

| Issue | Fix |
|-------|-----|
| `MissingPluginException` | Stop app, run `flutter clean`, then `flutter run` |
| Compass sensor unavailable | Use a physical device; emulators lack magnetometer |
| Jittery needle | Open Settings → set Smoothing to **High** |
| Inaccurate heading | Move phone in a figure-8 to calibrate |

## License

This project is open source.
