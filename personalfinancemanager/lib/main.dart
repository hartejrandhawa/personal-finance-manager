import 'package:flutter/material.dart';
import 'pages/login_page.dart';
import 'widgets/app_typography.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    final baseTextTheme = Theme.of(context).textTheme;
    final appTextTheme = buildAppTextTheme(baseTextTheme);

    return MaterialApp(
      title: 'Personal Finance Manager',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
        textTheme: appTextTheme,
        navigationBarTheme: NavigationBarThemeData(
          labelTextStyle: WidgetStatePropertyAll(appTextTheme.labelLarge),
        ),
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            side: const BorderSide(width: 1.0, color: Colors.grey),
            foregroundColor: Colors.black87,
          ),
        ),
      ),
      // home: const MainScreen(),
      home: const LoginPage(),
    );
  }
}
