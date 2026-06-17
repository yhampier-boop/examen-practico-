import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../controllers/location_controller.dart';
import '../widgets/gps_track_map.dart';
import '../widgets/location_card.dart';

class LocationPage extends ConsumerStatefulWidget {
  const LocationPage({super.key});

  @override
  ConsumerState<LocationPage> createState() => _LocationPageState();
}


class _LocationPageState extends ConsumerState<LocationPage> {
  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(locationPermProvider.notifier).checkAndRequest();
    });
  }

  @override
  Widget build(BuildContext context) {
    final permStatus = ref.watch(locationPermProvider);
    final currentLoc = ref.watch(currentLocationProvider);
    final streamedLoc = ref.watch(locationStreamProvider);
    final history = ref.watch(locationHistoryProvider);

    ref.listen(locationStreamProvider, (_, next) {
      next.whenData((loc) {
        final currentHistory = ref.read(locationHistoryProvider);
        ref.read(locationHistoryProvider.notifier).state = [
          ...currentHistory,
          loc,
        ];
      });
    });

    return Scaffold(
      appBar: AppBar(
        title: const Text('GPS Artesanos Andinos'),
        actions: [
          IconButton(
            icon: const Icon(Icons.my_location),
            tooltip: 'Centrar mapa',
            onPressed: () {
              ref.invalidate(currentLocationProvider);
            },
          ),
        ],
      ),
      body: _buildBody(
        permStatus,
        currentLoc,
        streamedLoc,
        history,
      ),
    );
  }

  Widget _buildBody(
    LocationPermStatus permStatus,
    AsyncValue currentLoc,
    AsyncValue streamedLoc,
    List history,
  ) {
    if (permStatus == LocationPermStatus.requesting) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    if (permStatus == LocationPermStatus.denied ||
        permStatus == LocationPermStatus.permanentlyDenied) {
      return _PermissionDeniedWidget(
        isPermanent: permStatus == LocationPermStatus.permanentlyDenied,
        onRetry: () {
          ref.read(locationPermProvider.notifier).checkAndRequest();
        },
      );
    }

    if (permStatus == LocationPermStatus.initial) {
      return const Center(
        child: Text('Inicializando GPS...'),
      );
    }

    return Column(
      children: [
        currentLoc.when(
          loading: () => const LinearProgressIndicator(),
          error: (e, _) => LocationCard.error(message: e.toString()),
          data: (loc) {
            if (loc == null) return const SizedBox.shrink();
            return LocationCard(location: loc);
          },
        ),
        Expanded(
          child: GpsTrackMap(
            currentLocation: streamedLoc.valueOrNull,
            trackHistory: history.cast(),
          ),
        ),
      ],
    );
  }
}

class _PermissionDeniedWidget extends StatelessWidget {
  final bool isPermanent;
  final VoidCallback onRetry;

  const _PermissionDeniedWidget({
    required this.isPermanent,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.location_off,
              size: 64,
              color: Colors.grey,
            ),
            const SizedBox(height: 16),
            Text(
              isPermanent
                  ? 'Permiso denegado permanentemente.\nVe a Configuración para habilitarlo.'
                  : 'Necesitamos acceso a tu ubicación para mostrar artesanos cercanos.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.settings),
              label: Text(
                isPermanent ? 'Abrir Configuración' : 'Intentar de nuevo',
              ),
            ),
          ],
        ),
      ),
    );
  }
}