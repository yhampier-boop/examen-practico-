import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dartz/dartz.dart';
import 'package:uuid/uuid.dart';

import '../../../../core/errors/failures.dart';
import '../../domain/entities/chat_message_entity.dart';
import '../../domain/repositories/ai_chat_repository.dart';
import '../datasources/gemini_datasource.dart';
import '../models/chat_message_model.dart';

class AiChatRepositoryImpl implements AiChatRepository {
  final GeminiDataSource gemini;
  final FirebaseFirestore firestore;
  final Uuid uuid;

  AiChatRepositoryImpl({
    required this.gemini,
    required this.firestore,
    Uuid? uuid,
  }) : uuid = uuid ?? const Uuid();

  @override
  Stream<Either<Failure, String>> sendMessageStreaming({
    required String message,
    String? productContext,
  }) async* {
    try {
      final stream = gemini.sendMessageStreaming(
        message: message,
        productContext: productContext,
      );

      await for (final chunk in stream) {
        yield Right<Failure, String>(chunk);
      }
    } catch (e) {
      yield Left<Failure, String>(
        AiChatFailure(message: e.toString()),
      );
    }
  }

  @override
  Future<Either<Failure, ChatMessageEntity>> sendMessage({
    required String message,
    String? productContext,
  }) async {
    try {
      final response = await gemini.sendMessage(
        message: message,
        productContext: productContext,
      );

      return Right<Failure, ChatMessageEntity>(
        ChatMessageModel(
          id: uuid.v4(),
          text: response,
          role: MessageRole.model,
          timestamp: DateTime.now(),
          productId: productContext,
        ),
      );
    } catch (e) {
      return Left<Failure, ChatMessageEntity>(
        AiChatFailure(message: e.toString()),
      );
    }
  }

  @override
  Future<Either<Failure, List<ChatMessageEntity>>> getChatHistory(
    String userId,
  ) async {
    try {
      final snap = await firestore
          .collection('users')
          .doc(userId)
          .collection('chat_history')
          .orderBy('timestamp', descending: false)
          .limit(50)
          .get();

      final messages = snap.docs.map(ChatMessageModel.fromFirestore).toList();

      return Right<Failure, List<ChatMessageEntity>>(messages);
    } catch (e) {
      return Left<Failure, List<ChatMessageEntity>>(
        FirestoreHistoryFailure(message: e.toString()),
      );
    }
  }

  @override
  Future<Either<Failure, Unit>> saveMessage({
    required String userId,
    required ChatMessageEntity message,
  }) async {
    try {
      final model = ChatMessageModel(
        id: message.id,
        text: message.text,
        role: message.role,
        timestamp: message.timestamp,
        isStreaming: message.isStreaming,
        productId: message.productId,
      );

      await firestore
          .collection('users')
          .doc(userId)
          .collection('chat_history')
          .doc(message.id)
          .set(model.toFirestore());

      return const Right<Failure, Unit>(unit);
    } catch (e) {
      return Left<Failure, Unit>(
        FirestoreHistoryFailure(message: e.toString()),
      );
    }
  }

  @override
  void resetSession() {
    gemini.resetSession();
  }
}