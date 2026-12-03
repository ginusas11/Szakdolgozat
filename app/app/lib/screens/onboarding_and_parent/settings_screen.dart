import 'package:flutter/material.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Beállítások')),
      body: ListView(
        children: const [
          ListTile(
            leading: Icon(Icons.volume_up),
            title: Text('Hangok és visszajelzések'),
            subtitle: Text('Visszajelző hangok beállítása'),
          ),
          ListTile(
            leading: Icon(Icons.storage),
            title: Text('Lokális adatbázis (SQLite) és szinkronizáció'),
            subtitle: Text('Helyi tárolás és felhős mentés állapota'),
          ),
        ],
      ),
    );
  }
}