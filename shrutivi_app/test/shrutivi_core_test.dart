import 'package:flutter_test/flutter_test.dart';
import 'package:shrutivi/core/utils/version_utils.dart';
import 'package:shrutivi/models/media_item_model.dart';
import 'package:shrutivi/models/playlist_model.dart';
import 'package:shrutivi/models/remote_config_model.dart';
import 'package:shrutivi/services/whatsapp_share_service.dart';

void main() {
  group('RemoteConfigModel', () {
    test('parses remote flags accurately', () {
      final config = RemoteConfigModel.fromJson({
        'enable_music_engine': false,
        'show_ads': true,
        'latest_version': '1.2.0',
        'apk_download_url': 'https://example.com/shrutivi.apk',
        'announcement_text': 'New update live!',
      });

      expect(config.enableMusicEngine, isFalse);
      expect(config.showAds, isTrue);
      expect(config.latestVersion, '1.2.0');
      expect(config.apkDownloadUrl, 'https://example.com/shrutivi.apk');
      expect(config.announcementText, 'New update live!');
    });

    test('uses safe defaults on empty json', () {
      final config = RemoteConfigModel.fromJson(const {});
      expect(config.enableMusicEngine, isTrue);
      expect(config.showAds, isFalse);
      expect(config.latestVersion, '1.0.0');
    });
  });

  group('VersionUtils', () {
    test('detects newer semantic versions correctly', () {
      expect(VersionUtils.isNewerVersion('1.0.1', '1.0.0'), isTrue);
      expect(VersionUtils.isNewerVersion('1.1.0', '1.0.9'), isTrue);
      expect(VersionUtils.isNewerVersion('v2.0.0', '1.9.9'), isTrue);
      expect(VersionUtils.isNewerVersion('1.0.0', '1.0.0'), isFalse);
      expect(VersionUtils.isNewerVersion('0.9.9', '1.0.0'), isFalse);
    });

    test('formats durations cleanly', () {
      expect(VersionUtils.formatDuration(const Duration(seconds: 65)), '01:05');
      expect(
        VersionUtils.formatDuration(const Duration(hours: 1, minutes: 2, seconds: 3)),
        '1:02:03',
      );
    });
  });

  group('Data Protection Rule', () {
    test('hides music engine tracks when disabled without deleting them', () {
      const musicTrack = ShrutiviTrack(
        id: 'yt_123',
        title: 'Bollywood Hit',
        artist: 'Artist',
        artworkUrl: '',
        streamUrl: '',
        sourceType: 'music',
      );
      const podcastTrack = ShrutiviTrack(
        id: 'pod_1',
        title: 'Hindi Story',
        artist: 'Podcaster',
        artworkUrl: '',
        streamUrl: 'https://example.com/ep.mp3',
        sourceType: 'podcast',
      );
      const radioTrack = ShrutiviTrack(
        id: 'rad_1',
        title: 'Mirchi Live',
        artist: 'India',
        artworkUrl: '',
        streamUrl: 'https://example.com/stream.mp3',
        sourceType: 'radio',
        isLive: true,
      );

      final playlist = UserPlaylist(
        id: 'pl_1',
        name: 'Mix',
        tracks: const [musicTrack, podcastTrack, radioTrack],
        createdAt: DateTime(2026, 1, 1),
      );

      expect(playlist.visibleTracks(enableMusicEngine: true).length, 3);
      final safeTracks = playlist.visibleTracks(enableMusicEngine: false);
      expect(safeTracks.length, 2);
      expect(safeTracks.any((t) => t.sourceType == 'music'), isFalse);
      // Underlying tracks remain preserved in playlist.tracks
      expect(playlist.tracks.length, 3);
    });
  });

  group('WhatsAppShareService', () {
    test('builds formatted track share message with download URL', () {
      const track = ShrutiviTrack(
        id: 'pod_99',
        title: 'Mindful Mornings',
        artist: 'Aarav',
        artworkUrl: '',
        streamUrl: 'https://example.com/audio.mp3',
        sourceType: 'podcast',
      );

      final msg = WhatsAppShareService.buildTrackShareMessage(
        track,
        appDownloadUrl: 'https://shrutivi.netlify.app',
      );

      expect(msg, contains('Mindful Mornings'));
      expect(msg, contains('Aarav'));
      expect(msg, contains('https://shrutivi.netlify.app'));
    });

    test('builds app invite message with Shrutivi branding', () {
      final msg = WhatsAppShareService.buildAppInviteMessage(
        appDownloadUrl: 'https://shrutivi.netlify.app',
      );
      expect(msg, contains('Shrutivi — Feel Every Frequency'));
      expect(msg, contains('https://shrutivi.netlify.app'));
    });
  });
}
