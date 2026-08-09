import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'screens/compass_screen.dart';
import 'services/compass_service.dart';
import 'services/settings_service.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  final settingsService = await SettingsService.create();
  final compassService = CompassService(settingsService);

  runApp(CompassApp(
    settingsService: settingsService,
    compassService: compassService,
  ));
}

class CompassApp extends StatelessWidget {
  const CompassApp({
    super.key,
    required this.settingsService,
    required this.compassService,
  });

  final SettingsService settingsService;
  final CompassService compassService;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Compass',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark,
      home: CompassScreen(
        compassService: compassService,
        settingsService: settingsService,
      ),
    );
  }
}
