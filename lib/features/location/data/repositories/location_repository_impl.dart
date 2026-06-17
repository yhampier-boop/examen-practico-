import 'package:dartz/dartz.dart';

import '../../../../core/errors/failures.dart';
import '../../domain/entities/location_entity.dart';
import '../../domain/repositories/location_repository.dart';
import '../datasources/location_datasource.dart';

class LocationRepositoryImpl implements LocationRepository {
  final LocationDataSource dataSource;

  LocationRepositoryImpl(this.dataSource);

  @override
  Future<Either<Failure, LocationEntity>> getCurrentLocation() async {
    try {
      final model = await dataSource.getCurrentLocation();
      return Right<Failure, LocationEntity>(model);
    } catch (e) {
      return Left<Failure, LocationEntity>(
        LocationFailure(message: e.toString()),
      );
    }
  }

  @override
  Stream<Either<Failure, LocationEntity>> watchLocation() async* {
    try {
      await for (final model in dataSource.watchLocation()) {
        yield Right<Failure, LocationEntity>(model);
      }
    } catch (e) {
      yield Left<Failure, LocationEntity>(
        LocationFailure(message: e.toString()),
      );
    }
  }

  @override
  Future<Either<Failure, bool>> checkLocationPermission() async {
    try {
      final granted = await dataSource.checkPermission();
      return Right<Failure, bool>(granted);
    } catch (e) {
      return Left<Failure, bool>(
        LocationFailure(message: e.toString()),
      );
    }
  }

  @override
  Future<Either<Failure, bool>> requestLocationPermission() async {
    try {
      final granted = await dataSource.requestPermission();
      return Right<Failure, bool>(granted);
    } catch (e) {
      return Left<Failure, bool>(
        LocationFailure(message: e.toString()),
      );
    }
  }
}