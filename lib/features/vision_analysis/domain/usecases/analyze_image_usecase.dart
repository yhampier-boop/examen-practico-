import 'dart:typed_data';

import 'package:dartz/dartz.dart';

import '../../../../core/errors/failures.dart';
import '../entities/craft_analysis_entity.dart';
import '../repositories/image_analysis_repository.dart';

class AnalyzeImageParams {
  final Uint8List imageBytes;
  final AnalysisMode mode;
  final String? productContext;

  const AnalyzeImageParams({
    required this.imageBytes,
    required this.mode,
    this.productContext,
  });
}

class AnalyzeImageUseCase {
  final ImageAnalysisRepository repository;

  const AnalyzeImageUseCase(this.repository);

  Stream<Either<Failure, String>> call(AnalyzeImageParams params) {
    return repository.analyzeImage(
      imageBytes: params.imageBytes,
      mode: params.mode,
      productContext: params.productContext,
    );
  }
}
