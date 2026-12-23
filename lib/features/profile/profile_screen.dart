import 'package:flutter/material.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Profile', style: TextStyle(fontFamily: 'Archivo', fontSize: 24)),
            SizedBox(height: 8),
            Text('Demo data', style: TextStyle(fontFamily: 'SourceSans3')),
          ],
        ),
      ),
    );
  }
}
