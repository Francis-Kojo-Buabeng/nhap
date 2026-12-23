import 'package:flutter/material.dart';

class MyCareScreen extends StatelessWidget {
  const MyCareScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('My Care')),
      body: const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('My Care', style: TextStyle(fontFamily: 'Archivo', fontSize: 24)),
            SizedBox(height: 8),
            Text('Demo data', style: TextStyle(fontFamily: 'SourceSans3')),
          ],
        ),
      ),
    );
  }
}
