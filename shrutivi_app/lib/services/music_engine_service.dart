import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:youtube_explode_dart/youtube_explode_dart.dart';
import '../core/constants/app_constants.dart';
import '../models/media_item_model.dart';

/// PART 1 — Trending Music Engine (Controlled by `enable_music_engine` flag).
///
/// Uses client-side extraction via `youtube_explode_dart` with automatic
/// fallback to public Piped and Invidious API endpoints. Every returned item
/// is tagged internally with `sourceType: "music"`.
class MusicEngineService {
  final YoutubeExplode _yt = YoutubeExplode();
  final Map<String, _CachedStream> _streamCache = {};

  static const List<String> _defaultTrendingQueries = [
    'Top Hindi Bollywood Hits Audio',
    'Trending Punjabi Songs Audio',
    'Global Pop Chill Hits Audio',
  ];

  /// Searches trending Bollywood, Punjabi, and global audio tracks.
  Future<List<ShrutiviTrack>> fetchTrendingMusic({int limit = 15}) async {
    for (final query in _defaultTrendingQueries) {
      final results = await searchMusic(query, limit: limit);
      if (results.isNotEmpty) return results;
    }
    return const [];
  }

  /// Searches tracks via `youtube_explode_dart` first, falling back to
  /// public Piped / Invidious search APIs if needed.
  Future<List<ShrutiviTrack>> searchMusic(
    String query, {
    int limit = 15,
  }) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) return fetchTrendingMusic(limit: limit);

    // 1. Primary: youtube_explode_dart search
    try {
      final searchList = await _yt.search
          .search('$trimmed audio')
          .timeout(const Duration(seconds: 9));

      final tracks = <ShrutiviTrack>[];
      for (final video in searchList.take(limit)) {
        final durationSec = video.duration?.inSeconds ?? 0;
        // Skip ultra-long mixes (> 20 mins) or tiny clips (< 20s) for music feed.
        if (durationSec > 0 && (durationSec < 20 || durationSec > 1200)) {
          continue;
        }
        tracks.add(
          ShrutiviTrack(
            id: 'yt_${video.id.value}',
            title: _cleanTitle(video.title),
            artist: video.author,
            artworkUrl: video.thumbnails.highResUrl,
            streamUrl: '', // Resolved lazily on play for instant feed load
            sourceType: 'music',
            durationSeconds: durationSec,
            description: video.description,
            lyricsOrNotes:
                'Track: ${video.title}\nChannel: ${video.author}\n\nStreamed via Shrutivi Trending Music Engine.',
            isLive: false,
            externalVideoId: video.id.value,
            tags: const ['music', 'trending'],
          ),
        );
      }
      if (tracks.isNotEmpty) return tracks;
    } catch (_) {
      // Fall through to Piped / Invidious fallback instances
    }

    // 2. Secondary fallback: Piped API instances
    for (final base in AppConstants.pipedInstances) {
      try {
        final encoded = Uri.encodeQueryComponent('$trimmed audio');
        final uri = Uri.parse('$base/search?q=$encoded&filter=music_songs');
        final resp = await http.get(uri).timeout(const Duration(seconds: 6));
        if (resp.statusCode == 200) {
          final parsed = _parsePipedSearch(resp.body, limit: limit);
          if (parsed.isNotEmpty) return parsed;
        }
      } catch (_) {
        continue;
      }
    }

    // 3. Tertiary fallback: Invidious API instances
    for (final base in AppConstants.invidiousInstances) {
      try {
        final encoded = Uri.encodeQueryComponent('$trimmed audio');
        final uri = Uri.parse('$base/api/v1/search?q=$encoded&type=video');
        final resp = await http.get(uri).timeout(const Duration(seconds: 6));
        if (resp.statusCode == 200) {
          final parsed = _parseInvidiousSearch(resp.body, limit: limit);
          if (parsed.isNotEmpty) return parsed;
        }
      } catch (_) {
        continue;
      }
    }

    return const [];
  }

  /// Resolves a playable audio-only stream URL for a [ShrutiviTrack] with
  /// [sourceType] == `"music"`. Uses a 25-minute in-memory cache.
  Future<String?> resolveAudioStreamUrl(ShrutiviTrack track) async {
    if (track.streamUrl.startsWith('http')) {
      return track.streamUrl;
    }

    final videoId = track.externalVideoId ??
        (track.id.startsWith('yt_') ? track.id.substring(3) : '');
    if (videoId.isEmpty) return null;

    final cached = _streamCache[videoId];
    if (cached != null && !cached.isExpired) {
      return cached.url;
    }

    // 1. Primary: youtube_explode_dart manifest audio-only stream
    try {
      final manifest = await _yt.videos.streamsClient
          .getManifest(videoId)
          .timeout(const Duration(seconds: 10));

      final audioStreams = manifest.audioOnly.toList();
      if (audioStreams.isNotEmpty) {
        // Prefer MP4/AAC streams for universal Android ExoPlayer compatibility.
        audioStreams.sort((a, b) {
          final aIsMp4 = a.container.name.toLowerCase() == 'mp4' ? 1 : 0;
          final bIsMp4 = b.container.name.toLowerCase() == 'mp4' ? 1 : 0;
          if (aIsMp4 != bIsMp4) return bIsMp4.compareTo(aIsMp4);
          return b.bitrate.bitsPerSecond.compareTo(a.bitrate.bitsPerSecond);
        });
        final url = audioStreams.first.url.toString();
        _streamCache[videoId] = _CachedStream(
          url: url,
          expiresAt: DateTime.now().add(const Duration(minutes: 25)),
        );
        return url;
      }
    } catch (_) {}

    // 2. Fallback: Piped streams endpoint
    for (final base in AppConstants.pipedInstances) {
      try {
        final resp = await http
            .get(Uri.parse('$base/streams/$videoId'))
            .timeout(const Duration(seconds: 7));
        if (resp.statusCode == 200) {
          final data = jsonDecode(resp.body);
          if (data is Map && data['audioStreams'] is List) {
            final streams = (data['audioStreams'] as List)
                .whereType<Map>()
                .where((s) => (s['url'] ?? '').toString().startsWith('http'))
                .toList();
            if (streams.isNotEmpty) {
              streams.sort((a, b) {
                final aBit = (a['bitrate'] is num) ? (a['bitrate'] as num).toInt() : 0;
                final bBit = (b['bitrate'] is num) ? (b['bitrate'] as num).toInt() : 0;
                return bBit.compareTo(aBit);
              });
              final url = streams.first['url'].toString();
              _streamCache[videoId] = _CachedStream(
                url: url,
                expiresAt: DateTime.now().add(const Duration(minutes: 25)),
              );
              return url;
            }
          }
        }
      } catch (_) {
        continue;
      }
    }

    // 3. Fallback: Invidious video endpoint
    for (final base in AppConstants.invidiousInstances) {
      try {
        final resp = await http
            .get(Uri.parse('$base/api/v1/videos/$videoId'))
            .timeout(const Duration(seconds: 7));
        if (resp.statusCode == 200) {
          final data = jsonDecode(resp.body);
          if (data is Map && data['adaptiveFormats'] is List) {
            final audioFormats = (data['adaptiveFormats'] as List)
                .whereType<Map>()
                .where((f) =>
                    (f['type'] ?? '').toString().startsWith('audio/') &&
                    (f['url'] ?? '').toString().startsWith('http'))
                .toList();
            if (audioFormats.isNotEmpty) {
              final url = audioFormats.first['url'].toString();
              _streamCache[videoId] = _CachedStream(
                url: url,
                expiresAt: DateTime.now().add(const Duration(minutes: 25)),
              );
              return url;
            }
          }
        }
      } catch (_) {
        continue;
      }
    }

    return null;
  }

  List<ShrutiviTrack> _parsePipedSearch(String body, {required int limit}) {
    final decoded = jsonDecode(body);
    final rawList = decoded is Map && decoded['items'] is List
        ? decoded['items'] as List
        : const [];
    final tracks = <ShrutiviTrack>[];

    for (final raw in rawList.take(limit)) {
      if (raw is! Map) continue;
      final urlPath = (raw['url'] ?? '').toString();
      final match = RegExp(r'v=([a-zA-Z0-9_-]{6,})').firstMatch(urlPath);
      final videoId = match?.group(1) ?? '';
      if (videoId.isEmpty) continue;

      tracks.add(
        ShrutiviTrack(
          id: 'yt_$videoId',
          title: _cleanTitle((raw['title'] ?? 'Track').toString()),
          artist: (raw['uploaderName'] ?? 'Artist').toString(),
          artworkUrl: (raw['thumbnail'] ?? '').toString(),
          streamUrl: '',
          sourceType: 'music',
          durationSeconds:
              (raw['duration'] is num) ? (raw['duration'] as num).toInt() : 0,
          externalVideoId: videoId,
          tags: const ['music', 'trending'],
        ),
      );
    }
    return tracks;
  }

  List<ShrutiviTrack> _parseInvidiousSearch(String body, {required int limit}) {
    final decoded = jsonDecode(body);
    if (decoded is! List) return const [];
    final tracks = <ShrutiviTrack>[];

    for (final raw in decoded.take(limit)) {
      if (raw is! Map) continue;
      final videoId = (raw['videoId'] ?? '').toString();
      if (videoId.isEmpty) continue;
      final thumbs = raw['videoThumbnails'] is List
          ? raw['videoThumbnails'] as List
          : const [];
      final thumbUrl = thumbs.isNotEmpty && thumbs.first is Map
          ? (thumbs.first['url'] ?? '').toString()
          : 'https://i.ytimg.com/vi/$videoId/hqdefault.jpg';

      tracks.add(
        ShrutiviTrack(
          id: 'yt_$videoId',
          title: _cleanTitle((raw['title'] ?? 'Track').toString()),
          artist: (raw['author'] ?? 'Artist').toString(),
          artworkUrl: thumbUrl,
          streamUrl: '',
          sourceType: 'music',
          durationSeconds: (raw['lengthSeconds'] is num)
              ? (raw['lengthSeconds'] as num).toInt()
              : 0,
          externalVideoId: videoId,
          tags: const ['music', 'trending'],
        ),
      );
    }
    return tracks;
  }

  String _cleanTitle(String raw) {
    return raw
        .replaceAll(RegExp(r'\(Official.*?\)', caseSensitive: false), '')
        .replaceAll(RegExp(r'\[Official.*?\]', caseSensitive: false), '')
        .replaceAll(RegExp(r'\(Full Audio.*?\)', caseSensitive: false), '')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }

  void dispose() {
    _yt.close();
  }
}

class _CachedStream {
  final String url;
  final DateTime expiresAt;

  _CachedStream({required this.url, required this.expiresAt});

  bool get isExpired => DateTime.now().isAfter(expiresAt);
}
