import 'package:flutter/services.dart';
import 'package:local_auth/local_auth.dart';

abstract class BiometricDataSource {
  Future<bool> isBiometricAvailable();
  Future<List<BiometricType>> getAvailableBiometrics();
  Future<bool> authenticate({required String reason});
}

class BiometricDataSourceImpl implements BiometricDataSource {
  final LocalAuthentication _auth = LocalAuthentication();

  @override
  Future<bool> isBiometricAvailable() async {
    try {
      final canCheck = await _auth.canCheckBiometrics;
      final isSupported = await _auth.isDeviceSupported();
      return canCheck && isSupported;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<List<BiometricType>> getAvailableBiometrics() async {
    try {
      return await _auth.getAvailableBiometrics();
    } catch (_) {
      return [];
    }
  }

  @override
  Future<bool> authenticate({required String reason}) async {
    try {
      final available = await isBiometricAvailable();

      if (!available) {
        throw Exception(
          'Biometría no disponible. Configura huella y PIN en el celular.',
        );
      }

      final result = await _auth.authenticate(
        localizedReason: reason,
        biometricOnly: false,
      );

      if (!result) {
        throw Exception(
          'No se pudo verificar la huella. Intenta nuevamente.',
        );
      }

      return true;
    } on PlatformException catch (e) {
      if (e.code == 'NotAvailable') {
        throw Exception('La biometría no está disponible en este dispositivo.');
      }

      if (e.code == 'NotEnrolled') {
        throw Exception('No tienes huella registrada en el celular.');
      }

      if (e.code == 'PasscodeNotSet') {
        throw Exception('Primero configura un PIN, patrón o contraseña.');
      }

      if (e.code == 'LockedOut' || e.code == 'PermanentlyLockedOut') {
        throw Exception('Biometría bloqueada. Usa tu PIN o espera unos minutos.');
      }

      throw Exception('Error biométrico: ${e.code}');
    } catch (e) {
      throw Exception(e.toString().replaceAll('Exception: ', ''));
    }
  }
}