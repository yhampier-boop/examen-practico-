import 'dart:typed_data';

import 'package:dartz/dartz.dart';

import '../../../../core/errors/failures.dart';
import '../repositories/image_analysis_repository.dart';

class AskAboutImageParams {
  final Uint8List imageBytes;
  final String question;

  const AskAboutImageParams({
    required this.imageBytes,
    required this.question,
  });
}

class AskAboutImageUseCase {
  final ImageAnalysisRepository repository;

  const AskAboutImageUseCase(this.repository);

  Stream<Either<Failure, String>> call(AskAboutImageParams params) {
    return repository.askAboutImage(
      imageBytes: params.imageBytes,
      question: params.question,
    );
  }
}
