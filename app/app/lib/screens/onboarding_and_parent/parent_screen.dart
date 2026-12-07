import 'package:flutter/material.dart';
import '../../models/app_flow_state.dart';
import '../../routes/app_routes.dart';

class ParentScreen extends StatelessWidget {
  final AppFlowState flowState;
  const ParentScreen({super.key, required this.flowState});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Szülői képernyő')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              child: ListTile(
                leading: const Icon(Icons.sort),
                title: const Text('Gyermek sorrendisége'),
                subtitle: const Text(
                  'Feladatok és modulok sorrendjének beállítása',
                ),
                onTap: () => Navigator.pushNamed(context, AppRoutes.childSequence),
              ),
            ),
            const SizedBox(height: 12),
            Card(
              child: ListTile(
                leading: const Icon(Icons.settings),
                title: const Text('Beállítások'),
                subtitle: const Text(
                  'Profil, hangok, megjelenítés és szinkronizáció',
                ),
                onTap: () => Navigator.pushNamed(context, AppRoutes.settings),
              ),
            ),
            const SizedBox(height: 12),
            Card(
              child: ListTile(
                leading: const Icon(Icons.calendar_today),
                title: const Text('Napirend és PECS szerkesztő'),
                subtitle: const Text(
                  'Sablonok, időpontok, X perces értesítések és saját fotók',
                ),
                onTap: () =>
                    Navigator.pushNamed(context, AppRoutes.scheduleEditor),
              ),
            ),
            const Spacer(),
            FilledButton.icon(
              onPressed: () => Navigator.pushNamed(context, AppRoutes.learningApp),
              icon: const Icon(Icons.play_arrow),
              label: const Text('Mehet a tanulás (Alkalmazás)'),
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(56),
              ),
            ),
          ],
        ),
      ),
    );
  }
}