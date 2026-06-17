import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../../../core/di/injection_container.dart';
import '../../domain/entities/chat_message_entity.dart';
import '../../domain/repositories/ai_chat_repository.dart';
import '../../domain/usecases/get_chat_history_usecase.dart';
import '../../domain/usecases/send_message_usecase.dart';

class ChatState {
  final List<ChatMessageEntity> messages;
  final bool isLoading;
  final String? error;

  const ChatState({
    this.messages = const [],
    this.isLoading = false,
    this.error,
  });

  ChatState copyWith({
    List<ChatMessageEntity>? messages,
    bool? isLoading,
    String? error,
  }) {
    return ChatState(
      messages: messages ?? this.messages,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

class ChatNotifier extends StateNotifier<ChatState> {
  final SendMessageStreamingUseCase sendStreaming;
  final GetChatHistoryUseCase getHistory;
  final Uuid uuid;

  ChatNotifier({
    required this.sendStreaming,
    required this.getHistory,
    Uuid? uuid,
  })  : uuid = uuid ?? const Uuid(),
        super(const ChatState());

  Future<void> loadHistory(String userId) async {
    state = state.copyWith(isLoading: true, error: null);

    final result = await getHistory(userId);

    result.fold(
      (failure) {
        state = state.copyWith(
          isLoading: false,
          error: failure.message,
        );
      },
      (messages) {
        state = state.copyWith(
          messages: messages,
          isLoading: false,
          error: null,
        );
      },
    );
  }

  bool _isLowPriceQuestion(String text) {
    final query = text.toLowerCase();

    return query.contains('precio bajo') ||
        query.contains('precios bajos') ||
        query.contains('más bajo') ||
        query.contains('mas bajo') ||
        query.contains('menor precio') ||
        query.contains('barato') ||
        query.contains('baratos') ||
        query.contains('económico') ||
        query.contains('economico') ||
        query.contains('económicos') ||
        query.contains('economicos') ||
        query.contains('más barato') ||
        query.contains('mas barato');
  }

  double _toDouble(dynamic value) {
    if (value == null) return 0;

    if (value is int) return value.toDouble();

    if (value is double) return value;

    if (value is num) return value.toDouble();

    return double.tryParse(value.toString()) ?? 0;
  }

  Future<String?> _buildLowPriceProductsContext() async {
    try {
      final snapshot = await FirebaseFirestore.instance
          .collection('productos')
          .orderBy('precio')
          .limit(5)
          .get();

      if (snapshot.docs.isEmpty) {
        return '''
CATÁLOGO REAL DE PRODUCTOS:
Actualmente no hay productos registrados en Firestore.
''';
      }

      final buffer = StringBuffer();

      buffer.writeln('''
CATÁLOGO REAL DE PRODUCTOS MÁS BARATOS:
Usa SOLO esta información real del catálogo para responder.
No inventes productos, precios, artesanos ni stock.
Si el usuario pide precios bajos, recomienda estos productos ordenados de menor a mayor precio.
''');

      for (int i = 0; i < snapshot.docs.length; i++) {
        final data = snapshot.docs[i].data();

        final nombre = data['nombre']?.toString() ?? 'Sin nombre';
        final categoria = data['categoria']?.toString() ?? 'Sin categoría';
        final artesano = data['artesano']?.toString() ?? 'Sin artesano';
        final origen = data['origen']?.toString() ?? 'Sin origen';
        final stock = data['stock']?.toString() ?? '0';
        final precio = _toDouble(data['precio']).toStringAsFixed(2);

        buffer.writeln('''
${i + 1}. Producto: $nombre
   Categoría: $categoria
   Precio: S/. $precio
   Stock: $stock
   Artesano: $artesano
   Origen: $origen
''');
      }

      buffer.writeln('''
INSTRUCCIÓN PARA TUPAC:
Responde al usuario mostrando estos productos como opciones económicas.
Menciona nombre, precio, artesano y origen.
Mantén una respuesta breve, amable y útil.
''');

      return buffer.toString();
    } catch (e) {
      return '''
No se pudo leer el catálogo real de productos desde Firestore.
Error: $e
''';
    }
  }

  Future<void> sendMessage({
    required String text,
    String? productContext,
  }) async {
    final cleanText = text.trim();

    if (cleanText.isEmpty) return;

    final userMessage = ChatMessageEntity(
      id: uuid.v4(),
      text: cleanText,
      role: MessageRole.user,
      timestamp: DateTime.now(),
      productId: productContext,
    );

    final modelMessageId = uuid.v4();

    final modelMessage = ChatMessageEntity(
      id: modelMessageId,
      text: '',
      role: MessageRole.model,
      timestamp: DateTime.now(),
      isStreaming: true,
      productId: productContext,
    );

    state = state.copyWith(
      messages: [
        ...state.messages,
        userMessage,
        modelMessage,
      ],
      isLoading: true,
      error: null,
    );

    String? finalContext = productContext;

    if (_isLowPriceQuestion(cleanText)) {
      finalContext = await _buildLowPriceProductsContext();
    }

    String accumulated = '';

    final params = SendMessageParams(
      message: cleanText,
      productContext: finalContext,
    );

    await for (final chunk in sendStreaming(params)) {
      chunk.fold(
        (failure) {
          final updatedMessages = state.messages.map((message) {
            if (message.id == modelMessageId) {
              return message.copyWith(
                text: 'Error: ${failure.message}',
                isStreaming: false,
              );
            }

            return message;
          }).toList();

          state = state.copyWith(
            messages: updatedMessages,
            isLoading: false,
            error: failure.message,
          );
        },
        (token) {
          accumulated += token;

          final updatedMessages = state.messages.map((message) {
            if (message.id == modelMessageId) {
              return message.copyWith(text: accumulated);
            }

            return message;
          }).toList();

          state = state.copyWith(
            messages: updatedMessages,
            error: null,
          );
        },
      );
    }

    final finalMessages = state.messages.map((message) {
      if (message.id == modelMessageId) {
        return message.copyWith(isStreaming: false);
      }

      return message;
    }).toList();

    state = state.copyWith(
      messages: finalMessages,
      isLoading: false,
      error: null,
    );
  }

  void clearError() {
    state = state.copyWith(error: null);
  }

  void reset() {
    state = const ChatState();
    sl<AiChatRepository>().resetSession();
  }
}

final chatProvider =
    StateNotifierProvider.autoDispose<ChatNotifier, ChatState>((ref) {
  return ChatNotifier(
    sendStreaming: sl<SendMessageStreamingUseCase>(),
    getHistory: sl<GetChatHistoryUseCase>(),
  );
});