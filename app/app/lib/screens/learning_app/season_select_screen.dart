import 'package:flutter/material.dart';
import '../../models/app_flow_state.dart';
import '../../routes/app_routes.dart';

class SeasonSelectScreen extends StatelessWidget {
  final AppFlowState flowState;
  const SeasonSelectScreen({super.key, required this.flowState});

  final List<String> seasons = const ['Tavasz', 'Nyár', 'Ősz', 'Tél'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Évszak kiválasztása')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: seasons.map((s) {
                final selected = flowState.selectedSeason == s;
                return ChoiceChip(
                  label: Text(s),
                  selected: selected,
                  onSelected: (_) {
                    flowState.selectedSeason = s;
                    (context as Element).markNeedsBuild();
                  },
                );
              }).toList(),
            ),
            const Spacer(),
            FilledButton.icon(
              onPressed: () => Navigator.pushNamed(context, AppRoutes.indoorHome),
              icon: const Icon(Icons.home),
              label: const Text('Házikó'),
              style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(56)),
            ),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: () => Navigator.pushNamed(context, AppRoutes.outdoorPlaces),
              icon: const Icon(Icons.park),
              label: const Text('Kint'),
              style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(56)),
            ),
          ],
        ),
      ),
    );
  }
}