import 'package:flutter/material.dart';
import '../../models/app_flow_state.dart';
import '../../routes/app_routes.dart';

class IndoorHomeScreen extends StatelessWidget {
  final AppFlowState flowState;
  const IndoorHomeScreen({super.key, required this.flowState});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Házikó')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            FilledButton(
              onPressed: () => Navigator.pushNamed(context, AppRoutes.games),
              child: const Text('Játékok'),
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () => Navigator.pushNamed(context, AppRoutes.routine),
              child: const Text('Napirend'),
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () => Navigator.pushNamed(context, AppRoutes.rooms),
              child: const Text('Szobák'),
            ),
          ],
        ),
      ),
    );
  }
}