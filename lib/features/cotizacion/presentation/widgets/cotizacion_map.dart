import 'package:flutter/material.dart';

import '../../../location/domain/entities/location_entity.dart';
import '../../../location/presentation/widgets/gps_track_map.dart';

class CotizacionMap extends StatelessWidget {
  final LocationEntity ubicacion;

  const CotizacionMap({
    super.key,
    required this.ubicacion,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const ListTile(
            leading: Icon(Icons.location_on, color: Colors.teal),
            title: Text('Ubicación GPS registrada'),
            subtitle: Text('Taller o tienda donde se realizó la cotización'),
          ),
          SizedBox(
            height: 220,
            child: GpsTrackMap(
              currentLocation: ubicacion,
              trackHistory: [ubicacion],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Text(
              'Latitud: ${ubicacion.latitude.toStringAsFixed(6)} | Longitud: ${ubicacion.longitude.toStringAsFixed(6)}',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
        ],
      ),
    );
  }
}
