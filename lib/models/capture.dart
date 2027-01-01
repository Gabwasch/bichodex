import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Um registro da coleção: a mídia original + a versão pixel art.
class Capture {
  final String id;
  final String originalPath;
  final String pixelPath;
  final DateTime createdAt;

  /// Rótulo manual opcional. A identificação automática de espécie
  /// (API externa) entra na Etapa 1.
  final String? label;

  Capture({
    required this.id,
    required this.originalPath,
    required this.pixelPath,
    required this.createdAt,
    this.label,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'originalPath': originalPath,
        'pixelPath': pixelPath,
        'createdAt': createdAt.toIso8601String(),
        'label': label,
      };

  factory Capture.fromJson(Map<String, dynamic> j) => Capture(
        id: j['id'] as String,
        originalPath: j['originalPath'] as String,
        pixelPath: j['pixelPath'] as String,
        createdAt: DateTime.parse(j['createdAt'] as String),
        label: j['label'] as String?,
      );
}

/// Persistência simples e 100% local da coleção: as mídias ficam no
/// diretório privado do app e um manifesto JSON indexa os registros.
/// A Etapa 0 não tem backend nem nuvem.
class CaptureRepository {
  static const _manifestName = 'captures.json';

  Future<Directory> _dir() => getApplicationDocumentsDirectory();

  Future<File> _manifest() async =>
      File(p.join((await _dir()).path, _manifestName));

  Future<List<Capture>> load() async {
    final f = await _manifest();
    if (!await f.exists()) return [];
    try {
      final list = jsonDecode(await f.readAsString()) as List<dynamic>;
      return list
          .map((e) => Capture.fromJson(e as Map<String, dynamic>))
          .toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    } catch (_) {
      return [];
    }
  }

  Future<void> _saveAll(List<Capture> items) async {
    final f = await _manifest();
    await f.writeAsString(jsonEncode(items.map((e) => e.toJson()).toList()));
  }

  /// Importa a foto capturada para o diretório do app e guarda ambas as mídias.
  Future<Capture> add({
    required File originalTemp,
    required File pixel,
    String? label,
  }) async {
    final dir = await _dir();
    final id = DateTime.now().microsecondsSinceEpoch.toString();
    final originalDest =
        File(p.join(dir.path, 'orig_$id${p.extension(originalTemp.path)}'));
    final pixelDest = File(p.join(dir.path, 'pixel_$id.png'));
    await originalTemp.copy(originalDest.path);
    await pixel.copy(pixelDest.path);

    final capture = Capture(
      id: id,
      originalPath: originalDest.path,
      pixelPath: pixelDest.path,
      createdAt: DateTime.now(),
      label: label,
    );
    final all = await load();
    all.insert(0, capture);
    await _saveAll(all);
    return capture;
  }

  Future<void> delete(Capture c) async {
    for (final path in [c.originalPath, c.pixelPath]) {
      final f = File(path);
      if (await f.exists()) await f.delete();
    }
    final all = await load();
    all.removeWhere((e) => e.id == c.id);
    await _saveAll(all);
  }
}
