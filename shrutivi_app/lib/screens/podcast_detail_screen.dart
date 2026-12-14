import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/providers/catalog_provider.dart';
import '../core/providers/player_provider.dart';
import '../core/theme/app_colors.dart';
import '../models/media_item_model.dart';
import '../models/podcast_show_model.dart';
import '../widgets/glass_container.dart';
import '../widgets/track_artwork.dart';
import '../widgets/track_card.dart';

/// Displays all parsed RSS XML episodes for a selected [PodcastShow].
class PodcastDetailScreen extends StatefulWidget {
  final PodcastShow show;

  const PodcastDetailScreen({super.key, required this.show});

  @override
  State<PodcastDetailScreen> createState() => _PodcastDetailScreenState();
}

class _PodcastDetailScreenState extends State<PodcastDetailScreen> {
  late Future<List<ShrutiviTrack>> _episodesFuture;

  @override
  void initState() {
    super.initState();
    _episodesFuture = context
        .read<CatalogProvider>()
        .fetchPodcastShowEpisodes(widget.show);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.obsidianBlack,
      appBar: AppBar(
        title: Text(
          widget.show.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
      body: FutureBuilder<List<ShrutiviTrack>>(
        future: _episodesFuture,
        builder: (context, snapshot) {
          final episodes = snapshot.data ?? const [];

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
            children: [
              GlassContainer(
                borderRadius: 24,
                padding: const EdgeInsets.all(16),
                gradient: AppColors.heroBannerGradient,
                borderColor: AppColors.glassBorderStrong,
                enableGlow: true,
                child: Row(
                  children: [
                    TrackArtwork(
                      imageUrl: widget.show.artworkUrl,
                      size: 86,
                      borderRadius: 18,
                      sourceType: 'podcast',
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.show.genre.toUpperCase(),
                            style: const TextStyle(
                              color: AppColors.softLavender,
                              fontSize: 10.5,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 1.2,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            widget.show.title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            widget.show.author,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 13,
                            ),
                          ),
                          if (episodes.isNotEmpty) ...[
                            const SizedBox(height: 10),
                            ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.electricViolet,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 8,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                              ),
                              onPressed: () => context
                                  .read<PlayerProvider>()
                                  .playTrack(episodes.first, queue: episodes),
                              icon: const Icon(Icons.play_arrow_rounded, size: 18),
                              label: const Text('Play Latest'),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'Episodes',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 12),
              if (snapshot.connectionState == ConnectionState.waiting)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 40),
                  child: Center(
                    child: CircularProgressIndicator(
                      color: AppColors.electricViolet,
                    ),
                  ),
                )
              else if (episodes.isEmpty)
                GlassContainer(
                  padding: const EdgeInsets.all(20),
                  child: const Text(
                    'No playable audio episodes found in this RSS feed right now.',
                    style: TextStyle(color: AppColors.textSecondary),
                  ),
                )
              else
                ...episodes.map(
                  (ep) => TrackListTile(track: ep, queue: episodes),
                ),
            ],
          );
        },
      ),
    );
  }
}
