import 'package:flutter/foundation.dart';
import 'package:package_info_plus/package_info_plus.dart';
import '../constants/app_constants.dart';
import '../utils/version_utils.dart';
import '../../models/remote_config_model.dart';
import '../../services/remote_config_service.dart';

/// Manages the remote `config.json` Kill Switch, monetization toggle,
/// announcements, and APK auto-updater state.
class ConfigProvider extends ChangeNotifier {
  final RemoteConfigService _service;

  RemoteConfigModel _config = RemoteConfigModel.defaults();
  String _installedVersion = AppConstants.fallbackAppVersion;
  bool _isLoading = false;
  bool _updateDismissed = false;

  ConfigProvider({RemoteConfigService? service})
      : _service = service ?? RemoteConfigService();

  RemoteConfigModel get config => _config;
  bool get enableMusicEngine => _config.enableMusicEngine;
  bool get showAds => _config.showAds;
  String get latestVersion => _config.latestVersion;
  String get apkDownloadUrl => _config.apkDownloadUrl;
  String get announcementText => _config.announcementText;
  String get installedVersion => _installedVersion;
  bool get isLoading => _isLoading;

  bool get isUpdateAvailable =>
      !_updateDismissed &&
      VersionUtils.isNewerVersion(_config.latestVersion, _installedVersion);

  Future<void> initialize() async {
    _isLoading = true;
    notifyListeners();

    try {
      final info = await PackageInfo.fromPlatform();
      if (info.version.isNotEmpty) {
        _installedVersion = info.version;
      }
    } catch (_) {}

    _config = await _service.loadCachedConfig();
    notifyListeners();

    _config = await _service.fetchConfig();
    _isLoading = false;
    notifyListeners();
  }

  Future<void> refreshConfig() async {
    _isLoading = true;
    notifyListeners();
    _config = await _service.fetchConfig();
    _isLoading = false;
    notifyListeners();
  }

  /// Local debug/preview toggle to test the Dual-Engine Kill Switch cleanly.
  Future<void> setMusicEnginePreview(bool enabled) async {
    _config = _config.copyWith(enableMusicEngine: enabled);
    await _service.saveLocalOverride(_config);
    notifyListeners();
  }

  Future<void> setShowAdsPreview(bool enabled) async {
    _config = _config.copyWith(showAds: enabled);
    await _service.saveLocalOverride(_config);
    notifyListeners();
  }

  void dismissUpdate() {
    _updateDismissed = true;
    notifyListeners();
  }
}
