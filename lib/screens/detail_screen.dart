import 'dart:io';

import 'package:flutter/material.dart';

import '../models/capture.dart';

/// Detalhe de uma captura: alterna entre pixel art e a mídia original,
/// e permite remover da coleção.
class DetailScreen extends StatefulWidget {
  final Capture capture;
  const DetailScreen({super.key, required this.capture});

  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  final _repo = CaptureRepository();
  bool _showOriginal = false;

  Future<void> _delete() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Remover da coleção?'),
        content: const Text(
          'A foto original e a pixel art serão apagadas do aparelho.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Remover'),
          ),
        ],
      ),
    );
    if (ok == true) {
      await _repo.delete(widget.capture);
      if (mounted) Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.capture;
    final file = _showOriginal ? File(c.originalPath) : File(c.pixelPath);
    return Scaffold(
      appBar: AppBar(
        title: Text(c.label ?? 'Descoberta'),
        actions: [
          IconButton(
            onPressed: _delete,
            icon: const Icon(Icons.delete_outline),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: Container(
              color: Colors.black,
              width: double.infinity,
              child: Image.file(
                file,
                fit: BoxFit.contain,
                filterQuality:
                    _showOriginal ? FilterQuality.low : FilterQuality.none,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                SegmentedButton<bool>(
                  segments: const [
                    ButtonSegment(
                      value: false,
                      label: Text('Pixel art'),
                      icon: Icon(Icons.grid_on),
                    ),
                    ButtonSegment(
                      value: true,
                      label: Text('Original'),
                      icon: Icon(Icons.image),
                    ),
                  ],
                  selected: {_showOriginal},
                  onSelectionChanged: (s) =>
                      setState(() => _showOriginal = s.first),
                ),
                const SizedBox(height: 12),
                Text(
                  'Capturado em '
                  '${c.createdAt.day.toString().padLeft(2, '0')}/'
                  '${c.createdAt.month.toString().padLeft(2, '0')}/'
                  '${c.createdAt.year}',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
