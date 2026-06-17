import 'package:dartz/dartz.dart';

import '../../../../core/errors/failures.dart';
import '../../domain/entities/cotizacion_entity.dart';
import '../../domain/repositories/cotizacion_repository.dart';
import '../datasources/cotizacion_datasource.dart';
import '../models/cotizacion_model.dart';

class CotizacionRepositoryImpl implements CotizacionRepository {
  final CotizacionDatasource datasource;

  CotizacionRepositoryImpl(this.datasource);

  @override
  Future<Either<Failure, Unit>> guardarCotizacion(
    CotizacionEntity cotizacion,
  ) async {
    try {
      final model = CotizacionModel.fromEntity(cotizacion);
      await datasource.guardarCotizacion(model);

      return Right<Failure, Unit>(unit);
    } catch (e) {
      return Left<Failure, Unit>(
        ServerFailure(message: 'Error al guardar cotización: $e'),
      );
    }
  }

  @override
  Future<Either<Failure, List<CotizacionEntity>>> obtenerHistorial() async {
    try {
      final cotizaciones = await datasource.obtenerHistorial();

      return Right<Failure, List<CotizacionEntity>>(cotizaciones);
    } catch (e) {
      return Left<Failure, List<CotizacionEntity>>(
        ServerFailure(message: 'Error al obtener historial: $e'),
      );
    }
  }
}
