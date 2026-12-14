/// Unified audio track model across all Shrutivi engines.
///
/// [sourceType] MUST be one of: `"music"`, `"podcast"`, `"radio"`, `"lofi"`.
class ShrutiviTrack {
  final String id;
  final String title;
  final String artist;
  final String artworkUrl;
  final String streamUrl;
  final String sourceType;
  final int durationSeconds;
  final String description;
  final String lyricsOrNotes;
  final bool isLive;
  final String? externalVideoId;
  final String? podcastFeedUrl;
  final List<String> tags;

  const ShrutiviTrack({
    required this.id,
    required this.title,
    required this.artist,
    required this.artworkUrl,
    required this.streamUrl,
    required this.sourceType,
    this.durationSeconds = 0,
    this.description = '',
    this.lyricsOrNotes = '',
    this.isLive = false,
    this.externalVideoId,
    this.podcastFeedUrl,
    this.tags = const [],
  });

  bool get isMusicEngineItem => sourceType == 'music';

  String get sourceLabel {
    switch (sourceType) {
      case 'music':
        return 'Music';
      case 'podcast':
        return 'Podcast';
      case 'radio':
        return 'Live FM';
      case 'lofi':
        return 'Lo-Fi';
      default:
        return 'Audio';
    }
  }

  ShrutiviTrack copyWith({
    String? id,
    String? title,
    String? artist,
    String? artworkUrl,
    String? streamUrl,
    String? sourceType,
    int? durationSeconds,
    String? description,
    String? lyricsOrNotes,
    bool? isLive,
    String? externalVideoId,
    String? podcastFeedUrl,
    List<String>? tags,
  }) {
    return ShrutiviTrack(
      id: id ?? this.id,
      title: title ?? this.title,
      artist: artist ?? this.artist,
      artworkUrl: artworkUrl ?? this.artworkUrl,
      streamUrl: streamUrl ?? this.streamUrl,
      sourceType: sourceType ?? this.sourceType,
      durationSeconds: durationSeconds ?? this.durationSeconds,
      description: description ?? this.description,
      lyricsOrNotes: lyricsOrNotes ?? this.lyricsOrNotes,
      isLive: isLive ?? this.isLive,
      externalVideoId: externalVideoId ?? this.externalVideoId,
      podcastFeedUrl: podcastFeedUrl ?? this.podcastFeedUrl,
      tags: tags ?? this.tags,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'artist': artist,
      'artworkUrl': artworkUrl,
      'streamUrl': streamUrl,
      'sourceType': sourceType,
      'durationSeconds': durationSeconds,
      'description': description,
      'lyricsOrNotes': lyricsOrNotes,
      'isLive': isLive,
      'externalVideoId': externalVideoId,
      'podcastFeedUrl': podcastFeedUrl,
      'tags': tags,
    };
  }

  factory ShrutiviTrack.fromJson(Map<String, dynamic> json) {
    return ShrutiviTrack(
      id: (json['id'] ?? '').toString(),
      title: (json['title'] ?? 'Untitled').toString(),
      artist: (json['artist'] ?? 'Unknown Artist').toString(),
      artworkUrl: (json['artworkUrl'] ?? '').toString(),
      streamUrl: (json['streamUrl'] ?? '').toString(),
      sourceType: (json['sourceType'] ?? 'lofi').toString(),
      durationSeconds: (json['durationSeconds'] is num)
          ? (json['durationSeconds'] as num).toInt()
          : 0,
      description: (json['description'] ?? '').toString(),
      lyricsOrNotes: (json['lyricsOrNotes'] ?? '').toString(),
      isLive: json['isLive'] == true,
      externalVideoId: json['externalVideoId']?.toString(),
      podcastFeedUrl: json['podcastFeedUrl']?.toString(),
      tags: (json['tags'] is List)
          ? (json['tags'] as List).map((e) => e.toString()).toList()
          : const [],
    );
  }
}
