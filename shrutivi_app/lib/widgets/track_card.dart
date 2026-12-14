import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/providers/config_provider.dart';
import '../core/providers/library_provider.dart';
import '../core/providers/player_provider.dart';
import '../core/theme/app_colors.dart';
import '../core/utils/version_utils.dart';
import '../models/media_item_model.dart';
import '../services/whatsapp_share_service.dart';
import 'add_to_playlist_sheet.dart';
import 'glass_container.dart';
import 'track_artwork.dart';

/// Square carousel card for horizontal discovery shelves ("Listening Picks", etc.).
class TrackCarouselCard extends StatelessWidget {
  final ShrutiviTrack track;
  final List<ShrutiviTrack>? queue;

  const TrackCarouselCard({
    super.key,
    required this.track,
    this.queue,
  });

  @override
  Widget build(BuildContext context) {
    final player = context.watch<PlayerProvider>();
    final isActive = player.currentTrack?.id == track.id;

    return SizedBox(
      width: 148,
      child: GestureDetector(
        onTap: () => player.playTrack(track, queue: queue),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: isActive
                          ? AppColors.electricViolet
                          : AppColors.glassBorder,
                      width: isActive ? 1.6 : 1,
                    ),
                    boxShadow: isActive
                        ? [
                            BoxShadow(
                              color: AppColors.electricViolet
                                  .withValues(alpha: 0.35),
                              blurRadius: 18,
                              spreadRadius: -2,
                            ),
                          ]
                        : null,
                  ),
                  child: TrackArtwork(
                    imageUrl: track.artworkUrl,
                    size: 148,
                    borderRadius: 17,
                    sourceType: track.sourceType,
                  ),
                ),
                Positioned(
                  top: 8,
                  left: 8,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.obsidianBlack.withValues(alpha: 0.78),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: AppColors.softLavender.withValues(alpha: 0.35),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (track.isLive) ...[
                          Container(
                            width: 6,
                            height: 6,
                            margin: const EdgeInsets.only(right: 4),
                            decoration: const BoxDecoration(
                              color: AppColors.liveGreen,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ],
                        Text(
                          track.sourceLabel,
                          style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            color: AppColors.softLavender,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Positioned(
                  bottom: 8,
                  right: 8,
                  child: Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: AppColors.violetButtonGradient,
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.electricViolet.withValues(alpha: 0.5),
                          blurRadius: 10,
                        ),
                      ],
                    ),
                    child: Icon(
                      isActive && player.isPlaying
                          ? Icons.pause_rounded
                          : Icons.play_arrow_rounded,
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              track.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: isActive
                        ? AppColors.softLavender
                        : AppColors.textPrimary,
                    fontWeight: FontWeight.w600,
                    fontSize: 13.5,
                  ),
            ),
            const SizedBox(height: 2),
            Text(
              track.artist,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    fontSize: 11.5,
                    color: AppColors.textMuted,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Glassmorphic list tile for search results, radio stations, and library tracks.
class TrackListTile extends StatelessWidget {
  final ShrutiviTrack track;
  final List<ShrutiviTrack>? queue;
  final Widget? trailingExtra;

  const TrackListTile({
    super.key,
    required this.track,
    this.queue,
    this.trailingExtra,
  });

  @override
  Widget build(BuildContext context) {
    final player = context.watch<PlayerProvider>();
    final library = context.watch<LibraryProvider>();
    final isActive = player.currentTrack?.id == track.id;
    final isLiked = library.isLiked(track.id);

    return GlassContainer(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      borderRadius: 18,
      borderColor:
          isActive ? AppColors.electricViolet : AppColors.glassBorder,
      enableGlow: isActive,
      onTap: () => player.playTrack(track, queue: queue),
      child: Row(
        children: [
          Stack(
            alignment: Alignment.center,
            children: [
              TrackArtwork(
                imageUrl: track.artworkUrl,
                size: 52,
                borderRadius: 13,
                sourceType: track.sourceType,
              ),
              if (isActive)
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(13),
                    color: AppColors.obsidianBlack.withValues(alpha: 0.52),
                  ),
                  child: Icon(
                    player.isPlaying
                        ? Icons.graphic_eq_rounded
                        : Icons.play_arrow_rounded,
                    color: AppColors.softLavender,
                    size: 24,
                  ),
                ),
            ],
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  track.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: isActive
                        ? AppColors.softLavender
                        : AppColors.textPrimary,
                    fontWeight: FontWeight.w600,
                    fontSize: 14.5,
                  ),
                ),
                const SizedBox(height: 3),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      margin: const EdgeInsets.only(right: 6),
                      decoration: BoxDecoration(
                        color: AppColors.electricViolet.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        track.isLive ? 'LIVE' : track.sourceLabel,
                        style: const TextStyle(
                          fontSize: 9.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.softLavender,
                        ),
                      ),
                    ),
                    Expanded(
                      child: Text(
                        track.durationSeconds > 0 && !track.isLive
                            ? '${track.artist} • ${VersionUtils.formatDuration(Duration(seconds: track.durationSeconds))}'
                            : track.artist,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppColors.textMuted,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          IconButton(
            icon: Icon(
              isLiked ? Icons.favorite_rounded : Icons.favorite_border_rounded,
              color: isLiked ? AppColors.electricViolet : AppColors.textMuted,
              size: 20,
            ),
            onPressed: () => library.toggleLike(track),
            tooltip: 'Like',
          ),
          if (trailingExtra != null)
            trailingExtra!
          else
            PopupMenuButton<String>(
              color: AppColors.slateElevated,
              icon: const Icon(
                Icons.more_vert_rounded,
                color: AppColors.textSecondary,
                size: 20,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(color: AppColors.glassBorder),
              ),
              onSelected: (value) {
                if (value == 'whatsapp') {
                  final apkUrl = context.read<ConfigProvider>().apkDownloadUrl;
                  WhatsAppShareService.shareTrackOnWhatsApp(
                    track,
                    appDownloadUrl: apkUrl,
                  );
                } else if (value == 'playlist') {
                  showAddToPlaylistSheet(context, track);
                }
              },
              itemBuilder: (context) => const [
                PopupMenuItem<String>(
                  value: 'whatsapp',
                  child: Row(
                    children: [
                      Icon(
                        Icons.share_rounded,
                        color: AppColors.liveGreen,
                        size: 19,
                      ),
                      SizedBox(width: 10),
                      Text(
                        'Share on WhatsApp',
                        style: TextStyle(color: AppColors.textPrimary),
                      ),
                    ],
                  ),
                ),
                PopupMenuItem<String>(
                  value: 'playlist',
                  child: Row(
                    children: [
                      Icon(
                        Icons.playlist_add_rounded,
                        color: AppColors.softLavender,
                        size: 19,
                      ),
                      SizedBox(width: 10),
                      Text(
                        'Add to Playlist',
                        style: TextStyle(color: AppColors.textPrimary),
                      ),
                    ],
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}
