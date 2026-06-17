import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:firebase_auth/firebase_auth.dart';
import '../../domain/entities/craft_analysis_entity.dart';
import '../controllers/vision_controller.dart';
import '../widgets/analysis_result_card.dart';
import '../widgets/image_question_bar.dart';

class VisionAnalysisPage extends ConsumerStatefulWidget {
  final String imagePath;
  final String? productContext;

  const VisionAnalysisPage({
    super.key,
    required this.imagePath,
    this.productContext,
  });

  @override
  ConsumerState<VisionAnalysisPage> createState() => _VisionAnalysisPageState();
}

class _VisionAnalysisPageState extends ConsumerState<VisionAnalysisPage> {
  String? get _userId {
  return FirebaseAuth.instance.currentUser?.uid;
}

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(visionProvider.notifier).analyzeImage(
            imagePath: widget.imagePath,
            mode: AnalysisMode.quick,
            productContext: widget.productContext,
            userId: _userId,
          );
    });
  }

  @override
  Widget build(BuildContext context) {
    final visionState = ref.watch(visionProvider);

    ref.listen<VisionState>(visionProvider, (previous, next) {
      if (next.error != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(next.error!),
            backgroundColor: Colors.red,
          ),
        );
      }
    });

    return Scaffold(
      appBar: AppBar(
        title: const Text('Análisis de Artesanía'),
      ),
      body: Column(
        children: [
          SizedBox(
            height: 220,
            child: Stack(
              fit: StackFit.expand,
              children: [
                Image.file(
                  File(widget.imagePath),
                  fit: BoxFit.cover,
                ),
                Positioned(
                  bottom: 8,
                  left: 8,
                  right: 8,
                  child: _ModeSelector(
                    isAnalyzing: visionState.isAnalyzing,
                    onQuick: () {
                      ref.read(visionProvider.notifier).analyzeImage(
                            imagePath: widget.imagePath,
                            mode: AnalysisMode.quick,
                            productContext: widget.productContext,
                            userId: _userId,
                          );
                    },
                    onDetailed: () {
                      ref.read(visionProvider.notifier).analyzeImage(
                            imagePath: widget.imagePath,
                            mode: AnalysisMode.detailed,
                            productContext: widget.productContext,
                            userId: _userId,
                          );
                    },
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(16),
                    child: AnalysisResultCard(
                      analysis: visionState.analysis,
                      isAnalyzing: visionState.isAnalyzing,
                    ),
                  ),
                ),
                ImageQuestionBar(
                  isLoading: visionState.isAnalyzing,
                  onAsk: (question) {
                    ref.read(visionProvider.notifier).askAboutImage(
                          imagePath: widget.imagePath,
                          question: question,
                          userId: _userId,
                        );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ModeSelector extends StatelessWidget {
  final bool isAnalyzing;
  final VoidCallback onQuick;
  final VoidCallback onDetailed;

  const _ModeSelector({
    required this.isAnalyzing,
    required this.onQuick,
    required this.onDetailed,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: FilledButton.icon(
            onPressed: isAnalyzing ? null : onQuick,
            icon: const Icon(Icons.flash_on, size: 16),
            label: const Text('Rápido'),
            style: FilledButton.styleFrom(
              backgroundColor: Colors.teal,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: FilledButton.icon(
            onPressed: isAnalyzing ? null : onDetailed,
            icon: const Icon(Icons.analytics, size: 16),
            label: const Text('Detallado'),
            style: FilledButton.styleFrom(
              backgroundColor: Colors.indigo,
            ),
          ),
        ),
      ],
    );
  }
}
