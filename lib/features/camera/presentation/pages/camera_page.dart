import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../vision_analysis/presentation/pages/vision_analysis_page.dart';
import '../controllers/camera_controller.dart';
import '../widgets/photo_preview_card.dart';

class CameraPage extends ConsumerWidget {
  const CameraPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cameraState = ref.watch(cameraProvider);

    ref.listen<CameraState>(cameraProvider, (previous, next) {
      if (next.status == CameraStatus.error) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(next.errorMessage ?? 'Error de cámara'),
            backgroundColor: Colors.red,
          ),
        );
      }
    });

    return Scaffold(
      appBar: AppBar(
        title: const Text('Foto de artesanía'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                height: 320,
                child: cameraState.photo != null
                    ? PhotoPreviewCard(photo: cameraState.photo!)
                    : _EmptyPhotoPlaceholder(
                        isLoading:
                            cameraState.status == CameraStatus.capturing,
                      ),
              ),

              const SizedBox(height: 16),

              ElevatedButton.icon(
                onPressed: cameraState.status == CameraStatus.capturing
                    ? null
                    : () {
                        ref.read(cameraProvider.notifier).takePhoto();
                      },
                icon: const Icon(Icons.camera_alt),
                label: const Text('Tomar foto'),
              ),

              const SizedBox(height: 8),

              OutlinedButton.icon(
                onPressed: cameraState.status == CameraStatus.capturing
                    ? null
                    : () {
                        ref.read(cameraProvider.notifier).pickFromGallery();
                      },
                icon: const Icon(Icons.photo_library),
                label: const Text('Seleccionar de galería'),
              ),

              if (cameraState.photo != null) ...[
                const SizedBox(height: 12),

                FilledButton.icon(
                  onPressed: () {
                    Navigator.of(context).pop(cameraState.photo);
                  },
                  icon: const Icon(Icons.check),
                  label: const Text('Usar esta foto'),
                ),

                const SizedBox(height: 8),

                // LAB 20 - Analizar imagen con Gemini Vision
                FilledButton.icon(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => VisionAnalysisPage(
                          imagePath: cameraState.photo!.localPath,
                          productContext: null,
                        ),
                      ),
                    );
                  },
                  icon: const Icon(Icons.auto_awesome),
                  label: const Text('Analizar con IA'),
                  style: FilledButton.styleFrom(
                    backgroundColor: Colors.teal,
                    foregroundColor: Colors.white,
                  ),
                ),

                const SizedBox(height: 8),

                TextButton.icon(
                  onPressed: () {
                    ref.read(cameraProvider.notifier).reset();
                  },
                  icon: const Icon(Icons.refresh),
                  label: const Text('Volver a intentar'),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyPhotoPlaceholder extends StatelessWidget {
  final bool isLoading;

  const _EmptyPhotoPlaceholder({
    required this.isLoading,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Colors.grey.shade300,
          width: 2,
        ),
      ),
      child: Center(
        child: isLoading
            ? const CircularProgressIndicator()
            : Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.add_a_photo,
                    size: 64,
                    color: Colors.grey.shade400,
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Captura o selecciona una foto',
                    style: TextStyle(color: Colors.grey),
                  ),
                ],
              ),
      ),
    );
  }
}