import 'package:flutter/material.dart';

class OutdoorPlacesScreen extends StatelessWidget {
  const OutdoorPlacesScreen({super.key});

  final List<String> places = const [
    'Orvos',
    'Kórház',
    'Iskola / Óvoda',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Kint – Helyszínek')),
      body: ListView.separated(
        padding: const EdgeInsets.all(20),
        itemCount: places.length,
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          return Card(
            child: ListTile(
              leading: const Icon(Icons.place),
              title: Text(places[index]),
              subtitle: const Text('Helyszínhez kapcsolódó felkészítő tartalmak'),
            ),
          );
        },
      ),
    );
  }
}