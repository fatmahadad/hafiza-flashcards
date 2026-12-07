import 'package:flutter/material.dart';

import 'screens/decks_screen.dart';

void main() {
  runApp(const HafizaApp());
}

class HafizaApp extends StatelessWidget {
  const HafizaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'حافظة',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF7C3AED)),
        useMaterial3: true,
      ),
      builder: (BuildContext context, Widget? child) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: child ?? const SizedBox.shrink(),
        );
      },
      home: const DecksScreen(),
    );
  }
}
