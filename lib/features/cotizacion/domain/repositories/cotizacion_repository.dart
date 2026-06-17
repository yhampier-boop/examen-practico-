import 'package:dartz/dartz.dart';

import '../../../../core/errors/failures.dart';
import '../entities/cotizacion_entity.dart';

abstract class CotizacionRepository {
  Future<Either<Failure, Unit>> guardarCotizacion(CotizacionEntity cotizacion);

  Future<Either<Failure, List<CotizacionEntity>>> obtenerHistorial();
}
