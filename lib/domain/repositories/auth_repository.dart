/// Interfaz del repositorio de Autenticación
/// Define el contrato para operaciones de auth (Firebase o demo)
library;

import '../entities/user.dart';

abstract class AuthRepository {
  /// Usuario actual (null si no autenticado)
  AppUser? get currentUser;

  /// Stream del estado de autenticación
  Stream<AppUser?> get authStateChanges;

  /// Verifica si hay un usuario autenticado
  bool get isAuthenticated;

  /// Verifica si está en modo demo
  bool get isDemoMode;

  /// Inicia sesión con email y contraseña (Firebase)
  Future<AppUser> signInWithEmail(String email, String password);

  /// Inicia sesión con Google (Firebase)
  Future<AppUser> signInWithGoogle();

  /// Inicia sesión en modo demo (local)
  Future<AppUser> signInDemo();

  /// Registra un nuevo usuario
  Future<AppUser> signUp(String email, String password, String displayName);

  /// Cierra sesión
  Future<void> signOut();

  /// Envía email de recuperación de contraseña
  Future<void> sendPasswordResetEmail(String email);

  /// Actualiza el perfil del usuario
  Future<AppUser> updateProfile({String? displayName, String? photoUrl});
}

/// Excepciones de autenticación
class AuthException implements Exception {
  final String message;
  final String? code;

  const AuthException(this.message, {this.code});

  @override
  String toString() => 'AuthException: $message';
}
