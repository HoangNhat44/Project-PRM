import 'dart:async';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:project/services/notification_service.dart';
import 'package:project/screens/login_screen.dart';
import 'package:project/screens/dashboard_screen.dart';
import 'package:flutter/foundation.dart';

@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
}

void main() async {
  runZonedGuarded(() async {
    WidgetsFlutterBinding.ensureInitialized();
    
    try {
      if (kIsWeb) {
        await Firebase.initializeApp(
          options: const FirebaseOptions(
            apiKey: "AIzaSyCJpbZfn_tlfaFufut62WkUhUmc5XC-zFA",
            appId: "1:466253642345:web:343239e55e26d8500f40f8",
            messagingSenderId: "466253642345",
            projectId: "subscriptiontrimmer",
            authDomain: "subscriptiontrimmer.firebaseapp.com",
            storageBucket: "subscriptiontrimmer.firebasestorage.app",
          ),
        );
      } else {
        await Firebase.initializeApp();
        FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);
      }
    } catch (e) {
      debugPrint("Firebase Init Error: $e");
    }

    try {
      await NotificationService().init();
    } catch (e) {
      debugPrint("Notification Init Error: $e");
    }

    runApp(const MyApp());
  }, (error, stack) {
    debugPrint("Uncaught Error: $error");
  });
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Subscription Trimmer',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      // Dùng StreamBuilder để kiểm tra trạng thái đăng nhập ngay khi mở App
      home: StreamBuilder<User?>(
        stream: FirebaseAuth.instance.authStateChanges(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Scaffold(body: Center(child: CircularProgressIndicator()));
          }
          if (snapshot.hasData) {
            return const DashboardScreen(); // Đã đăng nhập -> Vào thẳng Dashboard
          }
          return const LoginScreen(); // Chưa đăng nhập -> Vào màn hình Login
        },
      ),
    );
  }
}
