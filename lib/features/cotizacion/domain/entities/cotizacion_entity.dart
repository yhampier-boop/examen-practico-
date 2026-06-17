import 'package:equatable/equatable.dart';

import '../../../location/domain/entities/location_entity.dart';

enum TipoArtesania {
  textil,
  ceramica,
  joyeria,
  tallado,
  orfebreria,
  otro,
}

class CotizacionEntity extends Equatable {
  final String id;
  final String imagePath;
  final String imageUrl;
  final String analysisText;
  final TipoArtesania? tipo;
  final String? tecnica;
  final String? origen;
  final double? precioEstimadoUsd;
  final double? precioEstimadoSoles;
  final String? material;
  final LocationEntity? ubicacion;
  final DateTime createdAt;
  final bool esPublica;

  const CotizacionEntity({
    required this.id,
    required this.imagePath,
    required this.imageUrl,
    required this.analysisText,
    this.tipo,
    this.tecnica,
    this.origen,
    this.precioEstimadoUsd,
    this.precioEstimadoSoles,
    this.material,
    this.ubicacion,
    required this.createdAt,
    this.esPublica = true,
  });

  bool get tieneUbicacion => ubicacion != null;

  bool get tienePrecio =>
      precioEstimadoUsd != null || precioEstimadoSoles != null;

  String get resumen {
    final tipoTexto = tipo?.name ?? 'Artesanía';
    final origenTexto = origen ?? 'Origen desconocido';
    return '$tipoTexto - $origenTexto';
  }

  CotizacionEntity copyWith({
    String? id,
    String? imagePath,
    String? imageUrl,
    String? analysisText,
    TipoArtesania? tipo,
    String? tecnica,
    String? origen,
    double? precioEstimadoUsd,
    double? precioEstimadoSoles,
    String? material,
    LocationEntity? ubicacion,
    DateTime? createdAt,
    bool? esPublica,
  }) {
    return CotizacionEntity(
      id: id ?? this.id,
      imagePath: imagePath ?? this.imagePath,
      imageUrl: imageUrl ?? this.imageUrl,
      analysisText: analysisText ?? this.analysisText,
      tipo: tipo ?? this.tipo,
      tecnica: tecnica ?? this.tecnica,
      origen: origen ?? this.origen,
      precioEstimadoUsd: precioEstimadoUsd ?? this.precioEstimadoUsd,
      precioEstimadoSoles: precioEstimadoSoles ?? this.precioEstimadoSoles,
      material: material ?? this.material,
      ubicacion: ubicacion ?? this.ubicacion,
      createdAt: createdAt ?? this.createdAt,
      esPublica: esPublica ?? this.esPublica,
    );
  }

  @override
  List<Object?> get props => [
        id,
        imagePath,
        imageUrl,
        analysisText,
        tipo,
        tecnica,
        origen,
        precioEstimadoUsd,
        precioEstimadoSoles,
        material,
        ubicacion,
        createdAt,
        esPublica,
      ];
}
