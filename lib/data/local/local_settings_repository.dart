/// Implementación local del repositorio de configuración
/// Almacena settings en memoria (para MVP)
library;

import 'dart:async';
import '../../domain/entities/app_settings.dart';
import '../../domain/repositories/settings_repository.dart';

class LocalSettingsRepository implements SettingsRepository {
  AppSettings _settings = const AppSettings();
  final _controller = StreamController<AppSettings>.broadcast();
  bool _firstRunComplete = false;

  LocalSettingsRepository();

  @override
  Future<AppSettings> getSettings() async {
    return _settings;
  }

  @override
  Future<void> saveSettings(AppSettings settings) async {
    _settings = settings;
    _controller.add(_settings);
  }

  @override
  Future<void> resetToDefaults() async {
    _settings = const AppSettings();
    _controller.add(_settings);
  }

  @override
  Future<bool> isFirstRun() async {
    return !_firstRunComplete;
  }

  @override
  Future<void> markFirstRunComplete() async {
    _firstRunComplete = true;
  }

  @override
  Stream<AppSettings> watchSettings() => _controller.stream;

  void dispose() {
    _controller.close();
  }
}
