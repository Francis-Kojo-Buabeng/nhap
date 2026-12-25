import 'package:flutter/material.dart';

class MyCareScreen extends StatelessWidget {
  const MyCareScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('My Care')),
      body: Center(
        child: Text(
          'My Care',
          style: Theme.of(context).textTheme.headlineSmall,
        ),
      ),
    );
  }
}
