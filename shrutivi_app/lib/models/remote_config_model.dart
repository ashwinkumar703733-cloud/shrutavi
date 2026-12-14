import '../core/constants/app_constants.dart';

/// Remote JSON configuration for Shrutivi's Dual-Engine Kill Switch,
/// monetization visibility, announcements, and APK auto-updater.
class RemoteConfigModel {
  final bool enableMusicEngine;
  final bool showAds;
  final String latestVersion;
  final String apkDownloadUrl;
  final String announcementText;

  const RemoteConfigModel({
    required this.enableMusicEngine,
    required this.showAds,
    required this.latestVersion,
    required this.apkDownloadUrl,
    required this.announcementText,
  });

  factory RemoteConfigModel.defaults() {
    return const RemoteConfigModel(
      enableMusicEngine: true,
      showAds: false,
      latestVersion: AppConstants.fallbackAppVersion,
      apkDownloadUrl: AppConstants.fallbackApkUrl,
      announcementText: '',
    );
  }

  RemoteConfigModel copyWith({
    bool? enableMusicEngine,
    bool? showAds,
    String? latestVersion,
    String? apkDownloadUrl,
    String? announcementText,
  }) {
    return RemoteConfigModel(
      enableMusicEngine: enableMusicEngine ?? this.enableMusicEngine,
      showAds: showAds ?? this.showAds,
      latestVersion: latestVersion ?? this.latestVersion,
      apkDownloadUrl: apkDownloadUrl ?? this.apkDownloadUrl,
      announcementText: announcementText ?? this.announcementText,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'enable_music_engine': enableMusicEngine,
      'show_ads': showAds,
      'latest_version': latestVersion,
      'apk_download_url': apkDownloadUrl,
      'announcement_text': announcementText,
    };
  }

  factory RemoteConfigModel.fromJson(Map<String, dynamic> json) {
    return RemoteConfigModel(
      enableMusicEngine: json['enable_music_engine'] is bool
          ? json['enable_music_engine'] as bool
          : true,
      showAds: json['show_ads'] is bool ? json['show_ads'] as bool : false,
      latestVersion:
          (json['latest_version'] ?? AppConstants.fallbackAppVersion).toString(),
      apkDownloadUrl:
          (json['apk_download_url'] ?? AppConstants.fallbackApkUrl).toString(),
      announcementText: (json['announcement_text'] ?? '').toString(),
    );
  }
}
