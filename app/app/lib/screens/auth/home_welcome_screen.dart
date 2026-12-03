import 'package:flutter/material.dart';
import '../../routes/app_routes.dart';

class HomeWelcomeScreen extends StatelessWidget {
  const HomeWelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Kezdőlap')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text(
                'Új felhasználó?',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 32),
              SizedBox(
                width: 240,
                height: 56,
                child: FilledButton(
                  onPressed: () => Navigator.pushNamed(context, AppRoutes.login),
                  child: const Text('NEM – Bejelentkezés'),
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: 240,
                height: 56,
                child: OutlinedButton(
                  onPressed: () => Navigator.pushNamed(context, AppRoutes.register),
                  child: const Text('IGEN – Regisztráció'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}