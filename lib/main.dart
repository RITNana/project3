/**
 * Nana Sarpong
 * Project 3: Roll Your Own Flutter Application
 * Application Name: Jobify - Find the latests remote jobs based on multiple industries 
 */

import 'package:flutter/material.dart';
import 'package:project3/bottom_nav.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'colors.dart';

void main() {
  WidgetsBinding widgetsBinding = WidgetsFlutterBinding.ensureInitialized();
  FlutterNativeSplash.preserve(widgetsBinding: widgetsBinding);

  // Remove after 3 seconds
  Future.delayed(const Duration(seconds: 3), () {
    FlutterNativeSplash.remove();
  });
  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  // ThemeData created for Elevated Buttons and Icons icons on ElevatedButtons
  // Custom Font Family
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      theme: ThemeData(
        fontFamily: 'ArchivoBlack',
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ButtonStyle(
            iconColor: WidgetStatePropertyAll(AppColors.typicalWhite),
            backgroundColor: WidgetStatePropertyAll(
              AppColors.contentBackground,
            ),
            foregroundColor: WidgetStatePropertyAll(AppColors.typicalWhite),
          ),
        ),
        textTheme: TextTheme(
          bodyMedium: TextStyle(
            fontSize: 12
          )
        )
      ),
      home: NavigationPage(),
      debugShowCheckedModeBanner: false,
    );
  }
}
