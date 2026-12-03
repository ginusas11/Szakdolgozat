import 'package:flutter/material.dart';
import '../../models/app_flow_state.dart';
import '../../routes/app_routes.dart';

class WelcomeTransitionScreen extends StatelessWidget {
  final AppFlowState flowState;
  const WelcomeTransitionScreen({super.key, required this.flowState});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Üdvözöljük')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              'Üdvözöljük az alkalmazásban!',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: () => Navigator.pushReplacementNamed(context, AppRoutes.parent),
              child: const Text('Tovább a Szülői képernyőre'),
            ),
          ],
        ),
      ),
    );
  }
}