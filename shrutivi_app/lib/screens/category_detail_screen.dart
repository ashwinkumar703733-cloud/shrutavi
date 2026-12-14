import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/providers/catalog_provider.dart';
import '../core/providers/player_provider.dart';
import '../core/theme/app_colors.dart';
import '../models/media_item_model.dart';
import '../widgets/glass_container.dart';
import '../widgets/track_card.dart';

/// Generic detail page for Explore category cards or Home quick-action tiles.
class CategoryDetailScreen extends StatefulWidget {
  final String title;
  final String subtitle;
  final String? query;
  final String? sourceFilter;
  final List<ShrutiviTrack>? preloadedTracks;

  const CategoryDetailScreen({
    super.key,
    required this.title,
    required this.subtitle,
    this.query,
    this.sourceFilter,
    this.preloadedTracks,
  });

  @override
  State<CategoryDetailScreen> createState() => _CategoryDetailScreenState();
}

class _CategoryDetailScreenState extends State<CategoryDetailScreen> {
  Future<List<ShrutiviTrack>>? _future;

  @override
  void initState() {
    super.initState();
    if (widget.preloadedTracks == null) {
      _future = context.read<CatalogProvider>().fetchCategoryTracks(
            query: widget.query ?? widget.title,
            sourceFilter: widget.sourceFilter ?? 'all',
          );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.obsidianBlack,
      appBar: AppBar(title: Text(widget.title)),
      body: widget.preloadedTracks != null
          ? _buildList(context, widget.preloadedTracks!)
          : FutureBuilder<List<ShrutiviTrack>>(
              future: _future,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                    child: CircularProgressIndicator(
                      color: AppColors.electricViolet,
                    ),
                  );
                }
                return _buildList(context, snapshot.data ?? const []);
              },
            ),
    );
  }

  Widget _buildList(BuildContext context, List<ShrutiviTrack> tracks) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
      children: [
        GlassContainer(
          borderRadius: 22,
          padding: const EdgeInsets.all(18),
          gradient: AppColors.heroBannerGradient,
          borderColor: AppColors.glassBorderStrong,
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.title,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      widget.subtitle,
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
              if (tracks.isNotEmpty)
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.electricViolet,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  onPressed: () => context
                      .read<PlayerProvider>()
                      .playTrack(tracks.first, queue: tracks),
                  icon: const Icon(Icons.play_arrow_rounded),
                  label: const Text('Play All'),
                ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        if (tracks.isEmpty)
          GlassContainer(
            padding: const EdgeInsets.all(20),
            child: const Text(
              'No streams found for this section yet. Check your connection or try another category.',
              style: TextStyle(color: AppColors.textSecondary),
            ),
          )
        else
          ...tracks.map((track) => TrackListTile(track: track, queue: tracks)),
      ],
    );
  }
}
