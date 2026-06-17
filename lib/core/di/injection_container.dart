import 'package:get_it/get_it.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../../features/ai_chat/data/datasources/gemini_datasource.dart';
import '../../features/ai_chat/data/repositories/ai_chat_repository_impl.dart';
import '../../features/ai_chat/domain/repositories/ai_chat_repository.dart';
import '../../features/ai_chat/domain/usecases/get_chat_history_usecase.dart';
import '../../features/ai_chat/domain/usecases/send_message_usecase.dart';

import '../../features/location/data/datasources/location_datasource.dart';
import '../../features/location/data/repositories/location_repository_impl.dart';
import '../../features/location/domain/repositories/location_repository.dart';
import '../../features/location/domain/usecases/get_current_location_usecase.dart';
import '../../features/location/domain/usecases/watch_location_usecase.dart';

import '../../features/camera/data/datasources/camera_datasource.dart';
import '../../features/camera/data/repositories/camera_repository_impl.dart';
import '../../features/camera/domain/repositories/camera_repository.dart';
import '../../features/camera/domain/usecases/pick_from_gallery_usecase.dart';
import '../../features/camera/domain/usecases/take_photo_usecase.dart';

import '../../features/vision_analysis/data/datasources/vision_datasource.dart';
import '../../features/vision_analysis/data/repositories/image_analysis_repository_impl.dart';
import '../../features/vision_analysis/domain/repositories/image_analysis_repository.dart';
import '../../features/vision_analysis/domain/usecases/analyze_image_usecase.dart';
import '../../features/vision_analysis/domain/usecases/ask_about_image_usecase.dart';

import '../../features/cotizacion/data/datasources/cotizacion_datasource.dart';
import '../../features/cotizacion/data/repositories/cotizacion_repository_impl.dart';
import '../../features/cotizacion/domain/repositories/cotizacion_repository.dart';

final sl = GetIt.instance;

Future<void> init() async {
  // GPS - LAB 17
  if (!sl.isRegistered<LocationDataSource>()) {
    sl.registerLazySingleton<LocationDataSource>(
      () => LocationDataSourceImpl(),
    );
  }

  if (!sl.isRegistered<LocationRepository>()) {
    sl.registerLazySingleton<LocationRepository>(
      () => LocationRepositoryImpl(sl<LocationDataSource>()),
    );
  }

  if (!sl.isRegistered<LocationRepositoryImpl>()) {
    sl.registerLazySingleton<LocationRepositoryImpl>(
      () => sl<LocationRepository>() as LocationRepositoryImpl,
    );
  }

  if (!sl.isRegistered<GetCurrentLocationUseCase>()) {
    sl.registerLazySingleton<GetCurrentLocationUseCase>(
      () => GetCurrentLocationUseCase(sl<LocationRepository>()),
    );
  }

  if (!sl.isRegistered<WatchLocationUseCase>()) {
    sl.registerLazySingleton<WatchLocationUseCase>(
      () => WatchLocationUseCase(sl<LocationRepository>()),
    );
  }

  // CÁMARA - LAB 18
  if (!sl.isRegistered<CameraDataSource>()) {
    sl.registerLazySingleton<CameraDataSource>(
      () => CameraDataSourceImpl(),
    );
  }

  if (!sl.isRegistered<CameraRepository>()) {
    sl.registerLazySingleton<CameraRepository>(
      () => CameraRepositoryImpl(sl<CameraDataSource>()),
    );
  }

  if (!sl.isRegistered<TakePhotoUseCase>()) {
    sl.registerLazySingleton<TakePhotoUseCase>(
      () => TakePhotoUseCase(sl<CameraRepository>()),
    );
  }

  if (!sl.isRegistered<PickFromGalleryUseCase>()) {
    sl.registerLazySingleton<PickFromGalleryUseCase>(
      () => PickFromGalleryUseCase(sl<CameraRepository>()),
    );
  }

  // LAB 19 - AI CHAT
  if (!sl.isRegistered<GeminiDataSource>()) {
    sl.registerLazySingleton<GeminiDataSource>(
      () => GeminiDataSourceImpl(),
    );
  }

  if (!sl.isRegistered<AiChatRepository>()) {
    sl.registerLazySingleton<AiChatRepository>(
      () => AiChatRepositoryImpl(
        gemini: sl<GeminiDataSource>(),
        firestore: FirebaseFirestore.instance,
      ),
    );
  }

  if (!sl.isRegistered<SendMessageStreamingUseCase>()) {
    sl.registerLazySingleton<SendMessageStreamingUseCase>(
      () => SendMessageStreamingUseCase(sl<AiChatRepository>()),
    );
  }

  if (!sl.isRegistered<SendMessageUseCase>()) {
    sl.registerLazySingleton<SendMessageUseCase>(
      () => SendMessageUseCase(sl<AiChatRepository>()),
    );
  }

  if (!sl.isRegistered<GetChatHistoryUseCase>()) {
    sl.registerLazySingleton<GetChatHistoryUseCase>(
      () => GetChatHistoryUseCase(sl<AiChatRepository>()),
    );
  }

  // LAB 20 - VISION ANALYSIS
  if (!sl.isRegistered<VisionDataSource>()) {
    sl.registerLazySingleton<VisionDataSource>(
      () => VisionDataSourceImpl(),
    );
  }

  if (!sl.isRegistered<ImageAnalysisRepository>()) {
    sl.registerLazySingleton<ImageAnalysisRepository>(
      () => ImageAnalysisRepositoryImpl(
        vision: sl<VisionDataSource>(),
        firestore: FirebaseFirestore.instance,
      ),
    );
  }

  if (!sl.isRegistered<AnalyzeImageUseCase>()) {
    sl.registerLazySingleton<AnalyzeImageUseCase>(
      () => AnalyzeImageUseCase(sl<ImageAnalysisRepository>()),
    );
  }

  if (!sl.isRegistered<AskAboutImageUseCase>()) {
    sl.registerLazySingleton<AskAboutImageUseCase>(
      () => AskAboutImageUseCase(sl<ImageAnalysisRepository>()),
    );
  }

  // MÓDULO COTIZACIÓN DE ARTESANÍAS
  if (!sl.isRegistered<CotizacionDatasource>()) {
    sl.registerLazySingleton<CotizacionDatasource>(
      () => CotizacionDatasourceImpl(FirebaseFirestore.instance),
    );
  }

  if (!sl.isRegistered<CotizacionRepository>()) {
    sl.registerLazySingleton<CotizacionRepository>(
      () => CotizacionRepositoryImpl(sl<CotizacionDatasource>()),
    );
  }
}
