import 'package:flutter/foundation.dart';
import '../../models/media_item_model.dart';
import '../../models/podcast_show_model.dart';
import '../../services/lofi_service.dart';
import '../../services/music_engine_service.dart';
import '../../services/podcast_service.dart';
import '../../services/radio_service.dart';

/// Coordinates data loading and unified search across Shrutivi's Dual Engines:
/// - Part 1: Trending Music Engine (`enableMusicEngine == true`)
/// - Part 2: Safe Core Engine (Radio Browser, iTunes Podcasts, Curated Lo-Fi)
class CatalogProvider extends ChangeNotifier {
  final MusicEngineService _musicService;
  final RadioService _radioService;
  final PodcastService _podcastService;
  final LofiService _lofiService;

  bool _enableMusicEngine = true;
  bool _isLoadingHome = false;
  bool _isLoadingRadio = false;
  bool _isSearching = false;

  List<ShrutiviTrack> _trendingMusic = [];
  List<ShrutiviTrack> _lofiTracks = [];
  List<ShrutiviTrack> _radioStations = [];
  List<PodcastShow> _podcastShows = [];
  List<ShrutiviTrack> _podcastEpisodes = [];
  List<ShrutiviTrack> _searchResults = [];
  String _lastSearchQuery = '';

  CatalogProvider({
    required MusicEngineService musicService,
    RadioService? radioService,
    PodcastService? podcastService,
    LofiService? lofiService,
  })  : _musicService = musicService,
        _radioService = radioService ?? RadioService(),
        _podcastService = podcastService ?? PodcastService(),
        _lofiService = lofiService ?? LofiService() {
    _lofiTracks = _lofiService.getCuratedTracks();
  }

  bool get enableMusicEngine => _enableMusicEngine;
  bool get isLoadingHome => _isLoadingHome;
  bool get isLoadingRadio => _isLoadingRadio;
  bool get isSearching => _isSearching;

  List<ShrutiviTrack> get lofiTracks => _lofiTracks;
  List<ShrutiviTrack> get radioStations => _radioStations;
  List<PodcastShow> get podcastShows => _podcastShows;
  List<ShrutiviTrack> get podcastEpisodes => _podcastEpisodes;
  List<ShrutiviTrack> get trendingMusic =>
      _enableMusicEngine ? _trendingMusic : const [];
  List<ShrutiviTrack> get searchResults => _enableMusicEngine
      ? _searchResults
      : _searchResults.where((t) => t.sourceType != 'music').toList();
  String get lastSearchQuery => _lastSearchQuery;

  /// Featured track for the Home screen hero banner ("Midnight Horizons").
  ShrutiviTrack get heroTrack => _lofiTracks.first;

  /// Dynamically blends Listening Picks depending on whether Part 1 is enabled.
  List<ShrutiviTrack> get listeningPicks {
    final picks = <ShrutiviTrack>[];
    if (_enableMusicEngine && _trendingMusic.isNotEmpty) {
      picks.addAll(_trendingMusic.take(6));
    }
    picks.addAll(_lofiTracks.take(4));
    if (!_enableMusicEngine && _radioStations.isNotEmpty) {
      picks.addAll(_radioStations.take(4));
    }
    return picks;
  }

  void updateMusicEngineFlag(bool enabled) {
    if (_enableMusicEngine == enabled) return;
    _enableMusicEngine = enabled;
    if (enabled && _trendingMusic.isEmpty) {
      _loadMusicEngineOnly();
    }
    notifyListeners();
  }

  Future<void> loadInitialCatalog() async {
    _isLoadingHome = true;
    _lofiTracks = _lofiService.getCuratedTracks();
    notifyListeners();

    await Future.wait([
      loadRadioStations(),
      loadPodcasts(),
      if (_enableMusicEngine) _loadMusicEngineOnly(),
    ]);

    _isLoadingHome = false;
    notifyListeners();
  }

  Future<void> _loadMusicEngineOnly() async {
    try {
      final music = await _musicService.fetchTrendingMusic(limit: 12);
      if (music.isNotEmpty) {
        _trendingMusic = music;
        notifyListeners();
      }
    } catch (_) {}
  }

  Future<void> loadRadioStations({String query = ''}) async {
    _isLoadingRadio = true;
    notifyListeners();

    try {
      final stations = query.trim().isEmpty
          ? await _radioService.fetchIndianStations(limit: 40)
          : await _radioService.searchStations(query, limit: 35);
      _radioStations = stations.isNotEmpty ? stations : RadioService.fallbackStations;
    } catch (_) {
      if (_radioStations.isEmpty) {
        _radioStations = RadioService.fallbackStations;
      }
    }

    _isLoadingRadio = false;
    notifyListeners();
  }

  Future<void> loadPodcasts({String term = 'hindi podcast'}) async {
    try {
      final shows = await _podcastService.fetchPodcastShows(term: term, limit: 30);
      if (shows.isNotEmpty) {
        _podcastShows = shows;
        notifyListeners();
        final episodes = await _podcastService.fetchTopPodcastEpisodes(
          term: term,
          showCount: 4,
        );
        if (episodes.isNotEmpty) {
          _podcastEpisodes = episodes;
          notifyListeners();
        }
      }
    } catch (_) {}
  }

  Future<List<ShrutiviTrack>> fetchPodcastShowEpisodes(PodcastShow show) {
    return _podcastService.fetchEpisodesFromFeed(show, maxEpisodes: 30);
  }

  /// Unified debounced search across all active engines.
  Future<void> searchAll(String query) async {
    final trimmed = query.trim();
    _lastSearchQuery = trimmed;
    if (trimmed.isEmpty) {
      _searchResults = [];
      _isSearching = false;
      notifyListeners();
      return;
    }

    _isSearching = true;
    notifyListeners();

    final lofiMatches = _lofiService.search(trimmed);
    final futures = <Future<List<ShrutiviTrack>>>[
      _radioService.searchStations(trimmed, limit: 12),
      _podcastService.fetchTopPodcastEpisodes(term: trimmed, showCount: 3),
      if (_enableMusicEngine) _musicService.searchMusic(trimmed, limit: 12),
    ];

    final results = await Future.wait(futures);
    final combined = <ShrutiviTrack>[
      if (_enableMusicEngine && results.length > 2) ...results[2],
      ...lofiMatches,
      ...results[1],
      ...results[0],
    ];

    _searchResults = combined;
    _isSearching = false;
    notifyListeners();
  }

  /// Loads tracks for a specific Explore category card.
  Future<List<ShrutiviTrack>> fetchCategoryTracks({
    required String query,
    required String sourceFilter,
  }) async {
    switch (sourceFilter) {
      case 'music':
        if (!_enableMusicEngine) return _lofiService.getCuratedTracks();
        return _musicService.searchMusic(query, limit: 20);
      case 'lofi':
        final localMatches = _lofiService.search(query);
        return localMatches.isNotEmpty
            ? localMatches
            : _lofiService.getCuratedTracks();
      case 'podcast':
        return _podcastService.fetchTopPodcastEpisodes(term: query, showCount: 6);
      case 'radio':
        return _radioService.searchStations(query, limit: 25);
      default:
        final lofi = _lofiService.search(query);
        if (_enableMusicEngine) {
          final music = await _musicService.searchMusic(query, limit: 15);
          return [...music, ...lofi];
        }
        return lofi.isNotEmpty ? lofi : _lofiService.getCuratedTracks();
    }
  }
}
