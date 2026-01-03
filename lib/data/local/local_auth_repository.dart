/// Implementación local del repositorio de autenticación
/// Modo demo sin conexión a Firebase
library;

import 'dart:async';
import '../../domain/entities/user.dart';
import '../../domain/repositories/auth_repository.dart';

class LocalAuthRepository implements AuthRepository {
  AppUser? _currentUser;
  final _controller = StreamController<AppUser?>.broadcast();

  @override
  AppUser? get currentUser => _currentUser;

  @override
  Stream<AppUser?> get authStateChanges => _controller.stream;

  @override
  bool get isAuthenticated => _currentUser != null;

  @override
  bool get isDemoMode => _currentUser?.isDemo ?? false;

  @override
  Future<AppUser> signInWithEmail(String email, String password) async {
    // Stub: En producción usaría Firebase Auth
    // Para demo, simulamos un login exitoso
    await Future.delayed(const Duration(milliseconds: 500));

    if (email.isEmpty || password.isEmpty) {
      throw const AuthException(
        'Email y contraseña son requeridos',
        code: 'invalid-credentials',
      );
    }

    // Simular validación básica
    if (password.length < 6) {
      throw const AuthException(
        'Contraseña incorrecta',
        code: 'wrong-password',
      );
    }

    _currentUser = AppUser(
      id: 'user-${DateTime.now().millisecondsSinceEpoch}',
      email: email,
      displayName: email.split('@').first,
      role: UserRole.sales,
      lastLoginAt: DateTime.now(),
    );
    _controller.add(_currentUser);
    return _currentUser!;
  }

  @override
  Future<AppUser> signInWithGoogle() async {
    // Stub: En producción usaría Firebase Auth + Google Sign-In
    throw const AuthException(
      'Google Sign-In requiere configuración de Firebase',
      code: 'requires-firebase',
    );
  }

  @override
  Future<AppUser> signInDemo() async {
    await Future.delayed(const Duration(milliseconds: 300));
    _currentUser = AppUser.demo();
    _controller.add(_currentUser);
    return _currentUser!;
  }

  @override
  Future<AppUser> signUp(
      String email, String password, String displayName) async {
    // Stub: En producción usaría Firebase Auth
    await Future.delayed(const Duration(milliseconds: 500));

    if (email.isEmpty || password.isEmpty || displayName.isEmpty) {
      throw const AuthException(
        'Todos los campos son requeridos',
        code: 'invalid-input',
      );
    }

    _currentUser = AppUser(
      id: 'user-${DateTime.now().millisecondsSinceEpoch}',
      email: email,
      displayName: displayName,
      role: UserRole.sales,
      lastLoginAt: DateTime.now(),
    );
    _controller.add(_currentUser);
    return _currentUser!;
  }

  @override
  Future<void> signOut() async {
    await Future.delayed(const Duration(milliseconds: 200));
    _currentUser = null;
    _controller.add(null);
  }

  @override
  Future<void> sendPasswordResetEmail(String email) async {
    // Stub: En producción usaría Firebase Auth
    await Future.delayed(const Duration(milliseconds: 500));
    // No hace nada en modo local, pero no lanza error
  }

  @override
  Future<AppUser> updateProfile({String? displayName, String? photoUrl}) async {
    if (_currentUser == null) {
      throw const AuthException('No hay usuario autenticado');
    }

    _currentUser = _currentUser!.copyWith(
      displayName: displayName,
      photoUrl: photoUrl,
    );
    _controller.add(_currentUser);
    return _currentUser!;
  }

  void dispose() {
    _controller.close();
  }
}
