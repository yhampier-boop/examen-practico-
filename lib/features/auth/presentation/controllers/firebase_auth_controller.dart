import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/firebase_providers.dart';
import '../../data/datasources/firebase_auth_datasource.dart';

final firebaseAuthControllerProvider =
    AsyncNotifierProvider<FirebaseAuthController, User?>(
  FirebaseAuthController.new,
);

class FirebaseAuthController extends AsyncNotifier<User?> {
  late final FirebaseAuthDataSource _dataSource;

  @override
  Future<User?> build() async {
    final auth = ref.watch(firebaseAuthProvider);
    final googleSignIn = ref.watch(googleSignInProvider);

    _dataSource = FirebaseAuthDataSource(
      auth: auth,
      googleSignIn: googleSignIn,
    );

    return auth.currentUser;
  }

  Future<String?> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    state = const AsyncValue.loading();

    try {
      final credential = await _dataSource.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      state = AsyncValue.data(credential.user);
      return null;
    } on FirebaseAuthException catch (e) {
      state = const AsyncValue.data(null);
      return _mapFirebaseError(e.code);
    } catch (e) {
      state = const AsyncValue.data(null);
      return 'Error inesperado: $e';
    }
  }

  Future<String?> createUserWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    state = const AsyncValue.loading();

    try {
      final credential = await _dataSource.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      state = AsyncValue.data(credential.user);
      return null;
    } on FirebaseAuthException catch (e) {
      state = const AsyncValue.data(null);
      return _mapFirebaseError(e.code);
    } catch (e) {
      state = const AsyncValue.data(null);
      return 'Error inesperado: $e';
    }
  }

  Future<String?> signInWithGoogle() async {
    state = const AsyncValue.loading();

    try {
      final credential = await _dataSource.signInWithGoogle();
      state = AsyncValue.data(credential?.user);
      return null;
    } on FirebaseAuthException catch (e) {
      state = const AsyncValue.data(null);
      return _mapFirebaseError(e.code);
    } catch (e) {
      state = const AsyncValue.data(null);

      final message = e.toString();

      if (message.contains('canceled')) {
        return 'Inicio de sesión cancelado.';
      }

      return 'Error inesperado: $e';
    }
  }

  Future<void> signOut() async {
    await _dataSource.signOut();
    state = const AsyncValue.data(null);
  }

  String _mapFirebaseError(String code) {
    switch (code) {
      case 'invalid-email':
        return 'El correo electrónico no es válido';
      case 'user-not-found':
        return 'No existe una cuenta con ese correo';
      case 'wrong-password':
        return 'La contraseña es incorrecta';
      case 'invalid-credential':
        return 'Credenciales inválidas o expiradas';
      case 'email-already-in-use':
        return 'Ya existe una cuenta con ese correo';
      case 'weak-password':
        return 'La contraseña debe tener al menos 6 caracteres';
      case 'network-request-failed':
        return 'Sin conexión a internet';
      case 'user-disabled':
        return 'Esta cuenta ha sido deshabilitada';
      case 'account-exists-with-different-credential':
        return 'Ya existe una cuenta con este correo usando otro proveedor';
      default:
        return 'Error de autenticación: $code';
    }
  }
}