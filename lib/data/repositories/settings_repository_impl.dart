import '../../domain/entities/app_settings.dart';
import '../../domain/repositories/settings_repository.dart';
import '../datasources/settings_local_datasource.dart';

class SettingsRepositoryImpl implements SettingsRepository {
  final SettingsLocalDataSource _dataSource;

  SettingsRepositoryImpl(this._dataSource);

  @override
  AppSettings getSettings() => _dataSource.getSettings();

  @override
  Future<void> saveSettings(AppSettings settings) =>
      _dataSource.saveSettings(settings);
}
