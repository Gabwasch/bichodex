import 'package:flutter/material.dart';

import 'screens/collection_screen.dart';

void main() {
  runApp(const BichodexApp());
}

class BichodexApp extends StatelessWidget {
  const BichodexApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Bichodex',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF3DDC84),
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      home: const CollectionScreen(),
    );
  }
}
