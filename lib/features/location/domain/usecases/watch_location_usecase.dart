import 'package:dartz/dartz.dart';
import '../entities/location_entity.dart';
import '../repositories/location_repository.dart';
import '../../../../core/errors/failures.dart';

class WatchLocationUseCase {
  final LocationRepository repository;
  WatchLocationUseCase(this.repository);

  Stream<Either<Failure, LocationEntity>> call() => repository.watchLocation();
}