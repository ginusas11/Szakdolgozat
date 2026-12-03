import 'package:flutter/material.dart';
import '../../routes/app_routes.dart';

class RoomsScreen extends StatelessWidget {
  const RoomsScreen({super.key});

  final List<String> rooms = const [
    'Nappali',
    'Fürdőszoba',
    'Hálószoba',
    'Konyha / Étkező',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Szobák')),
      body: ListView.separated(
        padding: const EdgeInsets.all(20),
        itemCount: rooms.length,
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final roomName = rooms[index];
          return Card(
            child: ListTile(
              title: Text(roomName),
              subtitle: const Text('Otthoni feladatok (pl. fogmosás, fésülködés stb.)'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.pushNamed(
                context,
                AppRoutes.roomDetail,
                arguments: roomName,
              ),
            ),
          );
        },
      ),
    );
  }
}