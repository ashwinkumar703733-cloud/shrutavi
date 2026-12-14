import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/providers/catalog_provider.dart';
import '../core/providers/config_provider.dart';
import '../core/providers/library_provider.dart';
import '../core/providers/player_provider.dart';
import '../core/theme/app_colors.dart';
import '../models/podcast_show_model.dart';
import '../services/whatsapp_share_service.dart';
import '../widgets/glass_container.dart';
import '../widgets/shrutivi_logo.dart';
import '../widgets/track_artwork.dart';
import '../widgets/track_card.dart';
import 'category_detail_screen.dart';
import 'podcast_detail_screen.dart';

/// Screen 1 (Home): Adapts cleanly between Dual-Engine mode (`enable_music_engine: true`)
/// and Safe Core mode (`enable_music_engine: false`) without errors or dead UI.
class HomeScreen extends StatefulWidget {
  final VoidCallback onOpenSearch;
  final VoidCallback onOpenRadioTab;
  final VoidCallback onOpenLibraryTab;

  const HomeScreen({
    super.key,
    required this.onOpenSearch,
    required this.onOpenRadioTab,
    required this.onOpenLibraryTab,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _selectedFilter = 'All';

  @override
  Widget build(BuildContext context) {
    final config = context.watch<ConfigProvider>();
    final catalog = context.watch<CatalogProvider>();
    final library = context.watch<LibraryProvider>();
    final player = context.watch<PlayerProvider>();

    final musicEnabled = config.enableMusicEngine;
    final filterOptions = <String>[
      'All',
      if (musicEnabled) 'Music',
      'Podcasts',
      'Live Radio',
    ];

    if (!filterOptions.contains(_selectedFilter)) {
      _selectedFilter = 'All';
    }

    final heroTrack = catalog.heroTrack;

    return RefreshIndicator(
      color: AppColors.electricViolet,
      backgroundColor: AppColors.slateGlass,
      onRefresh: catalog.loadInitialCatalog,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 160),
        children: [
          // Top Bar
          Row(
            children: [
              const ShrutiviLogo(showTagline: true),
              const Spacer(),
              GlassContainer(
                borderRadius: 14,
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                onTap: () => WhatsAppShareService.shareAppInviteOnWhatsApp(
                  appDownloadUrl: config.apkDownloadUrl,
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.share_rounded,
                      color: AppColors.liveGreen,
                      size: 15,
                    ),
                    SizedBox(width: 5),
                    Text(
                      'Invite',
                      style: TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              GlassContainer(
                borderRadius: 14,
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 7,
                      height: 7,
                      decoration: const BoxDecoration(
                        color: AppColors.liveGreen,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 6),
                    const Text(
                      '100% Free',
                      style: TextStyle(
                        color: AppColors.softLavender,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          // Remote Announcement Banner (if provided in config.json)
          if (config.announcementText.trim().isNotEmpty) ...[
            const SizedBox(height: 12),
            GlassContainer(
              borderRadius: 14,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              borderColor: AppColors.softLavender.withValues(alpha: 0.45),
              child: Row(
                children: [
                  const Icon(
                    Icons.campaign_rounded,
                    color: AppColors.softLavender,
                    size: 18,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      config.announcementText,
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 12.5,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],

          const SizedBox(height: 16),

          // Quick Search Bar
          GlassContainer(
            borderRadius: 18,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
            onTap: widget.onOpenSearch,
            child: Row(
              children: [
                const Icon(
                  Icons.search_rounded,
                  color: AppColors.softLavender,
                  size: 21,
                ),
                const SizedBox(width: 10),
                Text(
                  musicEnabled
                      ? 'Search music, podcasts, live FM...'
                      : 'Search podcasts, Lo-Fi, live FM...',
                  style: const TextStyle(
                    color: AppColors.textMuted,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 14),

          // Dynamic Filter Pills
          SizedBox(
            height: 38,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: filterOptions.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final pill = filterOptions[index];
                final active = pill == _selectedFilter;
                return GestureDetector(
                  onTap: () => setState(() => _selectedFilter = pill),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      gradient:
                          active ? AppColors.violetButtonGradient : null,
                      color: active ? null : AppColors.glassSurface,
                      border: Border.all(
                        color: active
                            ? AppColors.softLavender
                            : AppColors.glassBorder,
                      ),
                      boxShadow: active
                          ? [
                              BoxShadow(
                                color: AppColors.electricViolet
                                    .withValues(alpha: 0.35),
                                blurRadius: 12,
                              ),
                            ]
                          : null,
                    ),
                    child: Text(
                      pill,
                      style: TextStyle(
                        color: active ? Colors.white : AppColors.textSecondary,
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),

          const SizedBox(height: 18),

          // Featured Glowing Purple Hero Banner ("Midnight Horizons")
          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(26),
              gradient: AppColors.heroBannerGradient,
              border: Border.all(
                color: AppColors.softLavender.withValues(alpha: 0.4),
              ),
              boxShadow: [
                BoxShadow(
                  color: AppColors.electricViolet.withValues(alpha: 0.28),
                  blurRadius: 28,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.28),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Text(
                          'FEATURED FREQUENCY',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1.2,
                            color: AppColors.softLavender,
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      const Text(
                        'Midnight\nHorizons',
                        style: TextStyle(
                          fontSize: 25,
                          height: 1.12,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'Cinematic Lo-Fi & deep ambient focus.',
                        style: TextStyle(
                          fontSize: 12.5,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 14),
                      ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.electricViolet,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 10,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(22),
                          ),
                          elevation: 6,
                        ),
                        onPressed: () => player.playTrack(
                          heroTrack,
                          queue: catalog.lofiTracks,
                        ),
                        icon: const Icon(Icons.play_arrow_rounded, size: 20),
                        label: const Text(
                          'Listen Now',
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(
                      color: AppColors.softLavender.withValues(alpha: 0.45),
                      width: 1.5,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.4),
                        blurRadius: 16,
                      ),
                    ],
                  ),
                  child: TrackArtwork(
                    imageUrl: heroTrack.artworkUrl,
                    size: 112,
                    borderRadius: 20,
                    sourceType: heroTrack.sourceType,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 18),

          // 4 Quick-Action Glass Tiles
          Row(
            children: [
              _QuickActionTile(
                icon: Icons.favorite_rounded,
                label: 'Favorites',
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute<void>(
                      builder: (_) => CategoryDetailScreen(
                        title: 'Liked Tracks',
                        subtitle: '${library.likedTracks.length} saved items',
                        preloadedTracks: library.likedTracks,
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(width: 10),
              _QuickActionTile(
                icon: Icons.headphones_rounded,
                label: 'Offline Cache',
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute<void>(
                      builder: (_) => CategoryDetailScreen(
                        title: 'Instant Lo-Fi & Cache',
                        subtitle: 'Zero-latency built-in ambient streams',
                        preloadedTracks: catalog.lofiTracks,
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(width: 10),
              _QuickActionTile(
                icon: Icons.queue_music_rounded,
                label: 'Playlists',
                onTap: widget.onOpenLibraryTab,
              ),
              const SizedBox(width: 10),
              _QuickActionTile(
                icon: musicEnabled
                    ? Icons.local_fire_department_rounded
                    : Icons.radio_rounded,
                label: musicEnabled ? 'Trending' : 'Live FM',
                onTap: () {
                  if (musicEnabled) {
                    Navigator.push(
                      context,
                      MaterialPageRoute<void>(
                        builder: (_) => CategoryDetailScreen(
                          title: 'Trending Now',
                          subtitle: 'Bollywood, Punjabi & Global hits',
                          preloadedTracks: catalog.trendingMusic.isNotEmpty
                              ? catalog.trendingMusic
                              : catalog.lofiTracks,
                        ),
                      ),
                    );
                  } else {
                    widget.onOpenRadioTab();
                  }
                },
              ),
            ],
          ),

          const SizedBox(height: 24),

          // Section 1: Listening Picks / Music
          if (_selectedFilter == 'All' || _selectedFilter == 'Music') ...[
            _SectionHeader(
              title: musicEnabled ? 'Listening Picks' : 'Lo-Fi & Chill Picks',
              actionLabel: 'Play All',
              onAction: () {
                final picks = _selectedFilter == 'Music'
                    ? catalog.trendingMusic
                    : catalog.listeningPicks;
                if (picks.isNotEmpty) {
                  player.playTrack(picks.first, queue: picks);
                }
              },
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 204,
              child: (catalog.isLoadingHome && catalog.listeningPicks.isEmpty)
                  ? const Center(
                      child: CircularProgressIndicator(
                        color: AppColors.electricViolet,
                      ),
                    )
                  : ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: (_selectedFilter == 'Music'
                              ? catalog.trendingMusic
                              : catalog.listeningPicks)
                          .length,
                      separatorBuilder: (_, __) => const SizedBox(width: 12),
                      itemBuilder: (context, index) {
                        final list = _selectedFilter == 'Music'
                            ? catalog.trendingMusic
                            : catalog.listeningPicks;
                        return TrackCarouselCard(
                          track: list[index],
                          queue: list,
                        );
                      },
                    ),
            ),
            const SizedBox(height: 22),
          ],

          // Section 2: Trending Hindi Podcasts
          if (_selectedFilter == 'All' || _selectedFilter == 'Podcasts') ...[
            _SectionHeader(
              title: 'Trending Podcasts',
              actionLabel: 'Refresh',
              onAction: () => catalog.loadPodcasts(),
            ),
            const SizedBox(height: 12),
            if (catalog.podcastShows.isEmpty)
              GlassContainer(
                padding: const EdgeInsets.all(16),
                child: const Text(
                  'Loading Hindi & global podcasts from iTunes RSS...',
                  style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
                ),
              )
            else
              SizedBox(
                height: 202,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: catalog.podcastShows.take(12).length,
                  separatorBuilder: (_, __) => const SizedBox(width: 12),
                  itemBuilder: (context, index) {
                    return _PodcastShowCard(show: catalog.podcastShows[index]);
                  },
                ),
              ),
            if (catalog.podcastEpisodes.isNotEmpty) ...[
              const SizedBox(height: 16),
              ...catalog.podcastEpisodes.take(4).map(
                    (ep) => TrackListTile(
                      track: ep,
                      queue: catalog.podcastEpisodes,
                    ),
                  ),
            ],
            const SizedBox(height: 22),
          ],

          // Section 3: Live Indian FM Radio
          if (_selectedFilter == 'All' || _selectedFilter == 'Live Radio') ...[
            _SectionHeader(
              title: 'Live Indian FM Radio',
              actionLabel: 'See All',
              onAction: widget.onOpenRadioTab,
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 204,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: catalog.radioStations.take(10).length,
                separatorBuilder: (_, __) => const SizedBox(width: 12),
                itemBuilder: (context, index) {
                  final station = catalog.radioStations[index];
                  return TrackCarouselCard(
                    track: station,
                    queue: catalog.radioStations,
                  );
                },
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _QuickActionTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _QuickActionTile({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GlassContainer(
        borderRadius: 18,
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 4),
        onTap: onTap,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: AppColors.softLavender, size: 22),
            const SizedBox(height: 6),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final String actionLabel;
  final VoidCallback onAction;

  const _SectionHeader({
    required this.title,
    required this.actionLabel,
    required this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
            ),
          ),
        ),
        TextButton(
          onPressed: onAction,
          child: Text(
            actionLabel,
            style: const TextStyle(
              color: AppColors.softLavender,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}

class _PodcastShowCard extends StatelessWidget {
  final PodcastShow show;

  const _PodcastShowCard({required this.show});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 148,
      child: GestureDetector(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute<void>(
              builder: (_) => PodcastDetailScreen(show: show),
            ),
          );
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: AppColors.glassBorder),
              ),
              child: TrackArtwork(
                imageUrl: show.artworkUrl,
                size: 148,
                borderRadius: 17,
                sourceType: 'podcast',
              ),
            ),
            const SizedBox(height: 8),
            Text(
              show.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w600,
                fontSize: 13.5,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              show.author,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: AppColors.textMuted,
                fontSize: 11.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
