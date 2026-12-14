import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:xml/xml.dart';
import '../core/constants/app_constants.dart';
import '../models/media_item_model.dart';
import '../models/podcast_show_model.dart';

/// Safe Core Engine: Fetches free podcasts via the iTunes Search API and parses
/// public RSS XML feeds using the `xml` package (`sourceType: "podcast"`).
class PodcastService {
  static const Map<String, String> _headers = {
    'User-Agent': 'ShrutiviAudioApp/1.0',
    'Accept': 'application/json, application/xml, text/xml',
  };

  Future<List<PodcastShow>> fetchPodcastShows({
    String term = 'hindi podcast',
    int limit = 30,
  }) async {
    try {
      final encoded = Uri.encodeQueryComponent(term.trim().isEmpty ? 'hindi podcast' : term.trim());
      final uri = Uri.parse(
        '${AppConstants.itunesPodcastSearchBase}?term=$encoded&media=podcast&limit=$limit',
      );
      final response = await http
          .get(uri, headers: _headers)
          .timeout(const Duration(seconds: 8));

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        if (decoded is Map && decoded['results'] is List) {
          final results = decoded['results'] as List;
          return results
              .whereType<Map>()
              .map((m) => PodcastShow.fromItunesJson(Map<String, dynamic>.from(m)))
              .where((show) => show.feedUrl.startsWith('http'))
              .toList();
        }
      }
    } catch (_) {}
    return const [];
  }

  /// Parses episodes from a podcast show's public RSS XML feed.
  Future<List<ShrutiviTrack>> fetchEpisodesFromFeed(
    PodcastShow show, {
    int maxEpisodes = 25,
  }) async {
    if (show.feedUrl.isEmpty) return const [];

    try {
      final response = await http
          .get(Uri.parse(show.feedUrl), headers: _headers)
          .timeout(const Duration(seconds: 10));

      if (response.statusCode != 200) return const [];

      final document = XmlDocument.parse(utf8.decode(response.bodyBytes, allowMalformed: true));
      final items = document.findAllElements('item');
      final episodes = <ShrutiviTrack>[];

      for (final item in items.take(maxEpisodes)) {
        final enclosure = item.findElements('enclosure').firstOrNull;
        final audioUrl = enclosure?.getAttribute('url')?.trim() ?? '';
        if (audioUrl.isEmpty || !audioUrl.startsWith('http')) continue;

        final epTitle = _readText(item, 'title') ?? 'Episode';
        final rawDesc = _readText(item, 'description') ??
            _readText(item, 'itunes:summary') ??
            '';
        final cleanDesc = _stripHtml(rawDesc);
        final durationStr = _readText(item, 'itunes:duration') ?? '';
        final durationSeconds = _parseItunesDuration(durationStr);

        final epArtwork = item
                .findElements('itunes:image')
                .firstOrNull
                ?.getAttribute('href') ??
            show.artworkUrl;

        final guid = _readText(item, 'guid') ?? '$epTitle-$audioUrl';

        episodes.add(
          ShrutiviTrack(
            id: 'pod_${show.collectionId}_${guid.hashCode}',
            title: epTitle,
            artist: show.title,
            artworkUrl: epArtwork.isNotEmpty ? epArtwork : show.artworkUrl,
            streamUrl: audioUrl,
            sourceType: 'podcast',
            durationSeconds: durationSeconds,
            description: cleanDesc.isNotEmpty ? cleanDesc : 'By ${show.author}',
            lyricsOrNotes:
                'Show: ${show.title}\nHost: ${show.author}\n\n${cleanDesc.isNotEmpty ? cleanDesc : 'Streamed directly via public RSS feed.'}',
            isLive: false,
            podcastFeedUrl: show.feedUrl,
            tags: ['podcast', show.genre.toLowerCase()],
          ),
        );
      }
      return episodes;
    } catch (_) {
      return const [];
    }
  }

  /// Fetches a quick playable list of top Hindi podcast episodes for Home/Search.
  Future<List<ShrutiviTrack>> fetchTopPodcastEpisodes({
    String term = 'hindi podcast',
    int showCount = 4,
  }) async {
    final shows = await fetchPodcastShows(term: term, limit: 15);
    if (shows.isEmpty) return const [];

    final selectedShows = shows.take(showCount).toList();
    final futures = selectedShows.map(
      (show) => fetchEpisodesFromFeed(show, maxEpisodes: 2),
    );
    final results = await Future.wait(futures);
    return results.expand((list) => list).toList();
  }

  String? _readText(XmlElement parent, String tag) {
    final el = parent.findElements(tag).firstOrNull;
    final text = el?.innerText.trim();
    return (text == null || text.isEmpty) ? null : text;
  }

  String _stripHtml(String html) {
    return html
        .replaceAll(RegExp(r'<[^>]*>'), ' ')
        .replaceAll('&nbsp;', ' ')
        .replaceAll('&amp;', '&')
        .replaceAll('&quot;', '"')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }

  int _parseItunesDuration(String raw) {
    if (raw.isEmpty) return 0;
    final asInt = int.tryParse(raw);
    if (asInt != null) return asInt;
    final parts = raw.split(':').map((e) => int.tryParse(e.trim()) ?? 0).toList();
    if (parts.length == 2) return parts[0] * 60 + parts[1];
    if (parts.length == 3) return parts[0] * 3600 + parts[1] * 60 + parts[2];
    return 0;
  }
}
