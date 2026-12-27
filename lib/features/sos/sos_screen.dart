import 'package:flutter/material.dart';
import 'package:nhap/features/nearby/nearest_facilities_view.dart';

class SosScreen extends StatelessWidget {
  const SosScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Emergency')),
      body: const NearestFacilitiesView(),
    );
  }
}
