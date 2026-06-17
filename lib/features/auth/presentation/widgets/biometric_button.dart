import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:local_auth/local_auth.dart';

import '../controllers/biometric_controller.dart';

class BiometricButton extends ConsumerWidget {
  final VoidCallback onSuccess;

  const BiometricButton({
    super.key,
    required this.onSuccess,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bioState = ref.watch(biometricProvider);

    ref.listen<BiometricState>(biometricProvider, (previous, next) {
      if (next.status == BiometricStatus.success) {
        onSuccess();
      }

      if (next.status == BiometricStatus.failed &&
          next.errorMessage != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(next.errorMessage!),
            backgroundColor: Colors.orange,
          ),
        );
      }
    });

    final hasFace = bioState.availableTypes.contains(BiometricType.face);
    final icon = hasFace ? Icons.face : Icons.fingerprint;

    String label = hasFace ? 'Iniciar con rostro' : 'Iniciar con huella';

    if (bioState.status == BiometricStatus.checking) {
      label = 'Verificando biometría...';
    }

    if (bioState.status == BiometricStatus.unavailable) {
      label = 'Biometría no disponible';
    }

    return Column(
      children: [
        const SizedBox(height: 16),
        const Divider(),
        const Text(
          'o',
          style: TextStyle(color: Colors.grey),
        ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: bioState.status == BiometricStatus.authenticating ||
                  bioState.status == BiometricStatus.checking ||
                  bioState.status == BiometricStatus.unavailable
              ? null
              : () async {
                  final user = FirebaseAuth.instance.currentUser;

                  if (user == null) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          'Primero inicia sesión una vez con correo o Google. No cierres sesión para usar huella después.',
                        ),
                        backgroundColor: Colors.orange,
                      ),
                    );
                    return;
                  }

                  await ref.read(biometricProvider.notifier).authenticate();
                },
          icon: bioState.status == BiometricStatus.authenticating ||
                  bioState.status == BiometricStatus.checking
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Icon(icon),
          label: Text(label),
          style: OutlinedButton.styleFrom(
            minimumSize: const Size.fromHeight(48),
            foregroundColor: const Color(0xFF8B4513),
            side: const BorderSide(
              color: Color(0xFF8B4513),
            ),
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'Disponible después de iniciar sesión una vez.',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 12,
            color: Colors.black45,
          ),
        ),
      ],
    );
  }
}