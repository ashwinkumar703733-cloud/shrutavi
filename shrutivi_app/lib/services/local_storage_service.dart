import 'dart:convert';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/media_item_model.dart';
import '../models/playlist_model.dart';

/// Local-first persistence powered by Hive (`liked_tracks`, `playlists`,
/// `history`, `settings`).
///
/// DATA PROTECTION RULE:
/// Every stored track retains its `sourceType`. When `enableMusicEngine` is
/// false, `music` items are filtered out in memory on read without ever
/// deleting saved `music`, `podcast`, `radio`, or `lofi` records from disk.
class LocalStorageService {
  static const String _likedBoxName = 'shrutivi_liked_tracks';
  static const String _playlistsBoxName = 'shrutivi_playlists';
  static const String _historyBoxName = 'shrutivi_history';
  static const String _settingsBoxName = 'shrutivi_settings';

  late final Box<dynamic> _likedBox;
  late final Box<dynamic> _playlistsBox;
  late final Box<dynamic> _historyBox;
  late final Box<dynamic> _settingsBox;

  bool _initialized = false;

  Future<void> init() async {
    if (_initialized) return;
    await Hive.initFlutter();
    _likedBox = await Hive.openBox<dynamic>(_likedBoxName);
    _playlistsBox = await Hive.openBox<dynamic>(_playlistsBoxName);
    _historyBox = await Hive.openBox<dynamic>(_historyBoxName);
    _settingsBox = await Hive.openBox<dynamic>(_settingsBoxName);
    _initialized = true;
  }

  // --- Liked Tracks ---

  List<ShrutiviTrack> getLikedTracks({required bool enableMusicEngine}) {
    final items = <ShrutiviTrack>[];
    for (final raw in _likedBox.values) {
      if (raw is Map) {
        final track = ShrutiviTrack.fromJson(Map<String, dynamic>.from(raw));
        if (enableMusicEngine || track.sourceType != 'music') {
          items.add(track);
        }
      }
    }
    return items.reversed.toList();
  }

  bool isLiked(String trackId) => _likedBox.containsKey(trackId);

  Future<bool> toggleLike(ShrutiviTrack track) async {
    if (_likedBox.containsKey(track.id)) {
      await _likedBox.delete(track.id);
      return false;
    } else {
      await _likedBox.put(track.id, track.toJson());
      return true;
    }
  }

  // --- Custom Playlists ---

  List<UserPlaylist> getPlaylists() {
    final list = <UserPlaylist>[];
    for (final raw in _playlistsBox.values) {
      if (raw is Map) {
        list.add(UserPlaylist.fromJson(Map<String, dynamic>.from(raw)));
      }
    }
    list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return list;
  }

  Future<UserPlaylist> createPlaylist(String name, {String description = ''}) async {
    final playlist = UserPlaylist(
      id: 'pl_${DateTime.now().millisecondsSinceEpoch}',
      name: name.trim(),
      description: description.trim(),
      tracks: const [],
      createdAt: DateTime.now(),
    );
    await _playlistsBox.put(playlist.id, playlist.toJson());
    return playlist;
  }

  Future<void> savePlaylist(UserPlaylist playlist) async {
    await _playlistsBox.put(playlist.id, playlist.toJson());
  }

  Future<void> deletePlaylist(String playlistId) async {
    await _playlistsBox.delete(playlistId);
  }

  Future<void> addTrackToPlaylist(String playlistId, ShrutiviTrack track) async {
    final raw = _playlistsBox.get(playlistId);
    if (raw is! Map) return;
    final playlist = UserPlaylist.fromJson(Map<String, dynamic>.from(raw));
    if (playlist.tracks.any((t) => t.id == track.id)) return;
    final updated = playlist.copyWith(tracks: [...playlist.tracks, track]);
    await _playlistsBox.put(playlistId, updated.toJson());
  }

  Future<void> removeTrackFromPlaylist(String playlistId, String trackId) async {
    final raw = _playlistsBox.get(playlistId);
    if (raw is! Map) return;
    final playlist = UserPlaylist.fromJson(Map<String, dynamic>.from(raw));
    final updated = playlist.copyWith(
      tracks: playlist.tracks.where((t) => t.id != trackId).toList(),
    );
    await _playlistsBox.put(playlistId, updated.toJson());
  }

  // --- Listening History ---

  List<ShrutiviTrack> getHistory({required bool enableMusicEngine}) {
    final items = <ShrutiviTrack>[];
    for (final raw in _historyBox.values) {
      if (raw is Map) {
        final track = ShrutiviTrack.fromJson(Map<String, dynamic>.from(raw));
        if (enableMusicEngine || track.sourceType != 'music') {
          items.add(track);
        }
      }
    }
    return items.reversed.toList();
  }

  Future<void> recordHistory(ShrutiviTrack track) async {
    if (_historyBox.containsKey(track.id)) {
      await _historyBox.delete(track.id);
    }
    await _historyBox.put(track.id, track.toJson());
    // Keep last 50 history items
    if (_historyBox.length > 50) {
      final oldestKey = _historyBox.keys.first;
      await _historyBox.delete(oldestKey);
    }
  }

  // --- Settings ---

  String getEqualizerPreset() {
    return (_settingsBox.get('eq_preset') ?? 'Deep Obsidian').toString();
  }

  Future<void> setEqualizerPreset(String preset) async {
    await _settingsBox.put('eq_preset', preset);
  }

  // --- JSON Backup & Restore ---

  /// Exports ALL saved liked tracks (including hidden music items), playlists,
  /// history, and settings as a compact `.json` string.
  String exportBackupJson() {
    final likedAll = _likedBox.values
        .whereType<Map>()
        .map((m) => Map<String, dynamic>.from(m))
        .toList();
    final playlistsAll = _playlistsBox.values
        .whereType<Map>()
        .map((m) => Map<String, dynamic>.from(m))
        .toList();
    final historyAll = _historyBox.values
        .whereType<Map>()
        .map((m) => Map<String, dynamic>.from(m))
        .toList();
    final settingsAll = <String, dynamic>{};
    for (final key in _settingsBox.keys) {
      settingsAll[key.toString()] = _settingsBox.get(key);
    }

    final payload = {
      'app': 'Shrutivi',
      'backup_version': 1,
      'exported_at': DateTime.now().toIso8601String(),
      'liked_tracks': likedAll,
      'playlists': playlistsAll,
      'history': historyAll,
      'settings': settingsAll,
    };
    return const JsonEncoder.withIndent('  ').convert(payload);
  }

  /// Imports a Shrutivi `.json` backup, merging liked tracks, playlists, and
  /// history cleanly without crashing on malformed entries.
  Future<int> importBackupJson(String jsonContent) async {
    final decoded = jsonDecode(jsonContent);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Invalid Shrutivi backup JSON structure');
    }

    var restoredCount = 0;

    if (decoded['liked_tracks'] is List) {
      for (final raw in decoded['liked_tracks'] as List) {
        if (raw is Map) {
          final track = ShrutiviTrack.fromJson(Map<String, dynamic>.from(raw));
          if (track.id.isNotEmpty) {
            await _likedBox.put(track.id, track.toJson());
            restoredCount++;
          }
        }
      }
    }

    if (decoded['playlists'] is List) {
      for (final raw in decoded['playlists'] as List) {
        if (raw is Map) {
          final playlist = UserPlaylist.fromJson(Map<String, dynamic>.from(raw));
          if (playlist.id.isNotEmpty) {
            await _playlistsBox.put(playlist.id, playlist.toJson());
            restoredCount++;
          }
        }
      }
    }

    if (decoded['history'] is List) {
      for (final raw in decoded['history'] as List) {
        if (raw is Map) {
          final track = ShrutiviTrack.fromJson(Map<String, dynamic>.from(raw));
          if (track.id.isNotEmpty) {
            await _historyBox.put(track.id, track.toJson());
          }
        }
      }
    }

    if (decoded['settings'] is Map) {
      final settings = Map<String, dynamic>.from(decoded['settings'] as Map);
      for (final entry in settings.entries) {
        await _settingsBox.put(entry.key, entry.value);
      }
    }

    return restoredCount;
  }
}
