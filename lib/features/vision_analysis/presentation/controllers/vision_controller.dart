import 'dart:io';
import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../../../core/di/injection_container.dart';
import '../../data/datasources/vision_datasource.dart';
import '../../data/repositories/image_analysis_repository_impl.dart';
import '../../domain/entities/craft_analysis_entity.dart';
import '../../domain/repositories/image_analysis_repository.dart';
import '../../domain/usecases/analyze_image_usecase.dart';
import '../../domain/usecases/ask_about_image_usecase.dart';

class VisionState {
  final CraftAnalysisEntity? analysis;
  final bool isAnalyzing;
  final String? error;

  const VisionState({
    this.analysis,
    this.isAnalyzing = false,
    this.error,
  });

  VisionState copyWith({
    CraftAnalysisEntity? analysis,
    bool? isAnalyzing,
    String? error,
  }) {
    return VisionState(
      analysis: analysis ?? this.analysis,
      isAnalyzing: isAnalyzing ?? this.isAnalyzing,
      error: error,
    );
  }
}

class VisionNotifier extends StateNotifier<VisionState> {
  final AnalyzeImageUseCase analyze;
  final AskAboutImageUseCase ask;
  final ImageAnalysisRepository repository;
  final Uuid uuid;

  VisionNotifier({
    required this.analyze,
    required this.ask,
    required this.repository,
    Uuid? uuid,
  })  : uuid = uuid ?? const Uuid(),
        super(const VisionState());

  Future<Uint8List> _readImageBytes(String imagePath) async {
    final file = File(imagePath);

    if (!await file.exists()) {
      throw Exception('La imagen no existe en esta ruta: $imagePath');
    }

    final bytes = await file.readAsBytes();

    if (bytes.isEmpty) {
      throw Exception('La imagen está vacía o no se pudo leer.');
    }

    return bytes;
  }

  Future<void> analyzeImage({
    required String imagePath,
    required AnalysisMode mode,
    String? productContext,
    String? userId,
  }) async {
    try {
      state = state.copyWith(isAnalyzing: true, error: null);

      final bytes = await _readImageBytes(imagePath);

      final initialAnalysis = CraftAnalysisEntity(
        id: uuid.v4(),
        imagePath: imagePath,
        analysisText: 'Preparando imagen para Gemini Vision...',
        mode: mode,
        analyzedAt: DateTime.now(),
        isStreaming: true,
      );

      state = state.copyWith(analysis: initialAnalysis);

      String accumulated = '';

      final params = AnalyzeImageParams(
        imageBytes: bytes,
        mode: mode,
        productContext: productContext,
      );

      await for (final chunk in analyze(params)) {
        chunk.fold(
          (failure) {
            state = state.copyWith(
              analysis: initialAnalysis.copyWith(
                analysisText: 'Error: ${failure.message}',
                isStreaming: false,
              ),
              isAnalyzing: false,
              error: failure.message,
            );
          },
          (token) {
            accumulated += token;

            state = state.copyWith(
              analysis: initialAnalysis.copyWith(
                analysisText: accumulated,
              ),
            );
          },
        );
      }

      if (accumulated.trim().isEmpty) {
        throw Exception(
          'Gemini no devolvió texto. Revisa Firebase AI Logic, internet o permisos del proyecto.',
        );
      }

      final completedAnalysis = initialAnalysis.copyWith(
        analysisText: accumulated,
        isStreaming: false,
      );

      state = state.copyWith(
        analysis: completedAnalysis,
        isAnalyzing: false,
      );

      if (userId != null && accumulated.trim().isNotEmpty) {
        await repository.saveAnalysis(
          userId: userId,
          analysis: completedAnalysis,
        );
      }
    } catch (e) {
      final errorAnalysis = CraftAnalysisEntity(
        id: uuid.v4(),
        imagePath: imagePath,
        analysisText: 'Error al analizar la imagen:\n\n$e',
        mode: mode,
        analyzedAt: DateTime.now(),
        isStreaming: false,
      );

      state = state.copyWith(
        analysis: errorAnalysis,
        isAnalyzing: false,
        error: e.toString(),
      );
    }
  }

  Future<void> askAboutImage({
    required String imagePath,
    required String question,
    String? userId,
  }) async {
    if (question.trim().isEmpty) return;

    try {
      state = state.copyWith(isAnalyzing: true, error: null);

      final bytes = await _readImageBytes(imagePath);

      final initialAnalysis = CraftAnalysisEntity(
        id: uuid.v4(),
        imagePath: imagePath,
        analysisText: 'Enviando pregunta a Gemini Vision...',
        mode: AnalysisMode.custom,
        analyzedAt: DateTime.now(),
        isStreaming: true,
        customQuestion: question.trim(),
      );

      state = state.copyWith(analysis: initialAnalysis);

      String accumulated = '';

      final params = AskAboutImageParams(
        imageBytes: bytes,
        question: question.trim(),
      );

      await for (final chunk in ask(params)) {
        chunk.fold(
          (failure) {
            state = state.copyWith(
              analysis: initialAnalysis.copyWith(
                analysisText: 'Error: ${failure.message}',
                isStreaming: false,
              ),
              isAnalyzing: false,
              error: failure.message,
            );
          },
          (token) {
            accumulated += token;

            state = state.copyWith(
              analysis: initialAnalysis.copyWith(
                analysisText: accumulated,
              ),
            );
          },
        );
      }

      if (accumulated.trim().isEmpty) {
        throw Exception('Gemini no devolvió respuesta para la pregunta.');
      }

      final completedAnalysis = initialAnalysis.copyWith(
        analysisText: accumulated,
        isStreaming: false,
      );

      state = state.copyWith(
        analysis: completedAnalysis,
        isAnalyzing: false,
      );

      if (userId != null && accumulated.trim().isNotEmpty) {
        await repository.saveAnalysis(
          userId: userId,
          analysis: completedAnalysis,
        );
      }
    } catch (e) {
      state = state.copyWith(
        isAnalyzing: false,
        error: e.toString(),
      );
    }
  }

  void reset() {
    state = const VisionState();
  }
}

void _ensureVisionDependenciesRegistered() {
  if (!sl.isRegistered<VisionDataSource>()) {
    sl.registerLazySingleton<VisionDataSource>(
      () => VisionDataSourceImpl(),
    );
  }

  if (!sl.isRegistered<ImageAnalysisRepository>()) {
    sl.registerLazySingleton<ImageAnalysisRepository>(
      () => ImageAnalysisRepositoryImpl(
        vision: sl<VisionDataSource>(),
        firestore: FirebaseFirestore.instance,
      ),
    );
  }

  if (!sl.isRegistered<AnalyzeImageUseCase>()) {
    sl.registerLazySingleton<AnalyzeImageUseCase>(
      () => AnalyzeImageUseCase(sl<ImageAnalysisRepository>()),
    );
  }

  if (!sl.isRegistered<AskAboutImageUseCase>()) {
    sl.registerLazySingleton<AskAboutImageUseCase>(
      () => AskAboutImageUseCase(sl<ImageAnalysisRepository>()),
    );
  }
}

final visionProvider =
    StateNotifierProvider.autoDispose<VisionNotifier, VisionState>(
  (ref) {
    _ensureVisionDependenciesRegistered();

    return VisionNotifier(
      analyze: sl<AnalyzeImageUseCase>(),
      ask: sl<AskAboutImageUseCase>(),
      repository: sl<ImageAnalysisRepository>(),
    );
  },
);