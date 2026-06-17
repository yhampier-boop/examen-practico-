import 'package:dartz/dartz.dart';

import '../../../../core/errors/failures.dart';
import '../../domain/entities/captured_photo_entity.dart';
import '../../domain/repositories/camera_repository.dart';
import '../datasources/camera_datasource.dart';

class CameraRepositoryImpl implements CameraRepository {
  final CameraDataSource dataSource;

  CameraRepositoryImpl(this.dataSource);

  @override
  Future<Either<Failure, CapturedPhotoEntity>> takePhoto() async {
    try {
      final model = await dataSource.takePhoto();
      return Right<Failure, CapturedPhotoEntity>(model);
    } catch (e) {
      return Left<Failure, CapturedPhotoEntity>(
        CameraFailure(message: e.toString()),
      );
    }
  }

  @override
  Future<Either<Failure, CapturedPhotoEntity>> pickFromGallery() async {
    try {
      final model = await dataSource.pickFromGallery();
      return Right<Failure, CapturedPhotoEntity>(model);
    } catch (e) {
      return Left<Failure, CapturedPhotoEntity>(
        CameraFailure(message: e.toString()),
      );
    }
  }

  @override
  Future<Either<Failure, bool>> checkCameraPermission() async {
    try {
      final granted = await dataSource.checkPermission();
      return Right<Failure, bool>(granted);
    } catch (e) {
      return Left<Failure, bool>(
        CameraFailure(message: e.toString()),
      );
    }
  }

  @override
  Future<Either<Failure, bool>> requestCameraPermission() async {
    try {
      final granted = await dataSource.requestPermission();
      return Right<Failure, bool>(granted);
    } catch (e) {
      return Left<Failure, bool>(
        CameraFailure(message: e.toString()),
      );
    }
  }
}