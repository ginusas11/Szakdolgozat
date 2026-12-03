import 'package:flutter/material.dart';

class RoutineScreen extends StatelessWidget {
  const RoutineScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Napirend')),
      body: const Center(
        child: Text('Vizuális napi rutinok helye'),
      ),
    );
  }
}