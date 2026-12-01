import 'package:flutter/material.dart';

import 'about_screen.dart';

/// Kerangka awal beranda pencari kos.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('KosFinder'),
        actions: [
          IconButton(
            icon: const Icon(Icons.info_outline),
            tooltip: 'Tentang Aplikasi',
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const AboutScreen(),
                ),
              );
            },
          ),
        ],
      ),
      body: const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text(
            'Selamat datang di KosFinder.\nDaftar kos akan ditampilkan di sini.',
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}
