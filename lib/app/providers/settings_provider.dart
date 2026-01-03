/// Provider de configuración con Riverpod
/// Maneja el estado de settings global
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/app_settings.dart';
import '../../domain/repositories/settings_repository.dart';
import 'repositories_provider.dart';

/// Provider del estado de configuración
final settingsProvider = FutureProvider<AppSettings>((ref) async {
  final repo = ref.watch(settingsRepositoryProvider);
  return repo.getSettings();
});

/// Notifier para modificar configuración
class SettingsNotifier extends StateNotifier<AppSettings> {
  final SettingsRepository _repository;

  SettingsNotifier(this._repository) : super(const AppSettings());

  Future<void> load() async {
    state = await _repository.getSettings();
  }

  Future<void> updateSettings(AppSettings newSettings) async {
    await _repository.saveSettings(newSettings);
    state = newSettings;
  }

  Future<void> toggleFirebase(bool value) async {
    final updated = state.copyWith(useFirebase: value);
    await updateSettings(updated);
  }

  Future<void> toggleNotion(bool value) async {
    final updated = state.copyWith(useNotion: value);
    await updateSettings(updated);
  }

  Future<void> toggleN8n(bool value) async {
    final updated = state.copyWith(useN8n: value);
    await updateSettings(updated);
  }

  Future<void> toggleLocalAi(bool value) async {
    final updated = state.copyWith(useLocalAi: value);
    await updateSettings(updated);
  }

  Future<void> updateNotionCredentials(String token, String databaseId) async {
    final updated = state.copyWith(
      notionToken: token,
      notionDatabaseId: databaseId,
    );
    await updateSettings(updated);
  }

  Future<void> updateN8nUrl(String url) async {
    final updated = state.copyWith(n8nWebhookUrl: url);
    await updateSettings(updated);
  }

  Future<void> updateLocalAi(String endpoint, String model) async {
    final updated = state.copyWith(
      localAiEndpoint: endpoint,
      localAiModel: model,
    );
    await updateSettings(updated);
  }

  Future<void> resetToDefaults() async {
    await _repository.resetToDefaults();
    state = const AppSettings();
  }
}

/// Provider del notifier de configuración
final settingsNotifierProvider =
    StateNotifierProvider<SettingsNotifier, AppSettings>((ref) {
  final repo = ref.watch(settingsRepositoryProvider);
  return SettingsNotifier(repo);
});
