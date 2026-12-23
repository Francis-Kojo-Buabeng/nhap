import 'package:flutter/material.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Home')),
      body: const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Home', style: TextStyle(fontFamily: 'Archivo', fontSize: 24)),
            SizedBox(height: 8),
            Text('Demo data', style: TextStyle(fontFamily: 'SourceSans3')),
          ],
        ),
      ),
    );
  }
}
