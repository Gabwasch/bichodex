import 'dart:io';

import 'package:flutter/material.dart';

import '../models/capture.dart';
import 'capture_screen.dart';
import 'detail_screen.dart';

/// Tela inicial: a coleção pessoal em grade de pixel art.
class CollectionScreen extends StatefulWidget {
  const CollectionScreen({super.key});

  @override
  State<CollectionScreen> createState() => _CollectionScreenState();
}

class _CollectionScreenState extends State<CollectionScreen> {
  final _repo = CaptureRepository();
  late Future<List<Capture>> _future;

  @override
  void initState() {
    super.initState();
    _future = _repo.load();
  }

  void _reload() => setState(() => _future = _repo.load());

  Future<void> _startCapture() async {
    // Explicação clara antes de pedir a câmera (consentimento informado).
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Capturar um bicho'),
        content: const Text(
          'A câmera é usada só para fotografar o animal, planta ou flor à sua '
          'frente. A foto fica salva no seu aparelho, na sua coleção pessoal.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Agora não'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Abrir câmera'),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;

    final captured = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => const CaptureScreen()),
    );
    if (captured == true) _reload();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Minha coleção')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _startCapture,
        icon: const Icon(Icons.photo_camera),
        label: const Text('Capturar'),
      ),
      body: FutureBuilder<List<Capture>>(
        future: _future,
        builder: (context, snap) {
          if (snap.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          final items = snap.data ?? [];
          if (items.isEmpty) return const _EmptyState();

          return GridView.builder(
            padding: const EdgeInsets.all(12),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              crossAxisSpacing: 8,
              mainAxisSpacing: 8,
            ),
            itemCount: items.length,
            itemBuilder: (context, i) {
              final c = items[i];
              return GestureDetector(
                onTap: () async {
                  await Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => DetailScreen(capture: c)),
                  );
                  _reload();
                },
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.file(
                    File(c.pixelPath),
                    fit: BoxFit.cover,
                    // Mantém os pixels nítidos (sem suavização).
                    filterQuality: FilterQuality.none,
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.pets, size: 72),
            const SizedBox(height: 16),
            Text(
              'Sua coleção está vazia',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            const Text(
              'Toque em Capturar para fotografar um bicho, planta ou flor. '
              'Ele vira pixel art e entra aqui.',
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
