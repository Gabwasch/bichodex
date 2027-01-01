import 'dart:io';

import 'package:image/image.dart' as img;

/// Converte uma foto real em uma versão "pixel art" de forma algorítmica
/// (sem IA): recorte quadrado -> redução para uma grade pequena ->
/// quantização de paleta -> ampliação com vizinho-mais-próximo.
///
/// Tudo acontece no próprio aparelho, sem enviar a imagem para fora.
class Pixelizer {
  static Future<File> generate(
    File source, {
    int grid = 96, // resolução do pixel art (quanto menor, mais "blocado")
    int colors = 24, // tamanho da paleta (dá o visual retrô)
    int upscale = 8, // fator de ampliação final (pixels nítidos)
  }) async {
    final decoded = img.decodeImage(await source.readAsBytes());
    if (decoded == null) {
      throw Exception('Não foi possível ler a imagem capturada.');
    }

    // 1. Recorte quadrado central -> enquadramento consistente na coleção.
    final side = decoded.width < decoded.height ? decoded.width : decoded.height;
    final square = img.copyCrop(
      decoded,
      x: (decoded.width - side) ~/ 2,
      y: (decoded.height - side) ~/ 2,
      width: side,
      height: side,
    );

    // 2. Reduz para a grade pequena (média suaviza antes de "blocar").
    final small = img.copyResize(
      square,
      width: grid,
      height: grid,
      interpolation: img.Interpolation.average,
    );

    // 3. Quantiza a paleta de cores (ar retrô).
    final quantized = img.quantize(small, numberOfColors: colors);

    // 4. Amplia de volta sem suavizar -> pixels quadrados e nítidos.
    final big = img.copyResize(
      quantized,
      width: grid * upscale,
      height: grid * upscale,
      interpolation: img.Interpolation.nearest,
    );

    final out = File('${source.path}.pixel.png');
    await out.writeAsBytes(img.encodePng(big));
    return out;
  }
}
