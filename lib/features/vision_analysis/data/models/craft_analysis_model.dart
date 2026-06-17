import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:uuid/uuid.dart';

import '../../domain/entities/craft_analysis_entity.dart';

class CraftAnalysisModel extends CraftAnalysisEntity {
  const CraftAnalysisModel({
    required super.id,
    required super.imagePath,
    required super.analysisText,
    required super.mode,
    required super.analyzedAt,
    super.isStreaming,
    super.customQuestion,
    super.productId,
  });

  factory CraftAnalysisModel.initial({
    required String imagePath,
    required AnalysisMode mode,
    String? customQuestion,
    String? productId,
  }) {
    return CraftAnalysisModel(
      id: const Uuid().v4(),
      imagePath: imagePath,
      analysisText: '',
      mode: mode,
      analyzedAt: DateTime.now(),
      isStreaming: true,
      customQuestion: customQuestion,
      productId: productId,
    );
  }

  factory CraftAnalysisModel.fromEntity(CraftAnalysisEntity entity) {
    return CraftAnalysisModel(
      id: entity.id,
      imagePath: entity.imagePath,
      analysisText: entity.analysisText,
      mode: entity.mode,
      analyzedAt: entity.analyzedAt,
      isStreaming: entity.isStreaming,
      customQuestion: entity.customQuestion,
      productId: entity.productId,
    );
  }

  factory CraftAnalysisModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;

    return CraftAnalysisModel(
      id: doc.id,
      imagePath: data['imagePath'] as String,
      analysisText: data['analysisText'] as String,
      mode: AnalysisMode.values.byName(data['mode'] as String),
      analyzedAt: (data['analyzedAt'] as Timestamp).toDate(),
      customQuestion: data['customQuestion'] as String?,
      productId: data['productId'] as String?,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'imagePath': imagePath,
      'analysisText': analysisText,
      'mode': mode.name,
      'analyzedAt': Timestamp.fromDate(analyzedAt),
      if (customQuestion != null) 'customQuestion': customQuestion,
      if (productId != null) 'productId': productId,
    };
  }
}
