import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/di/injection_container.dart';
import '../../../../core/usecases/usecase.dart';
import '../../../ai_chat/domain/usecases/send_message_usecase.dart';
import '../../../auth/data/datasources/biometric_datasource.dart';
import '../../../camera/domain/usecases/pick_from_gallery_usecase.dart';
import '../../../camera/domain/usecases/take_photo_usecase.dart';
import '../../../location/domain/entities/location_entity.dart';
import '../../../location/domain/usecases/get_current_location_usecase.dart';
import '../../../vision_analysis/domain/entities/craft_analysis_entity.dart';
import '../../../vision_analysis/domain/usecases/analyze_image_usecase.dart';
import '../../domain/entities/cotizacion_entity.dart';
import '../../domain/repositories/cotizacion_repository.dart';

class CotizacionState {
  final bool isLoading;
  final bool isAnalyzing;
  final bool isSaving;
  final bool isAuthenticated;
  final String? error;
  final String? successMessage;
  final String? imagePath;
  final String? analysisResult;
  final LocationEntity? ubicacion;
  final CotizacionEntity? cotizacion;
  final List<CotizacionEntity> historial;

  const CotizacionState({
    this.isLoading = false,
    this.isAnalyzing = false,
    this.isSaving = false,
    this.isAuthenticated = false,
    this.error,
    this.successMessage,
    this.imagePath,
    this.analysisResult,
    this.ubicacion,
    this.cotizacion,
    this.historial = const [],
  });

  CotizacionState copyWith({
    bool? isLoading,
    bool? isAnalyzing,
    bool? isSaving,
    bool? isAuthenticated,
    String? error,
    bool clearError = false,
    String? successMessage,
    bool clearSuccessMessage = false,
    String? imagePath,
    String? analysisResult,
    LocationEntity? ubicacion,
    CotizacionEntity? cotizacion,
    List<CotizacionEntity>? historial,
  }) {
    return CotizacionState(
      isLoading: isLoading ?? this.isLoading,
      isAnalyzing: isAnalyzing ?? this.isAnalyzing,
      isSaving: isSaving ?? this.isSaving,
      isAuthenticated: isAuthenticated ?? this.isAuthenticated,
      error: clearError ? null : error ?? this.error,
      successMessage:
          clearSuccessMessage ? null : successMessage ?? this.successMessage,
      imagePath: imagePath ?? this.imagePath,
      analysisResult: analysisResult ?? this.analysisResult,
      ubicacion: ubicacion ?? this.ubicacion,
      cotizacion: cotizacion ?? this.cotizacion,
      historial: historial ?? this.historial,
    );
  }
}

class CotizacionNotifier extends StateNotifier<CotizacionState> {
  final BiometricDataSource _biometricDataSource;
  final TakePhotoUseCase _takePhoto;
  final PickFromGalleryUseCase _pickFromGallery;
  final AnalyzeImageUseCase _analyzeImage;
  final GetCurrentLocationUseCase _getLocation;
  final SendMessageStreamingUseCase _sendMessage;
  final CotizacionRepository _repository;

  CotizacionNotifier({
    required BiometricDataSource biometricDataSource,
    required TakePhotoUseCase takePhoto,
    required PickFromGalleryUseCase pickFromGallery,
    required AnalyzeImageUseCase analyzeImage,
    required GetCurrentLocationUseCase getLocation,
    required SendMessageStreamingUseCase sendMessage,
    required CotizacionRepository repository,
  })  : _biometricDataSource = biometricDataSource,
        _takePhoto = takePhoto,
        _pickFromGallery = pickFromGallery,
        _analyzeImage = analyzeImage,
        _getLocation = getLocation,
        _sendMessage = sendMessage,
        _repository = repository,
        super(const CotizacionState());

  Future<void> verificarBiometria() async {
    state = state.copyWith(
      isLoading: true,
      clearError: true,
      clearSuccessMessage: true,
    );

    try {
      final available = await _biometricDataSource.isBiometricAvailable();

      if (!available) {
        state = state.copyWith(
          isLoading: false,
          isAuthenticated: false,
          error: 'Biometría no disponible. Configura huella, PIN o patrón.',
        );
        return;
      }

      final success = await _biometricDataSource.authenticate(
        reason: 'Verifica tu identidad para cotizar artesanías',
      );

      state = state.copyWith(
        isLoading: false,
        isAuthenticated: success,
        error: success ? null : 'No se pudo verificar tu identidad.',
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        isAuthenticated: false,
        error: e.toString().replaceAll('Exception: ', ''),
      );
    }
  }

  Future<void> tomarFotoYAnalizar() async {
    state = state.copyWith(
      isLoading: true,
      clearError: true,
      clearSuccessMessage: true,
    );

    final result = await _takePhoto(NoParams());

    await result.fold(
      (failure) async {
        state = state.copyWith(
          isLoading: false,
          error: failure.message,
        );
      },
      (photo) async {
        state = state.copyWith(
          isLoading: false,
          imagePath: photo.localPath,
        );
        await analizarFoto(photo.localPath);
      },
    );
  }

  Future<void> seleccionarGaleriaYAnalizar() async {
    state = state.copyWith(
      isLoading: true,
      clearError: true,
      clearSuccessMessage: true,
    );

    final result = await _pickFromGallery(NoParams());

    await result.fold(
      (failure) async {
        state = state.copyWith(
          isLoading: false,
          error: failure.message,
        );
      },
      (photo) async {
        state = state.copyWith(
          isLoading: false,
          imagePath: photo.localPath,
        );
        await analizarFoto(photo.localPath);
      },
    );
  }

  Future<void> analizarFoto(String imagePath) async {
    if (!state.isAuthenticated) {
      await verificarBiometria();

      if (!state.isAuthenticated) {
        return;
      }
    }

    state = state.copyWith(
      isAnalyzing: true,
      imagePath: imagePath,
      clearError: true,
      clearSuccessMessage: true,
    );

    try {
      final file = File(imagePath);

      if (!await file.exists()) {
        state = state.copyWith(
          isAnalyzing: false,
          error: 'No se encontró la imagen seleccionada.',
        );
        return;
      }

      final bytes = await file.readAsBytes();

      String accumulated = '';
      String? streamError;

      final params = AnalyzeImageParams(
        imageBytes: bytes,
        mode: AnalysisMode.detailed,
        productContext: _promptCotizacion,
      );

      await for (final chunk in _analyzeImage(params)) {
        chunk.fold(
          (failure) {
            streamError = failure.message;
          },
          (token) {
            accumulated += token;
            state = state.copyWith(
              analysisResult: accumulated,
              clearError: true,
            );
          },
        );

        if (streamError != null) {
          break;
        }
      }

      if (streamError != null) {
        state = state.copyWith(
          isAnalyzing: false,
          error: streamError,
        );
        return;
      }

      final ubicacion = await _capturarUbicacionInterna();

      final cotizacion = _crearCotizacionDesdeAnalisis(
        imagePath: imagePath,
        analysisText: accumulated,
        ubicacion: ubicacion,
      );

      state = state.copyWith(
        isAnalyzing: false,
        analysisResult: accumulated,
        ubicacion: ubicacion,
        cotizacion: cotizacion,
      );
    } catch (e) {
      state = state.copyWith(
        isAnalyzing: false,
        error: 'Error al analizar la imagen: $e',
      );
    }
  }

  Future<void> capturarUbicacion() async {
    state = state.copyWith(
      isLoading: true,
      clearError: true,
    );

    final result = await _getLocation(NoParams());

    result.fold(
      (failure) {
        state = state.copyWith(
          isLoading: false,
          error: failure.message,
        );
      },
      (ubicacion) {
        state = state.copyWith(
          isLoading: false,
          ubicacion: ubicacion,
        );
      },
    );
  }

  Future<LocationEntity?> _capturarUbicacionInterna() async {
    final result = await _getLocation(NoParams());

    LocationEntity? ubicacion;

    result.fold(
      (failure) {
        state = state.copyWith(
          error: 'No se pudo capturar GPS: ${failure.message}',
        );
      },
      (value) {
        ubicacion = value;
      },
    );

    return ubicacion;
  }

  Future<void> guardarCotizacion() async {
    final cotizacion = state.cotizacion;

    if (cotizacion == null) {
      state = state.copyWith(
        error: 'Primero analiza una foto antes de guardar.',
      );
      return;
    }

    state = state.copyWith(
      isSaving: true,
      clearError: true,
      clearSuccessMessage: true,
    );

    final result = await _repository.guardarCotizacion(cotizacion);

    result.fold(
      (failure) {
        state = state.copyWith(
          isSaving: false,
          error: failure.message,
        );
      },
      (_) {
        state = state.copyWith(
          isSaving: false,
          successMessage: 'Cotización guardada correctamente.',
        );
      },
    );
  }

  Future<void> cargarHistorial() async {
    state = state.copyWith(
      isLoading: true,
      clearError: true,
    );

    final result = await _repository.obtenerHistorial();

    result.fold(
      (failure) {
        state = state.copyWith(
          isLoading: false,
          error: failure.message,
        );
      },
      (cotizaciones) {
        state = state.copyWith(
          isLoading: false,
          historial: cotizaciones,
        );
      },
    );
  }

  Stream<String> preguntarATupac(String pregunta) {
    final contexto = state.analysisResult == null
        ? 'Contexto: cotización de artesanía andina.'
        : 'Contexto de la cotización:\n${state.analysisResult}';

    return _sendMessage(
      SendMessageParams(
        message: pregunta,
        productContext: contexto,
      ),
    ).map(
      (either) => either.fold(
        (failure) => 'Error: ${failure.message}',
        (text) => text,
      ),
    );
  }

  void limpiarCotizacion() {
    state = CotizacionState(
      isAuthenticated: state.isAuthenticated,
      historial: state.historial,
    );
  }

  CotizacionEntity _crearCotizacionDesdeAnalisis({
    required String imagePath,
    required String analysisText,
    required LocationEntity? ubicacion,
  }) {
    return CotizacionEntity(
      id: '',
      imagePath: imagePath,
      imageUrl: '',
      analysisText: analysisText,
      tipo: _detectarTipo(analysisText),
      tecnica: _extraerLinea(analysisText, 'técnica') ??
          _extraerLinea(analysisText, 'tecnica'),
      origen: _extraerLinea(analysisText, 'origen') ??
          _extraerLinea(analysisText, 'región') ??
          _extraerLinea(analysisText, 'region'),
      precioEstimadoUsd: _extraerPrecioUsd(analysisText),
      precioEstimadoSoles: _extraerPrecioSoles(analysisText),
      material: _extraerLinea(analysisText, 'materiales') ??
          _extraerLinea(analysisText, 'material'),
      ubicacion: ubicacion,
      createdAt: DateTime.now(),
      esPublica: true,
    );
  }

  TipoArtesania _detectarTipo(String text) {
    final value = text.toLowerCase();

    if (value.contains('textil') ||
        value.contains('tejido') ||
        value.contains('manta') ||
        value.contains('poncho')) {
      return TipoArtesania.textil;
    }

    if (value.contains('cerámica') ||
        value.contains('ceramica') ||
        value.contains('arcilla')) {
      return TipoArtesania.ceramica;
    }

    if (value.contains('joyería') ||
        value.contains('joyeria') ||
        value.contains('collar') ||
        value.contains('pulsera')) {
      return TipoArtesania.joyeria;
    }

    if (value.contains('tallado') || value.contains('madera')) {
      return TipoArtesania.tallado;
    }

    if (value.contains('orfebrería') ||
        value.contains('orfebreria') ||
        value.contains('plata')) {
      return TipoArtesania.orfebreria;
    }

    return TipoArtesania.otro;
  }

  String? _extraerLinea(String text, String etiqueta) {
    final lines = text.split('\n');

    for (final line in lines) {
      final clean = line
          .replaceAll('*', '')
          .replaceAll('#', '')
          .replaceAll('-', '')
          .trim();

      if (clean.toLowerCase().contains(etiqueta.toLowerCase())) {
        final parts = clean.split(':');

        if (parts.length > 1) {
          final value = parts.sublist(1).join(':').trim();

          if (value.isNotEmpty) {
            return value;
          }
        }

        if (clean.isNotEmpty) {
          return clean;
        }
      }
    }

    return null;
  }

  double? _extraerPrecioUsd(String text) {
    final regex = RegExp(r'(?:USD|US\$|\$)\s*(\d+(?:[.,]\d+)?)');
    final match = regex.firstMatch(text);

    if (match == null) return null;

    return double.tryParse(match.group(1)!.replaceAll(',', '.'));
  }

  double? _extraerPrecioSoles(String text) {
    final regex = RegExp(r'(?:S/|soles)\s*\.?\s*(\d+(?:[.,]\d+)?)');
    final match = regex.firstMatch(text);

    if (match == null) return null;

    return double.tryParse(match.group(1)!.replaceAll(',', '.'));
  }
}

final cotizacionProvider =
    StateNotifierProvider<CotizacionNotifier, CotizacionState>((ref) {
  return CotizacionNotifier(
    biometricDataSource: BiometricDataSourceImpl(),
    takePhoto: sl<TakePhotoUseCase>(),
    pickFromGallery: sl<PickFromGalleryUseCase>(),
    analyzeImage: sl<AnalyzeImageUseCase>(),
    getLocation: sl<GetCurrentLocationUseCase>(),
    sendMessage: sl<SendMessageStreamingUseCase>(),
    repository: sl<CotizacionRepository>(),
  );
});

const _promptCotizacion = '''
Eres un experto tasador de artesanías andinas. Analiza esta imagen y proporciona:

## Tipo de Artesanía
- Clasificación: textil, cerámica, joyería, tallado, orfebrería u otro.

## Técnica Utilizada
- Describe la técnica artesanal probable.

## Origen Regional
- Indica la región andina probable: Cusco, Puno, Ayacucho, Cajamarca, etc.

## Materiales
- Menciona los materiales principales y secundarios.

## Cotización
- Precio estimado en USD.
- Precio estimado en soles peruanos.
- Explica los factores que afectan el precio: calidad, acabado, rareza, antigüedad o valor cultural.

## Consejos para el Comprador
- Recomendaciones de conservación.
- Observaciones sobre autenticidad y valor cultural.

Responde en español con formato Markdown.
Si no puedes identificar algo con seguridad, dilo honestamente.
''';
