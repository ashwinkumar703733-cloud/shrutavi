import 'media_item_model.dart';

/// User-created local playlist stored in Hive and exportable via JSON backup.
class UserPlaylist {
  final String id;
  final String name;
  final String description;
  final List<ShrutiviTrack> tracks;
  final DateTime createdAt;

  const UserPlaylist({
    required this.id,
    required this.name,
    this.description = '',
    this.tracks = const [],
    required this.createdAt,
  });

  UserPlaylist copyWith({
    String? id,
    String? name,
    String? description,
    List<ShrutiviTrack>? tracks,
    DateTime? createdAt,
  }) {
    return UserPlaylist(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      tracks: tracks ?? this.tracks,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  /// Applies the Data Protection Rule: hides `music` tracks from UI
  /// when [enableMusicEngine] is false without mutating Hive storage.
  List<ShrutiviTrack> visibleTracks({required bool enableMusicEngine}) {
    if (enableMusicEngine) return tracks;
    return tracks.where((t) => t.sourceType != 'music').toList();
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'tracks': tracks.map((t) => t.toJson()).toList(),
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory UserPlaylist.fromJson(Map<String, dynamic> json) {
    final rawTracks = json['tracks'] is List ? json['tracks'] as List : const [];
    return UserPlaylist(
      id: (json['id'] ?? '').toString(),
      name: (json['name'] ?? 'Untitled Playlist').toString(),
      description: (json['description'] ?? '').toString(),
      tracks: rawTracks
          .whereType<Map>()
          .map((item) => ShrutiviTrack.fromJson(Map<String, dynamic>.from(item)))
          .toList(),
      createdAt: DateTime.tryParse((json['createdAt'] ?? '').toString()) ??
          DateTime.now(),
    );
  }
}
