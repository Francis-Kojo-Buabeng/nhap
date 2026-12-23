import 'package:flutter/material.dart';

class SosScreen extends StatelessWidget {
  const SosScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Emergency')),
      body: const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('SOS', style: TextStyle(fontFamily: 'Archivo', fontSize: 24)),
            SizedBox(height: 8),
            Text('Demo data', style: TextStyle(fontFamily: 'SourceSans3')),
          ],
        ),
      ),
    );
  }
}
