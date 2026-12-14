import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../core/constants/app_constants.dart';
import '../models/remote_config_model.dart';

/// Fetches Shrutivi's remote `config.json` from GitHub Raw URL on launch
/// and caches it locally in [SharedPreferences] for offline resilience.
class RemoteConfigService {
  static const String _cacheKey = 'shrutivi_remote_config_cache_v1';

  Future<RemoteConfigModel> fetchConfig({String? customUrl}) async {
    final prefs = await SharedPreferences.getInstance();
    final url = customUrl ?? AppConstants.remoteConfigUrl;

    try {
      final response = await http
          .get(Uri.parse(url))
          .timeout(const Duration(seconds: 6));

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        if (decoded is Map<String, dynamic>) {
          final config = RemoteConfigModel.fromJson(decoded);
          await prefs.setString(_cacheKey, jsonEncode(config.toJson()));
          return config;
        }
      }
    } catch (_) {
      // Fall through silently to cached or default config when offline or 404.
    }

    return loadCachedConfig(prefs: prefs);
  }

  Future<RemoteConfigModel> loadCachedConfig({
    SharedPreferences? prefs,
  }) async {
    final store = prefs ?? await SharedPreferences.getInstance();
    final raw = store.getString(_cacheKey);
    if (raw != null && raw.isNotEmpty) {
      try {
        final decoded = jsonDecode(raw);
        if (decoded is Map<String, dynamic>) {
          return RemoteConfigModel.fromJson(decoded);
        }
      } catch (_) {}
    }
    return RemoteConfigModel.defaults();
  }

  Future<void> saveLocalOverride(RemoteConfigModel config) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_cacheKey, jsonEncode(config.toJson()));
  }
}
