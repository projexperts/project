import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'screens/splash/splash_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Firebase
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(const CloudMovApp());
}

class CloudMovApp extends StatelessWidget {
  const CloudMovApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: "CloudMoV",
      debugShowCheckedModeBanner: false,

      theme: ThemeData(
        brightness: Brightness.dark,  // 🔥 Netflix Dark Theme
        scaffoldBackgroundColor: Colors.black,
        colorScheme: ColorScheme.fromSeed(
          brightness: Brightness.dark,
          seedColor: Colors.redAccent,
        ),
        useMaterial3: true,
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.black,
          foregroundColor: Colors.white,
          elevation: 0,
        ),
      ),

      home: const SplashScreen(), // Start from splash → login → mainNav
    );
  }
}
