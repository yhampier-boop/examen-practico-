import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../location/data/models/location_model.dart';
import '../../domain/entities/cotizacion_entity.dart';

class CotizacionModel extends CotizacionEntity {
  const CotizacionModel({
    required super.id,
    required super.imagePath,
    required super.imageUrl,
    required super.analysisText,
    super.tipo,
    super.tecnica,
    super.origen,
    super.precioEstimadoUsd,
    super.precioEstimadoSoles,
    super.material,
    super.ubicacion,
    required super.createdAt,
    super.esPublica = true,
  });

  factory CotizacionModel.fromEntity(CotizacionEntity entity) {
    return CotizacionModel(
      id: entity.id,
      imagePath: entity.imagePath,
      imageUrl: entity.imageUrl,
      analysisText: entity.analysisText,
      tipo: entity.tipo,
      tecnica: entity.tecnica,
      origen: entity.origen,
      precioEstimadoUsd: entity.precioEstimadoUsd,
      precioEstimadoSoles: entity.precioEstimadoSoles,
      material: entity.material,
      ubicacion: entity.ubicacion,
      createdAt: entity.createdAt,
      esPublica: entity.esPublica,
    );
  }

  factory CotizacionModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};

    final ubicacionData = data['ubicacion'] as Map<String, dynamic>?;

    return CotizacionModel(
      id: doc.id,
      imagePath: data['imagePath'] as String? ?? '',
      imageUrl: data['imageUrl'] as String? ?? '',
      analysisText: data['analysisText'] as String? ?? '',
      tipo: _tipoFromString(data['tipo'] as String?),
      tecnica: data['tecnica'] as String?,
      origen: data['origen'] as String?,
      precioEstimadoUsd: _toDouble(data['precioEstimadoUsd']),
      precioEstimadoSoles: _toDouble(data['precioEstimadoSoles']),
      material: data['material'] as String?,
      ubicacion: ubicacionData == null
          ? null
          : LocationModel(
              latitude: _toDouble(ubicacionData['latitude']) ?? 0,
              longitude: _toDouble(ubicacionData['longitude']) ?? 0,
              accuracy: _toDouble(ubicacionData['accuracy']),
              altitude: _toDouble(ubicacionData['altitude']),
              speed: _toDouble(ubicacionData['speed']),
              timestamp: _toDateTime(ubicacionData['timestamp']),
            ),
      createdAt: _toDateTime(data['createdAt']),
      esPublica: data['esPublica'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'imagePath': imagePath,
      'imageUrl': imageUrl,
      'analysisText': analysisText,
      'tipo': tipo?.name,
      'tecnica': tecnica,
      'origen': origen,
      'precioEstimadoUsd': precioEstimadoUsd,
      'precioEstimadoSoles': precioEstimadoSoles,
      'material': material,
      'ubicacion': ubicacion == null
          ? null
          : {
              'latitude': ubicacion!.latitude,
              'longitude': ubicacion!.longitude,
              'accuracy': ubicacion!.accuracy,
              'altitude': ubicacion!.altitude,
              'speed': ubicacion!.speed,
              'timestamp': Timestamp.fromDate(ubicacion!.timestamp),
            },
      'createdAt': Timestamp.fromDate(createdAt),
      'esPublica': esPublica,
    };
  }

  static TipoArtesania? _tipoFromString(String? value) {
    if (value == null || value.isEmpty) return null;

    for (final tipo in TipoArtesania.values) {
      if (tipo.name == value) return tipo;
    }

    return TipoArtesania.otro;
  }

  static double? _toDouble(dynamic value) {
    if (value == null) return null;
    if (value is int) return value.toDouble();
    if (value is double) return value;
    if (value is num) return value.toDouble();
    return double.tryParse(value.toString());
  }

  static DateTime _toDateTime(dynamic value) {
    if (value is Timestamp) return value.toDate();
    if (value is DateTime) return value;
    if (value is String) {
      return DateTime.tryParse(value) ?? DateTime.now();
    }
    return DateTime.now();
  }
}
