import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../../domain/entities/location_entity.dart';

class GpsTrackMap extends StatelessWidget {
  final LocationEntity? currentLocation;
  final List<LocationEntity> trackHistory;

  const GpsTrackMap({
    super.key,
    required this.currentLocation,
    required this.trackHistory,
  });

  @override
  Widget build(BuildContext context) {
    final center = currentLocation != null
        ? LatLng(currentLocation!.latitude, currentLocation!.longitude)
        : const LatLng(-13.5319, -71.9675);

    final trackPoints = trackHistory
        .map((location) => LatLng(location.latitude, location.longitude))
        .toList();

    return FlutterMap(
      options: MapOptions(
        initialCenter: center,
        initialZoom: 16.0,
      ),
      children: [
        TileLayer(
          urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
          userAgentPackageName: 'com.example.flutter_application_1',
        ),
        if (trackPoints.length > 1)
          PolylineLayer(
            polylines: [
              Polyline(
                points: trackPoints,
                strokeWidth: 4.0,
                color: Colors.blue.withValues(alpha: 0.7),
              ),
            ],
          ),
        if (currentLocation != null)
          MarkerLayer(
            markers: [
              Marker(
                point: center,
                width: 48,
                height: 48,
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.blue.withValues(alpha: 0.2),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: Colors.blue,
                      width: 3,
                    ),
                  ),
                  child: const Icon(
                    Icons.navigation,
                    color: Colors.blue,
                    size: 24,
                  ),
                ),
              ),
            ],
          ),
      ],
    );
  }
}