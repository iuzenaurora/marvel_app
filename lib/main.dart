import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_core/firebase_core.dart';
import 'screens/home_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Bắt buộc: Khởi tạo Firebase trước khi chạy ứng dụng
  await Firebase.initializeApp();
  
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(statusBarColor: Colors.transparent, statusBarIconBrightness: Brightness.light));
  runApp(const MarvelTravelApp());
}

class MarvelTravelApp extends StatelessWidget {
  const MarvelTravelApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Marvel Travel',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(fontFamily: 'BeVietnamPro', colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF00AE2C)), useMaterial3: true),
      home: const HomeScreen(),
    );
  }
}
