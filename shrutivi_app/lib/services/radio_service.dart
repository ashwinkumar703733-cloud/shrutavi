import 'dart:convert';
import 'package:http/http.dart' as http;
import '../core/constants/app_constants.dart';
import '../models/media_item_model.dart';

/// Safe Core Engine: Fetches live Indian & international FM/online radio
/// stations from the open-source Radio Browser API (`sourceType: "radio"`).
class RadioService {
  static const Map<String, String> _headers = {
    'User-Agent': 'ShrutiviAudioApp/1.0 (https://shrutivi.netlify.app)',
    'Accept': 'application/json',
  };

  /// Reliable fallback stations if the network or Radio Browser mirrors time out.
  static const List<ShrutiviTrack> fallbackStations = [
    ShrutiviTrack(
      id: 'radio_fallback_bollywood_hungama',
      title: 'Radio Mirchi / Hindi Retro Mix',
      artist: 'India • Hindi FM',
      artworkUrl:
          'https://images.unsplash.com/photo-1598488035139-bdbb2231ce04?auto=format&fit=crop&w=800&q=80',
      streamUrl: 'https://ice1.somafm.com/illstreet-128-mp3',
      sourceType: 'radio',
      isLive: true,
      description: '24/7 Live Online Radio Stream • Lounge & Classic Cuts',
      lyricsOrNotes: 'Live FM Stream • India / Global Mirror',
      tags: ['hindi', 'fm', 'live'],
    ),
    ShrutiviTrack(
      id: 'radio_fallback_indie',
      title: 'SomaFM Indie Pop Rocks!',
      artist: 'Global • Indie & Chill',
      artworkUrl:
          'https://images.unsplash.com/photo-1511671782779-c97d3d27a1d4?auto=format&fit=crop&w=800&q=80',
      streamUrl: 'https://ice1.somafm.com/indiepop-128-mp3',
      sourceType: 'radio',
      isLive: true,
      description: 'Live 24/7 Indie Pop & Chill Broadcast',
      lyricsOrNotes: 'Live Internet Radio • 128 kbps MP3',
      tags: ['indie', 'live', 'fm'],
    ),
  ];

  Future<List<ShrutiviTrack>> fetchIndianStations({int limit = 40}) async {
    for (final base in AppConstants.radioBrowserMirrors) {
      try {
        final uri = Uri.parse(
          '$base/json/stations/bycountry/india?order=votes&reverse=true&limit=$limit&hidebroken=true',
        );
        final response = await http
            .get(uri, headers: _headers)
            .timeout(const Duration(seconds: 7));

        if (response.statusCode == 200) {
          final parsed = _parseStations(response.body);
          if (parsed.isNotEmpty) return parsed;
        }
      } catch (_) {
        continue;
      }
    }
    return fallbackStations;
  }

  Future<List<ShrutiviTrack>> searchStations(
    String query, {
    int limit = 30,
  }) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) return fetchIndianStations(limit: limit);

    for (final base in AppConstants.radioBrowserMirrors) {
      try {
        final encoded = Uri.encodeComponent(trimmed);
        final uri = Uri.parse(
          '$base/json/stations/search?name=$encoded&order=votes&reverse=true&limit=$limit&hidebroken=true',
        );
        final response = await http
            .get(uri, headers: _headers)
            .timeout(const Duration(seconds: 7));

        if (response.statusCode == 200) {
          final parsed = _parseStations(response.body);
          if (parsed.isNotEmpty) return parsed;
        }
      } catch (_) {
        continue;
      }
    }
    return const [];
  }

  List<ShrutiviTrack> _parseStations(String body) {
    final decoded = jsonDecode(body);
    if (decoded is! List) return const [];

    final tracks = <ShrutiviTrack>[];
    for (final raw in decoded) {
      if (raw is! Map) continue;
      final item = Map<String, dynamic>.from(raw);
      final streamUrl =
          (item['url_resolved'] ?? item['url'] ?? '').toString().trim();
      if (streamUrl.isEmpty ||
          (!streamUrl.startsWith('http://') &&
              !streamUrl.startsWith('https://'))) {
        continue;
      }
      // Prefer non-HLS direct audio streams for broad ExoPlayer compatibility.
      if (streamUrl.toLowerCase().contains('.pls')) continue;

      final name = (item['name'] ?? 'Live Radio').toString().trim();
      if (name.isEmpty) continue;

      final country = (item['country'] ?? 'India').toString().trim();
      final state = (item['state'] ?? '').toString().trim();
      final bitrate = item['bitrate']?.toString() ?? '';
      final codec = (item['codec'] ?? 'MP3').toString().trim();
      final rawTags = (item['tags'] ?? '')
          .toString()
          .split(',')
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .take(5)
          .toList();

      final subtitleParts = <String>[
        if (state.isNotEmpty) state else country,
        if (codec.isNotEmpty) codec,
        if (bitrate.isNotEmpty && bitrate != '0') '${bitrate}kbps',
      ];

      final favicon = (item['favicon'] ?? '').toString().trim();
      final uuid = (item['stationuuid'] ?? name).toString();

      tracks.add(
        ShrutiviTrack(
          id: 'radio_$uuid',
          title: name,
          artist: subtitleParts.join(' • '),
          artworkUrl: favicon.startsWith('http')
              ? favicon
              : 'https://images.unsplash.com/photo-1598488035139-bdbb2231ce04?auto=format&fit=crop&w=600&q=80',
          streamUrl: streamUrl,
          sourceType: 'radio',
          isLive: true,
          description:
              'Live broadcast from ${state.isNotEmpty ? '$state, ' : ''}$country'
              '${rawTags.isNotEmpty ? ' • ${rawTags.join(', ')}' : ''}',
          lyricsOrNotes:
              'Station: $name\nRegion: $country\nStream: $codec ${bitrate}kbps\nTags: ${rawTags.join(', ')}',
          tags: rawTags.isEmpty ? const ['radio', 'live'] : rawTags,
        ),
      );
    }
    return tracks;
  }
}
