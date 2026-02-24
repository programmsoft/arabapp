import 'package:flutter/material.dart';

import 'data/arabic_course_data.dart';
import 'screens/home_shell.dart';
import 'state/app_state.dart';

class ArabicLearnerApp extends StatefulWidget {
  const ArabicLearnerApp({super.key});

  @override
  State<ArabicLearnerApp> createState() => _ArabicLearnerAppState();
}

class _ArabicLearnerAppState extends State<ArabicLearnerApp> {
  late final AppState _appState = AppState(units: arabicCourseUnits);

  @override
  void dispose() {
    _appState.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppStateScope(
      appState: _appState,
      child: AnimatedBuilder(
        animation: _appState,
        builder: (BuildContext context, Widget? child) {
          return MaterialApp(
            debugShowCheckedModeBanner: false,
            title: 'Arab Tili Pro',
            theme: ThemeData(
              useMaterial3: true,
              colorScheme:
                  ColorScheme.fromSeed(seedColor: const Color(0xFF106C5A)),
              scaffoldBackgroundColor: const Color(0xFFF6F9F7),
              cardTheme: const CardTheme(
                elevation: 0.5,
                margin: EdgeInsets.zero,
              ),
            ),
            home: _appState.isReady
                ? const HomeShell()
                : const Scaffold(
                    body: Center(
                      child: CircularProgressIndicator(),
                    ),
                  ),
          );
        },
      ),
    );
  }
}
