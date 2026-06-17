import 'package:flutter_test/flutter_test.dart';

import '../../../lib/features/cotizacion/data/models/cotizacion_model.dart';
import '../../../lib/features/cotizacion/domain/entities/cotizacion_entity.dart';

void main() {
  group('CotizacionEntity', () {
    test('debe crear una entidad válida con datos básicos', () {
      final cotizacion = CotizacionEntity(
        id: '1',
        imagePath: 'foto.jpg',
        imageUrl: '',
        analysisText: 'Análisis de artesanía textil de Cusco',
        tipo: TipoArtesania.textil,
        tecnica: 'Tejido',
        origen: 'Cusco',
        precioEstimadoUsd: 25,
        precioEstimadoSoles: 95,
        material: 'Lana',
        createdAt: DateTime(2026, 6, 17),
      );

      expect(cotizacion.id, '1');
      expect(cotizacion.tipo, TipoArtesania.textil);
      expect(cotizacion.tienePrecio, true);
      expect(cotizacion.tieneUbicacion, false);
    });

    test('debe generar resumen correctamente', () {
      final cotizacion = CotizacionEntity(
        id: '2',
        imagePath: 'foto.jpg',
        imageUrl: '',
        analysisText: 'Análisis',
        tipo: TipoArtesania.ceramica,
        origen: 'Ayacucho',
        createdAt: DateTime(2026, 6, 17),
      );

      expect(cotizacion.resumen, 'ceramica - Ayacucho');
    });

    test('CotizacionModel debe convertir entity a Firestore map', () {
      final entity = CotizacionEntity(
        id: '3',
        imagePath: 'foto.jpg',
        imageUrl: '',
        analysisText: 'Análisis de joyería andina',
        tipo: TipoArtesania.joyeria,
        tecnica: 'Orfebrería',
        origen: 'Puno',
        precioEstimadoUsd: 40,
        precioEstimadoSoles: 150,
        material: 'Plata',
        createdAt: DateTime(2026, 6, 17),
        esPublica: true,
      );

      final model = CotizacionModel.fromEntity(entity);
      final map = model.toFirestore();

      expect(map['imagePath'], 'foto.jpg');
      expect(map['analysisText'], 'Análisis de joyería andina');
      expect(map['tipo'], 'joyeria');
      expect(map['tecnica'], 'Orfebrería');
      expect(map['origen'], 'Puno');
      expect(map['precioEstimadoUsd'], 40);
      expect(map['precioEstimadoSoles'], 150);
      expect(map['material'], 'Plata');
      expect(map['esPublica'], true);
    });
  });
}
