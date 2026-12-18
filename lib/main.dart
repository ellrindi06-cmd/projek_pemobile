import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart';
import 'messaging/messaging_service.dart';
import 'auth_gate.dart';
import 'firebase_options.dart';
import 'utils/app_colors.dart';
import 'state/account_state.dart';
import 'state/theme_state.dart';
import 'storage/settings_storage.dart';
//ini ku tambah 1
import 'package:firebase_messaging/firebase_messaging.dart';

final GlobalKey<ScaffoldMessengerState> messengerKey =
    GlobalKey<ScaffoldMessengerState>();

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeState = context.watch<ThemeState>();

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Aplikasi Profil Mahasiswa',
      scaffoldMessengerKey: messengerKey,

      // Pengaturan tema terang.
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.light,
        fontFamily: 'Poppins',
        scaffoldBackgroundColor: AppColors.background,

        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.primary,
          brightness: Brightness.light,
        ),

        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.white,
          foregroundColor: Colors.black87,
          elevation: 0,
        ),

        inputDecorationTheme: const InputDecorationTheme(
          border: OutlineInputBorder(),
          filled: true,
          fillColor: Colors.white,
        ),
      ),

      // Pengaturan tema gelap.
      darkTheme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        fontFamily: 'Poppins',
        scaffoldBackgroundColor: AppColors.darkBackground,

        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.primary,
          brightness: Brightness.dark,
          surface: AppColors.darkSurface,
        ),

        appBarTheme: const AppBarTheme(
          backgroundColor: AppColors.darkSurface,
          foregroundColor: Colors.white,
          elevation: 0,
        ),

        inputDecorationTheme: const InputDecorationTheme(
          border: OutlineInputBorder(),
          filled: true,
          fillColor: AppColors.darkSurface,
        ),

        cardTheme: const CardThemeData(
          color: AppColors.darkSurface,
        ),
      ),

      // Mengikuti tema yang tersimpan.
      themeMode: themeState.themeMode,

      home: const AuthGate(),
    );
  }
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Dari praktikum sebelumnya (bukan dari modul), untuk SQLite di web.
  if (kIsWeb) {
    databaseFactory = databaseFactoryFfiWeb;
  }

  final account = AccountState();
  final theme = ThemeState(SettingsStorage());
  await Future.wait([account.restoreSession(), theme.load()]);

//ini jgaa 
await FirebaseMessaging.instance.requestPermission();

// ignore: deprecated_member_use
final fcmToken = await FirebaseMessaging.instance.getToken();
debugPrint('FCM TOKEN: $fcmToken');

  setupMessaging(
    onForegroundMessage: (message) {
      final title = message.notification?.title ?? 'Pesan baru';
      messengerKey.currentState?.showSnackBar(
        SnackBar(content: Text(title)),
      );
    },
  );

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: account),
        ChangeNotifierProvider.value(value: theme),
      ],
      child: const MyApp(),
    ),
  );
}