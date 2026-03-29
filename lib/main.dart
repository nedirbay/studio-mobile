import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'services/auth_service.dart';
import 'services/notification_service.dart';
import 'services/settings_service.dart';
import 'main/home_page.dart';
import 'login_page.dart';

import 'package:intl/date_symbol_data_local.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('tr', null);

  // Initialize notifications
  try {
    final notificationService = NotificationService();
    await notificationService.init();
    await notificationService.scheduleOrderNotifications();
  } catch (e) {
    debugPrint('Bildirişleri sazlamaly wagty ýalňyşlyk ýüze çykdy: $e');
  }

  // Initialize settings
  final settingsService = SettingsService();
  await settingsService.loadSettings();

  // Set system UI overlay style for status bar
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
    ),
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: SettingsService(),
      builder: (context, _) {
        return MaterialApp(
          title: 'Doganlar Foto Studio',
          debugShowCheckedModeBanner: false,
          themeMode: SettingsService().themeMode,
          theme: ThemeData(
            useMaterial3: true,
            brightness: Brightness.light,
            colorScheme: ColorScheme.fromSeed(
              seedColor: Colors.blue,
              brightness: Brightness.light,
            ),
            fontFamily: 'SF Pro Display',
            appBarTheme: const AppBarTheme(
              backgroundColor: Colors.white,
              elevation: 0,
              iconTheme: IconThemeData(color: Colors.black),
              titleTextStyle: TextStyle(
                color: Colors.black,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          darkTheme: ThemeData(
            useMaterial3: true,
            scaffoldBackgroundColor: const Color(0xFF1D2733),
            colorScheme: ColorScheme.fromSeed(
              seedColor: Colors.blue,
              brightness: Brightness.dark,
              surface: const Color(0xFF1D2733),
              background: const Color(0xFF1D2733),
            ),
            fontFamily: 'SF Pro Display',
            appBarTheme: const AppBarTheme(
              backgroundColor: Color(0xFF1D2733),
              elevation: 0,
            ),
            cardTheme: CardThemeData(
              color: const Color(0xFF1D2733),
              elevation: 4,
              shadowColor: Colors.black.withOpacity(0.5),
            ),
          ),
          home: const AuthCheck(),
        );
      },
    );
  }
}

// Giriş ýagdaýyny barlamak üçin
class AuthCheck extends StatelessWidget {
  const AuthCheck({super.key});

  Future<bool> _checkAuthStatus() async {
    final authService = AuthService();
    return await authService.isLoggedIn();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<bool>(
      future: _checkAuthStatus(),
      builder: (context, snapshot) {
        // Ýüklenýär
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            backgroundColor: Color(0xFF1D2733),
            body: Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(Colors.blue),
              ),
            ),
          );
        }

        // Giriş edilenmi?
        final isLoggedIn = snapshot.data ?? false;

        if (isLoggedIn) {
          // Giren bolsa -> HomePage (splash screen)
          return const HomePage();
        } else {
          // Girmedik bolsa -> LoginPage
          return const LoginPage();
        }
      },
    );
  }
}
