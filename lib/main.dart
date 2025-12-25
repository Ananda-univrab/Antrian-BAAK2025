import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'login_screen.dart';

// 1. VAR GLOBAL UNTUK TEMA (Biar bisa diakses dari mana saja)
final ValueNotifier<ThemeMode> themeNotifier = ValueNotifier(ThemeMode.light);

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  if (kIsWeb) {
    // --- KONFIGURASI BARU (PROJECT FINAL) ---
    await Firebase.initializeApp(
      options: const FirebaseOptions(
        apiKey: "AIzaSyBBmlowQ5JTlamtker2MjMdADJCH3HnoHE",
        authDomain: "antrian-baak-final-9c258.firebaseapp.com",
        projectId: "antrian-baak-final-9c258",
        storageBucket: "antrian-baak-final-9c258.firebasestorage.app",
        messagingSenderId: "831007007088",
        appId: "1:831007007088:web:5c95d7e6ea68ed5f646fb5",
      ),
    );
  } else {
    await Firebase.initializeApp();
  }

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // 2. WRAP DENGAN VALUELISTENABLEBUILDER AGAR BISA GANTI TEMA LIVE
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: themeNotifier,
      builder: (_, mode, __) {
        return MaterialApp(
          title: 'Antrian BAAK',
          debugShowCheckedModeBanner: false,
          themeMode: mode, // Mode aktif (Light/Dark)
          
          // TEMA TERANG (LIGHT)
          theme: ThemeData(
            brightness: Brightness.light,
            primarySwatch: Colors.blue,
            scaffoldBackgroundColor: Color(0xFFF5F6FA),
            appBarTheme: AppBarTheme(backgroundColor: Color(0xFF1565C0)),
          ),
          
          // TEMA GELAP (DARK)
          darkTheme: ThemeData(
            brightness: Brightness.dark,
            primarySwatch: Colors.blue,
            scaffoldBackgroundColor: Color(0xFF121212),
            appBarTheme: AppBarTheme(backgroundColor: Colors.black),
            cardColor: Color(0xFF1E1E1E),
          ),
          
          home: LoginScreen(),
        );
      },
    );
  }
}