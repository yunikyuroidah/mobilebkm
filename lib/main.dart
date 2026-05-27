import 'package:flutter/material.dart';
import 'pages/login_page.dart';
import 'utils/app_theme.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'BKM Construction',
      theme: AppTheme.lightTheme,
      home: const LoginPage(),
    );
  }
}