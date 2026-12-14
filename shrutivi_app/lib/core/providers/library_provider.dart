import 'package:flutter/foundation.dart';
import '../../models/media_item_model.dart';
import '../../models/playlist_model.dart';
import '../../services/local_storage_service.dart';

/// Reactive controller for Liked tracks, custom playlists, history, and
/// JSON backup/restore. Automatically enforces the Data Protection Rule
/// whenever `enableMusicEngine` changes.
class LibraryProvider extends ChangeNotifier {
  final LocalStorageService _storage;
  bool _enableMusicEngine = true;

  LibraryProvider({required LocalStorageService storage}) : _storage = storage;

  bool get enableMusicEngine => _enableMusicEngine;

  void updateMusicEngineFlag(bool enabled) {
    if (_enableMusicEngine == enabled) return;
    _enableMusicEngine = enabled;
    notifyListeners();
  }

  List<ShrutiviTrack> get likedTracks =>
      _storage.getLikedTracks(enableMusicEngine: _enableMusicEngine);

  List<ShrutiviTrack> get historyTracks =>
      _storage.getHistory(enableMusicEngine: _enableMusicEngine);

  List<UserPlaylist> get playlists => _storage.getPlaylists();

  String get eqPreset => _storage.getEqualizerPreset();

  bool isLiked(String trackId) => _storage.isLiked(trackId);

  Future<bool> toggleLike(ShrutiviTrack track) async {
    final liked = await _storage.toggleLike(track);
    notifyListeners();
    return liked;
  }

  Future<UserPlaylist> createPlaylist(String name, {String description = ''}) async {
    final playlist = await _storage.createPlaylist(name, description: description);
    notifyListeners();
    return playlist;
  }

  Future<void> deletePlaylist(String playlistId) async {
    await _storage.deletePlaylist(playlistId);
    notifyListeners();
  }

  Future<void> addTrackToPlaylist(String playlistId, ShrutiviTrack track) async {
    await _storage.addTrackToPlaylist(playlistId, track);
    notifyListeners();
  }

  Future<void> removeTrackFromPlaylist(String playlistId, String trackId) async {
    await _storage.removeTrackFromPlaylist(playlistId, trackId);
    notifyListeners();
  }

  Future<void> recordHistory(ShrutiviTrack track) async {
    await _storage.recordHistory(track);
    notifyListeners();
  }

  Future<void> setEqPreset(String preset) async {
    await _storage.setEqualizerPreset(preset);
    notifyListeners();
  }

  String exportBackupJson() => _storage.exportBackupJson();

  Future<int> importBackupJson(String content) async {
    final count = await _storage.importBackupJson(content);
    notifyListeners();
    return count;
  }
}
