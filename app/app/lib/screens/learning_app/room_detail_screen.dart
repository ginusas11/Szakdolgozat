import 'package:flutter/material.dart';
import '../../routes/app_routes.dart';

class RoomDetailScreen extends StatelessWidget {
  const RoomDetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final roomName = ModalRoute.of(context)?.settings.arguments as String? ?? 'Szoba';
    final isLivingRoom = roomName == 'Nappali';

    return Scaffold(
      appBar: AppBar(title: Text(roomName)),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              '$roomName – otthoni feladatok',
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            const Text('Ide kerülnek az adott szobához tartozó feladatok (pl. fogmosás, fésülködés stb.).'),
            if (isLivingRoom) ...[
              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: () => Navigator.pushNamed(context, AppRoutes.games),
                icon: const Icon(Icons.sports_esports),
                label: const Text('Tovább a Játékokhoz'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}