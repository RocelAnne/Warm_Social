import 'package:flutter/material.dart';
import 'theme/colors.dart';
import 'screens/splash_screen.dart';
import 'screens/login_screen.dart';

void main() => runApp(const MySocialApp());

class MySocialApp extends StatelessWidget {
  const MySocialApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Warm Social App',
      theme: ThemeData(
        scaffoldBackgroundColor: kBeige,
        primaryColor: kTan,
        colorScheme: ColorScheme.fromSeed(seedColor: kBrown, primary: kBrown),
        inputDecorationTheme: const InputDecorationTheme(
          labelStyle: TextStyle(color: kBrown),
          focusedBorder:
              UnderlineInputBorder(borderSide: BorderSide(color: kBrown)),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: kBrown,
            foregroundColor: kBeige,
          ),
        ),
      ),
      home: const SplashScreen(),
    );
  }
}
