/// Interfaz del repositorio de Configuración
/// Define el contrato para manejo de settings de la aplicación
library;

import '../entities/app_settings.dart';

abstract class SettingsRepository {
  /// Obtiene la configuración actual
  Future<AppSettings> getSettings();

  /// Guarda la configuración
  Future<void> saveSettings(AppSettings settings);

  /// Resetea la configuración a valores por defecto
  Future<void> resetToDefaults();

  /// Verifica si es la primera ejecución
  Future<bool> isFirstRun();

  /// Marca que ya no es la primera ejecución
  Future<void> markFirstRunComplete();

  /// Stream de cambios en configuración
  Stream<AppSettings> watchSettings();
}
