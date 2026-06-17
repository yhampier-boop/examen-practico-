import 'dart:typed_data';

import 'package:firebase_ai/firebase_ai.dart';

import '../../domain/entities/craft_analysis_entity.dart';

const _promptRapido = '''
Analiza esta imagen de una artesanía andina en exactamente 3 líneas:
1. TIPO: ¿Qué tipo de artesanía es? (cerámica, textil, joyería, tallado...)
2. TÉCNICA: ¿Qué técnica artesanal se usó?
3. ORIGEN: ¿De qué región andina podría ser? (Cusco, Puno, Ayacucho...)

Sé conciso y preciso. Si no puedes identificar algo, dilo honestamente.
''';

const _promptDetallado = '''
Eres un experto en artesanías andinas del Perú. Analiza esta imagen en detalle:

## Identificación
- Tipo de artesanía:
- Técnica principal:
- Materiales probables:

## Origen Cultural
- Región andina probable:
- Pueblo o comunidad artesanal:
- Período o influencia cultural (inca, colonial, contemporáneo):

## Valor y Mercado
- Rango de precio estimado para exportación en USD:
- Demanda internacional:
- Cuidados y conservación:

## Valor Cultural
- Significado simbólico o historia de esta artesanía:

Responde en español. Si no ves claramente la artesanía, pide una foto con mejor iluminación.
''';

abstract class VisionDataSource {
  Stream<String> analyzeImage({
    required Uint8List imageBytes,
    required AnalysisMode mode,
    String? productContext,
  });

  Stream<String> askAboutImage({
    required Uint8List imageBytes,
    required String question,
  });
}

class VisionDataSourceImpl implements VisionDataSource {
  late final GenerativeModel _model;

  VisionDataSourceImpl() {
    _model = FirebaseAI.googleAI().generativeModel(
      model: 'gemini-2.5-flash-lite',
      generationConfig: GenerationConfig(
        temperature: 0.4,
        topK: 32,
        topP: 0.90,
        maxOutputTokens: 1024,
      ),
    );
  }

  @override
  Stream<String> analyzeImage({
    required Uint8List imageBytes,
    required AnalysisMode mode,
    String? productContext,
  }) async* {
    String prompt =
        mode == AnalysisMode.quick ? _promptRapido : _promptDetallado;

    if (productContext != null && productContext.trim().isNotEmpty) {
      prompt = 'Contexto del producto: $productContext\n\n$prompt';
    }

    final responseStream = _model.generateContentStream([
      Content.multi([
        TextPart(prompt),
        InlineDataPart('image/jpeg', imageBytes),
      ]),
    ]);

    await for (final chunk in responseStream) {
      final text = chunk.text;

      if (text != null && text.isNotEmpty) {
        yield text;
      }
    }
  }

  @override
  Stream<String> askAboutImage({
    required Uint8List imageBytes,
    required String question,
  }) async* {
    final prompt = '''
Responde esta pregunta sobre la artesanía de la imagen:

$question

Basa tu respuesta solo en lo que ves en la imagen.
Si no puedes responder con certeza, dilo honestamente.
''';

    final responseStream = _model.generateContentStream([
      Content.multi([
        TextPart(prompt),
        InlineDataPart('image/jpeg', imageBytes),
      ]),
    ]);

    await for (final chunk in responseStream) {
      final text = chunk.text;

      if (text != null && text.isNotEmpty) {
        yield text;
      }
    }
  }
}