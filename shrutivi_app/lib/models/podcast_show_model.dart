/// Represents a podcast show discovered via the iTunes Search API.
class PodcastShow {
  final String collectionId;
  final String title;
  final String author;
  final String artworkUrl;
  final String feedUrl;
  final String genre;
  final int trackCount;

  const PodcastShow({
    required this.collectionId,
    required this.title,
    required this.author,
    required this.artworkUrl,
    required this.feedUrl,
    this.genre = 'Podcast',
    this.trackCount = 0,
  });

  factory PodcastShow.fromItunesJson(Map<String, dynamic> json) {
    final artwork = (json['artworkUrl600'] ??
            json['artworkUrl100'] ??
            json['artworkUrl60'] ??
            '')
        .toString();
    return PodcastShow(
      collectionId: (json['collectionId'] ?? json['trackId'] ?? '').toString(),
      title: (json['collectionName'] ?? json['trackName'] ?? 'Podcast').toString(),
      author: (json['artistName'] ?? 'Creator').toString(),
      artworkUrl: artwork,
      feedUrl: (json['feedUrl'] ?? '').toString(),
      genre: (json['primaryGenreName'] ?? 'Podcast').toString(),
      trackCount: (json['trackCount'] is num) ? (json['trackCount'] as num).toInt() : 0,
    );
  }
}
