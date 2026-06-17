import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';

import '../../domain/entities/craft_analysis_entity.dart';

class AnalysisResultCard extends StatelessWidget {
  final CraftAnalysisEntity? analysis;
  final bool isAnalyzing;

  const AnalysisResultCard({
    super.key,
    required this.analysis,
    required this.isAnalyzing,
  });

  @override
  Widget build(BuildContext context) {
    if (analysis == null && !isAnalyzing) {
      return const Center(
        child: Text(
          'Toca un botón para analizar la artesanía',
          style: TextStyle(color: Colors.grey),
        ),
      );
    }

    if (isAnalyzing && (analysis?.analysisText.isEmpty ?? true)) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(color: Colors.teal),
            SizedBox(height: 12),
            Text(
              'Gemini está analizando la artesanía...',
              style: TextStyle(color: Colors.grey),
            ),
          ],
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (analysis != null)
          Chip(
            label: Text(
              analysis!.isQuick
                  ? '⚡ Análisis rápido'
                  : analysis!.mode == AnalysisMode.custom
                      ? '❓ Pregunta libre'
                      : '🔍 Análisis detallado',
              style: const TextStyle(fontSize: 12),
            ),
            backgroundColor: Colors.teal.shade50,
          ),
        const SizedBox(height: 8),
        MarkdownBody(
          data: analysis?.analysisText ?? '',
          styleSheet: MarkdownStyleSheet(
            p: const TextStyle(fontSize: 15, height: 1.5),
            h2: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.bold,
              color: Colors.teal,
            ),
            listBullet: const TextStyle(fontSize: 15),
          ),
        ),
        if (analysis?.isStreaming == true)
          const Text(
            '▌',
            style: TextStyle(
              color: Colors.teal,
              fontSize: 18,
            ),
          ),
      ],
    );
  }
}
