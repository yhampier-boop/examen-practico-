import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:local_auth/local_auth.dart';

import '../../data/datasources/biometric_datasource.dart';

enum BiometricStatus {
  checking,
  unavailable,
  available,
  authenticating,
  success,
  failed,
}

class BiometricState {
  final BiometricStatus status;
  final List<BiometricType> availableTypes;
  final String? errorMessage;

  const BiometricState({
    this.status = BiometricStatus.checking,
    this.availableTypes = const [],
    this.errorMessage,
  });

  BiometricState copyWith({
    BiometricStatus? status,
    List<BiometricType>? availableTypes,
    String? errorMessage,
  }) {
    return BiometricState(
      status: status ?? this.status,
      availableTypes: availableTypes ?? this.availableTypes,
      errorMessage: errorMessage,
    );
  }
}

final biometricDataSourceProvider = Provider<BiometricDataSource>((ref) {
  return BiometricDataSourceImpl();
});

final biometricProvider =
    StateNotifierProvider<BiometricNotifier, BiometricState>((ref) {
  final dataSource = ref.watch(biometricDataSourceProvider);
  return BiometricNotifier(dataSource);
});

class BiometricNotifier extends StateNotifier<BiometricState> {
  final BiometricDataSource _dataSource;

  BiometricNotifier(this._dataSource) : super(const BiometricState()) {
    checkAvailability();
  }

  Future<void> checkAvailability() async {
    try {
      final available = await _dataSource.isBiometricAvailable();

      if (!available) {
        state = state.copyWith(status: BiometricStatus.unavailable);
        return;
      }

      final types = await _dataSource.getAvailableBiometrics();

      state = state.copyWith(
        status: BiometricStatus.available,
        availableTypes: types,
      );
    } catch (e) {
      state = state.copyWith(
        status: BiometricStatus.unavailable,
        errorMessage: e.toString(),
      );
    }
  }

  Future<void> authenticate() async {
    state = state.copyWith(status: BiometricStatus.authenticating);

    try {
      final success = await _dataSource.authenticate(
        reason: 'Verifica tu identidad para acceder a Artesanías Andinas',
      );

      state = state.copyWith(
        status: success ? BiometricStatus.success : BiometricStatus.failed,
        errorMessage: success ? null : 'Autenticación biométrica fallida',
      );
    } catch (e) {
      state = state.copyWith(
        status: BiometricStatus.failed,
        errorMessage: e.toString(),
      );
    }
  }
}