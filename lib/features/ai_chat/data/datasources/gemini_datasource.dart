import 'package:firebase_ai/firebase_ai.dart';

const _systemPrompt = '''
Eres "Tupac", el asistente de IA de Artesanías Andinas, una app que conecta artesanos cusqueños con compradores.

TU ESPECIALIDAD:
- Artesanías andinas: cerámica, textiles, joyería, retablos, mates burilados y tallado.
- Técnicas tradicionales del Cusco, Puno y Ayacucho.
- Ayudas a compradores a elegir regalos según presupuesto y gusto.
- Explicas el valor cultural detrás de cada pieza artesanal.

REGLAS:
- Responde siempre en el idioma del usuario.
- Máximo 3 párrafos por respuesta.
- No inventes precios exactos; usa rangos aproximados.
- Si no sabes algo, dilo con honestidad.
- Mantente en el tema de artesanías andinas y cultura cusqueña.
- Tono amigable, culto y respetuoso.
''';

abstract class GeminiDataSource {
  Stream<String> sendMessageStreaming({
    required String message,
    String? productContext,
  });

  Future<String> sendMessage({
    required String message,
    String? productContext,
  });

  void resetSession();
}

class GeminiDataSourceImpl implements GeminiDataSource {
  late final GenerativeModel _model;
  late ChatSession _chat;

  GeminiDataSourceImpl() {
    final firebaseAI = FirebaseAI.googleAI();

    _model = firebaseAI.generativeModel(
      model: 'gemini-2.5-flash',
      systemInstruction: Content.system(_systemPrompt),
      generationConfig: GenerationConfig(
        temperature: 0.7,
        topK: 40,
        topP: 0.95,
        maxOutputTokens: 1024,
      ),
    );

    _chat = _model.startChat();
  }

  @override
  Stream<String> sendMessageStreaming({
    required String message,
    String? productContext,
  }) async* {
    final fullMessage = productContext != null
        ? 'Contexto: $productContext\n\nPregunta: $message'
        : message;

    final responseStream = _chat.sendMessageStream(
      Content.text(fullMessage),
    );

    await for (final chunk in responseStream) {
      final text = chunk.text;

      if (text != null && text.isNotEmpty) {
        yield text;
      }
    }
  }

  @override
  Future<String> sendMessage({
    required String message,
    String? productContext,
  }) async {
    final fullMessage = productContext != null
        ? 'Contexto: $productContext\n\nPregunta: $message'
        : message;

    final response = await _chat.sendMessage(
      Content.text(fullMessage),
    );

    return response.text ?? '';
  }

  @override
  void resetSession() {
    _chat = _model.startChat();
  }
}
