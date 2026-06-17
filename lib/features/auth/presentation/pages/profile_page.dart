import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';

import '../controllers/firebase_auth_controller.dart';

class ProfilePage extends ConsumerWidget {
  const ProfilePage({super.key});

  Future<void> _getCurrentLocation(BuildContext context) async {
    final scaffoldMessenger = ScaffoldMessenger.of(context);

    final serviceEnabled = await Geolocator.isLocationServiceEnabled();

    if (!serviceEnabled) {
      scaffoldMessenger.showSnackBar(
        const SnackBar(
          content: Text('Activa el GPS para obtener ubicación'),
        ),
      );
      return;
    }

    LocationPermission permission = await Geolocator.checkPermission();

    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();

      if (permission == LocationPermission.denied) {
        scaffoldMessenger.showSnackBar(
          const SnackBar(
            content: Text('Permiso de ubicación denegado'),
          ),
        );
        return;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      scaffoldMessenger.showSnackBar(
        const SnackBar(
          content: Text('Permiso de ubicación denegado permanentemente'),
        ),
      );
      return;
    }

    final position = await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
      ),
    );

    if (!context.mounted) return;

    scaffoldMessenger.showSnackBar(
      SnackBar(
        content: Text(
          'Latitud: ${position.latitude}, Longitud: ${position.longitude}',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Perfil'),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ElevatedButton.icon(
              onPressed: () => _getCurrentLocation(context),
              icon: const Icon(Icons.location_on),
              label: const Text('Obtener ubicación'),
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: () {
                ref.read(firebaseAuthControllerProvider.notifier).signOut();
              },
              icon: const Icon(Icons.logout),
              label: const Text('Cerrar sesión'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
}