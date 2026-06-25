import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'ui/themes/app_theme.dart';
import 'ui/screens/splash.dart';
import 'services/storage.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Set orientation to landscape for optimal game viewing
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ]);

  // Enable fullscreen mode
  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);

  // Initialize Storage Preference service
  await StorageService.init();

  runApp(const PixelKickApp());
}

class PixelKickApp extends StatelessWidget {
  const PixelKickApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Pixel Kick',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      home: const SplashScreen(),
    );
  }
}
