import 'package:dartz/dartz.dart';
import '../entities/location_entity.dart';
import '../../../../core/errors/failures.dart';

abstract class LocationRepository {
  Future<Either<Failure, LocationEntity>> getCurrentLocation();
  Stream<Either<Failure, LocationEntity>> watchLocation();
  Future<Either<Failure, bool>> checkLocationPermission();
  Future<Either<Failure, bool>> requestLocationPermission();
}