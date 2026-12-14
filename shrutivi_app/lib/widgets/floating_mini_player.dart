import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/providers/player_provider.dart';
import '../core/theme/app_colors.dart';
import '../screens/now_playing_screen.dart';
import 'glass_container.dart';
import 'track_artwork.dart';

/// Persistent Floating Glass Mini-Player pinned right above the bottom nav bar.
class FloatingMiniPlayer extends StatelessWidget {
  const FloatingMiniPlayer({super.key});

  @override
  Widget build(BuildContext context) {
    final player = context.watch<PlayerProvider>();
    final track = player.currentTrack;
    if (track == null) return const SizedBox.shrink();

    final durationMs = player.duration.inMilliseconds;
    final positionMs = player.position.inMilliseconds;
    final progress = (!track.isLive && durationMs > 0)
        ? (positionMs / durationMs).clamp(0.0, 1.0)
        : (player.isPlaying ? 1.0 : 0.0);

    return GlassContainer(
      margin: const EdgeInsets.fromLTRB(14, 4, 14, 8),
      borderRadius: 20,
      borderColor: AppColors.glassBorderStrong,
      enableGlow: true,
      onTap: () {
        Navigator.of(context).push(
          PageRouteBuilder(
            transitionDuration: const Duration(milliseconds: 320),
            pageBuilder: (_, __, ___) => const NowPlayingScreen(),
            transitionsBuilder: (_, anim, __, child) {
              return SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(0, 1),
                  end: Offset.zero,
                ).animate(
                  CurvedAnimation(parent: anim, curve: Curves.easeOutCubic),
                ),
                child: child,
              );
            },
          ),
        );
      },
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(10, 8, 8, 8),
            child: Row(
              children: [
                TrackArtwork(
                  imageUrl: track.artworkUrl,
                  size: 46,
                  borderRadius: 12,
                  sourceType: track.sourceType,
                ),
                const SizedBox(width: 11),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        track.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontWeight: FontWeight.w700,
                          fontSize: 13.5,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          if (track.isLive)
                            Container(
                              width: 7,
                              height: 7,
                              margin: const EdgeInsets.only(right: 5),
                              decoration: const BoxDecoration(
                                color: AppColors.liveGreen,
                                shape: BoxShape.circle,
                              ),
                            ),
                          Expanded(
                            child: Text(
                              '${track.artist} • ${track.sourceLabel}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: AppColors.softLavender,
                                fontSize: 11.5,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                if (player.isBuffering)
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 10),
                    child: SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.2,
                        color: AppColors.softLavender,
                      ),
                    ),
                  )
                else
                  IconButton(
                    icon: Icon(
                      player.isPlaying
                          ? Icons.pause_circle_filled_rounded
                          : Icons.play_circle_filled_rounded,
                      color: AppColors.electricViolet,
                      size: 36,
                    ),
                    onPressed: player.togglePlayPause,
                  ),
                IconButton(
                  icon: const Icon(
                    Icons.skip_next_rounded,
                    color: AppColors.textPrimary,
                    size: 26,
                  ),
                  onPressed: player.skipNext,
                ),
              ],
            ),
          ),
          ClipRRect(
            borderRadius:
                const BorderRadius.vertical(bottom: Radius.circular(20)),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 2.5,
              backgroundColor: AppColors.textMuted.withValues(alpha: 0.18),
              valueColor: const AlwaysStoppedAnimation<Color>(
                AppColors.electricViolet,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
