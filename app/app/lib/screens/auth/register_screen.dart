import 'package:flutter/material.dart';
import '../../routes/app_routes.dart';

class RegisterScreen extends StatelessWidget {
  const RegisterScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Regisztráció')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const TextField(decoration: InputDecoration(labelText: 'Szülő neve')),
            const SizedBox(height: 12),
            const TextField(decoration: InputDecoration(labelText: 'E-mail cím')),
            const SizedBox(height: 12),
            const TextField(
              decoration: InputDecoration(labelText: 'Jelszó'),
              obscureText: true,
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: () => Navigator.pushReplacementNamed(context, AppRoutes.welcome),
              child: const Text('Regisztráció befejezése'),
            ),
            TextButton(
              onPressed: () => Navigator.pushReplacementNamed(context, AppRoutes.login),
              child: const Text('Van már fiókom? Bejelentkezés'),
            ),
          ],
        ),
      ),
    );
  }
}