import 'dart:io';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';

import '../models/capture.dart';
import '../services/pixelizer.dart';

/// Abre a câmera, tira a foto, gera a pixel art e salva na coleção.
class CaptureScreen extends StatefulWidget {
  const CaptureScreen({super.key});

  @override
  State<CaptureScreen> createState() => _CaptureScreenState();
}

class _CaptureScreenState extends State<CaptureScreen> {
  CameraController? _controller;
  Future<void>? _initFuture;
  final _repo = CaptureRepository();
  bool _processing = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _initFuture = _setup();
  }

  Future<void> _setup() async {
    try {
      final cameras = await availableCameras();
      if (cameras.isEmpty) {
        setState(() => _error = 'Nenhuma câmera encontrada neste aparelho.');
        return;
      }
      final back = cameras.firstWhere(
        (c) => c.lensDirection == CameraLensDirection.back,
        orElse: () => cameras.first,
      );
      final controller = CameraController(
        back,
        ResolutionPreset.high,
        enableAudio: false,
      );
      await controller.initialize();
      if (!mounted) return;
      setState(() => _controller = controller);
    } on CameraException catch (e) {
      setState(() =>
          _error = 'Não foi possível abrir a câmera: ${e.description ?? e.code}');
    }
  }

  Future<void> _capture() async {
    final controller = _controller;
    if (controller == null || _processing) return;
    setState(() => _processing = true);
    try {
      final shot = await controller.takePicture();
      final pixel = await Pixelizer.generate(File(shot.path));
      await _repo.add(originalTemp: File(shot.path), pixel: pixel);
      if (!mounted) return;
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _processing = false;
        _error = 'Falha ao processar a captura: $e';
      });
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(title: const Text('Capturar')),
      body: FutureBuilder<void>(
        future: _initFuture,
        builder: (context, _) {
          if (_error != null) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(_error!, textAlign: TextAlign.center),
              ),
            );
          }
          final controller = _controller;
          if (controller == null) {
            return const Center(child: CircularProgressIndicator());
          }
          return Stack(
            alignment: Alignment.bottomCenter,
            children: [
              Center(child: CameraPreview(controller)),
              Padding(
                padding: const EdgeInsets.only(bottom: 32),
                child: _processing
                    ? const Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          CircularProgressIndicator(),
                          SizedBox(height: 12),
                          Text('Transformando em pixel art...'),
                        ],
                      )
                    : FloatingActionButton.large(
                        onPressed: _capture,
                        child: const Icon(Icons.camera),
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}
