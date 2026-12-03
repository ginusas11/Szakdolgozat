import 'package:flutter/material.dart';
import '../../models/app_flow_state.dart';
import '../../routes/app_routes.dart';

class AppMainScreen extends StatelessWidget {
  final AppFlowState flowState;
  const AppMainScreen({super.key, required this.flowState});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Alkalmazás'),
        actions: [
          IconButton(
            icon: const Icon(Icons.family_restroom),
            tooltip: 'Vissza a Szülői képernyőre',
            onPressed: () => Navigator.popUntil(
              context,
              (route) => route.settings.name == AppRoutes.parent || route.isFirst,
            ),
          ),
        ],
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('Aktuális évszak: ${flowState.selectedSeason}'),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: () => Navigator.pushNamed(context, AppRoutes.seasonSelect),
              child: const Text('Évszak kiválasztása'),
            ),
          ],
        ),
      ),
    );
  }
}