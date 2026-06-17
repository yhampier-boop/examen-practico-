import 'package:equatable/equatable.dart';

enum AnalysisMode {
  quick,
  detailed,
  custom,
}

class CraftAnalysisEntity extends Equatable {
  final String id;
  final String imagePath;
  final String analysisText;
  final AnalysisMode mode;
  final DateTime analyzedAt;
  final bool isStreaming;
  final String? customQuestion;
  final String? productId;

  const CraftAnalysisEntity({
    required this.id,
    required this.imagePath,
    required this.analysisText,
    required this.mode,
    required this.analyzedAt,
    this.isStreaming = false,
    this.customQuestion,
    this.productId,
  });

  bool get isComplete => analysisText.trim().isNotEmpty && !isStreaming;

  bool get hasImage => imagePath.isNotEmpty;

  bool get isQuick => mode == AnalysisMode.quick;

  CraftAnalysisEntity copyWith({
    String? analysisText,
    bool? isStreaming,
  }) {
    return CraftAnalysisEntity(
      id: id,
      imagePath: imagePath,
      analysisText: analysisText ?? this.analysisText,
      mode: mode,
      analyzedAt: analyzedAt,
      isStreaming: isStreaming ?? this.isStreaming,
      customQuestion: customQuestion,
      productId: productId,
    );
  }

  @override
  List<Object?> get props => [
        id,
        imagePath,
        analysisText,
        mode,
        analyzedAt,
        isStreaming,
        customQuestion,
        productId,
      ];
}