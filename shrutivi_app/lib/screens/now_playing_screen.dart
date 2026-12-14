import 'dart:ui';
import 'package:audio_service/audio_service.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/providers/config_provider.dart';
import '../core/providers/library_provider.dart';
import '../core/providers/player_provider.dart';
import '../core/theme/app_colors.dart';
import '../core/utils/version_utils.dart';
import '../services/whatsapp_share_service.dart';
import '../widgets/add_to_playlist_sheet.dart';
import '../widgets/equalizer_sheet.dart';
import '../widgets/glass_container.dart';
import '../widgets/lyrics_info_sheet.dart';
import '../widgets/sleep_timer_sheet.dart';
import '../widgets/track_artwork.dart';

/// Full-Screen Spotify-Style Now Playing view with dynamic blurred artwork
/// backdrop, seek slider, speed control, sleep timer, EQ, and lyrics sheet.
class NowPlayingScreen extends StatefulWidget {
  const NowPlayingScreen({super.key});

  @override
  State<NowPlayingScreen> createState() => _NowPlayingScreenState();
}

class _NowPlayingScreenState extends State<NowPlayingScreen> {
  double? _dragValue;

  static const List<double> _speedOptions = [0.8, 1.0, 1.25, 1.5];

  @override
  Widget build(BuildContext context) {
    final player = context.watch<PlayerProvider>();
    final library = context.watch<LibraryProvider>();
    final track = player.currentTrack;

    if (track == null) {
      return Scaffold(
        backgroundColor: AppColors.obsidianBlack,
        appBar: AppBar(),
        body: const Center(
          child: Text(
            'Nothing playing right now',
            style: TextStyle(color: AppColors.textSecondary),
          ),
        ),
      );
    }

    final isLiked = library.isLiked(track.id);
    final totalMs = player.duration.inMilliseconds.toDouble();
    final currentMs = (_dragValue ?? player.position.inMilliseconds.toDouble())
        .clamp(0.0, totalMs > 0 ? totalMs : 1.0);

    return Scaffold(
      backgroundColor: AppColors.obsidianBlack,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Dynamic blurred artwork background
          if (track.artworkUrl.startsWith('http'))
            CachedNetworkImage(
              imageUrl: track.artworkUrl,
              fit: BoxFit.cover,
              errorWidget: (_, __, ___) => const SizedBox.shrink(),
            ),
          BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 48, sigmaY: 48),
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    AppColors.deepViolet.withValues(alpha: 0.42),
                    AppColors.obsidianBlack.withValues(alpha: 0.88),
                    AppColors.obsidianBlack,
                  ],
                  stops: const [0.0, 0.55, 1.0],
                ),
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 10),
              child: Column(
                children: [
                  // Top Bar
                  Row(
                    children: [
                      IconButton(
                        icon: const Icon(
                          Icons.keyboard_arrow_down_rounded,
                          size: 32,
                          color: AppColors.textPrimary,
                        ),
                        onPressed: () => Navigator.pop(context),
                      ),
                      Expanded(
                        child: Column(
                          children: [
                            Text(
                              'NOW PLAYING',
                              style: TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 1.5,
                                color: AppColors.softLavender
                                    .withValues(alpha: 0.9),
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Shrutivi • ${track.sourceLabel}',
                              style: const TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: const Icon(
                          Icons.playlist_add_rounded,
                          color: AppColors.textPrimary,
                        ),
                        onPressed: () => showAddToPlaylistSheet(context, track),
                      ),
                    ],
                  ),
                  const Spacer(),
                  // Large Rounded-Square Artwork
                  Hero(
                    tag: 'now_playing_art',
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(28),
                        border: Border.all(
                          color: AppColors.softLavender.withValues(alpha: 0.35),
                          width: 1.5,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.electricViolet
                                .withValues(alpha: 0.36),
                            blurRadius: 40,
                            spreadRadius: -4,
                            offset: const Offset(0, 14),
                          ),
                        ],
                      ),
                      child: TrackArtwork(
                        imageUrl: track.artworkUrl,
                        size: MediaQuery.of(context).size.width * 0.72,
                        borderRadius: 26,
                        sourceType: track.sourceType,
                      ),
                    ),
                  ),
                  const Spacer(),
                  // Error banner if stream failed
                  if (player.errorMessage != null)
                    Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.liveRose.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: AppColors.liveRose.withValues(alpha: 0.45),
                        ),
                      ),
                      child: Text(
                        player.errorMessage!,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  // Title, Artist & Like Button
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              track.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w800,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              track.artist,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 14.5,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      IconButton(
                        icon: Icon(
                          isLiked
                              ? Icons.favorite_rounded
                              : Icons.favorite_border_rounded,
                          color: isLiked
                              ? AppColors.electricViolet
                              : AppColors.textSecondary,
                          size: 30,
                        ),
                        onPressed: () => library.toggleLike(track),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  // Seek Slider or Live Badge
                  if (track.isLive)
                    GlassContainer(
                      borderRadius: 14,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            width: 8,
                            height: 8,
                            decoration: const BoxDecoration(
                              color: AppColors.liveGreen,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 8),
                          const Text(
                            'LIVE STREAMING • REAL-TIME BROADCAST',
                            style: TextStyle(
                              color: AppColors.softLavender,
                              fontWeight: FontWeight.w700,
                              fontSize: 11.5,
                              letterSpacing: 1.0,
                            ),
                          ),
                        ],
                      ),
                    )
                  else ...[
                    Slider(
                      value: currentMs,
                      min: 0.0,
                      max: totalMs > 0 ? totalMs : 1.0,
                      onChanged: (value) {
                        setState(() => _dragValue = value);
                      },
                      onChangeEnd: (value) {
                        player.seekTo(Duration(milliseconds: value.toInt()));
                        setState(() => _dragValue = null);
                      },
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            VersionUtils.formatDuration(
                              Duration(milliseconds: currentMs.toInt()),
                            ),
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.textMuted,
                            ),
                          ),
                          Text(
                            VersionUtils.formatDuration(player.duration),
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.textMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 14),
                  // Transport Controls
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      IconButton(
                        icon: Icon(
                          Icons.shuffle_rounded,
                          color: player.shuffleEnabled
                              ? AppColors.electricViolet
                              : AppColors.textMuted,
                        ),
                        onPressed: player.toggleShuffle,
                      ),
                      IconButton(
                        icon: const Icon(
                          Icons.skip_previous_rounded,
                          size: 36,
                          color: AppColors.textPrimary,
                        ),
                        onPressed: player.skipPrevious,
                      ),
                      GestureDetector(
                        onTap: player.togglePlayPause,
                        child: Container(
                          width: 72,
                          height: 72,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: AppColors.violetButtonGradient,
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.electricViolet
                                    .withValues(alpha: 0.55),
                                blurRadius: 24,
                                spreadRadius: 1,
                              ),
                            ],
                          ),
                          child: player.isBuffering
                              ? const Padding(
                                  padding: EdgeInsets.all(20),
                                  child: CircularProgressIndicator(
                                    color: Colors.white,
                                    strokeWidth: 3,
                                  ),
                                )
                              : Icon(
                                  player.isPlaying
                                      ? Icons.pause_rounded
                                      : Icons.play_arrow_rounded,
                                  color: Colors.white,
                                  size: 38,
                                ),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(
                          Icons.skip_next_rounded,
                          size: 36,
                          color: AppColors.textPrimary,
                        ),
                        onPressed: player.skipNext,
                      ),
                      IconButton(
                        icon: Icon(
                          player.repeatMode == AudioServiceRepeatMode.one
                              ? Icons.repeat_one_rounded
                              : Icons.repeat_rounded,
                          color: player.repeatMode != AudioServiceRepeatMode.none
                              ? AppColors.electricViolet
                              : AppColors.textMuted,
                        ),
                        onPressed: player.cycleRepeatMode,
                      ),
                    ],
                  ),
                  const SizedBox(height: 22),
                  // Utility Row: Sleep Timer, Speed, Equalizer, Lyrics/Info
                  GlassContainer(
                    borderRadius: 20,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 8,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _UtilityButton(
                          icon: Icons.bedtime_rounded,
                          label: player.hasSleepTimer
                              ? VersionUtils.formatDuration(
                                  player.sleepTimerRemaining!,
                                )
                              : 'Sleep',
                          active: player.hasSleepTimer,
                          onTap: () => showSleepTimerSheet(context),
                        ),
                        _UtilityButton(
                          icon: Icons.speed_rounded,
                          label: '${player.playbackSpeed}x',
                          active: player.playbackSpeed != 1.0,
                          onTap: track.isLive
                              ? null
                              : () => _showSpeedMenu(context, player),
                        ),
                        _UtilityButton(
                          icon: Icons.equalizer_rounded,
                          label: 'EQ',
                          active: player.eqPreset != 'Flat Studio',
                          onTap: () => showEqualizerSheet(context),
                        ),
                        _UtilityButton(
                          icon: Icons.lyrics_rounded,
                          label: track.sourceType == 'podcast'
                              ? 'Notes'
                              : 'Lyrics',
                          active: false,
                          onTap: () => showLyricsInfoSheet(context, track),
                        ),
                        _UtilityButton(
                          icon: Icons.share_rounded,
                          label: 'WhatsApp',
                          active: false,
                          onTap: () {
                            final apkUrl = context
                                .read<ConfigProvider>()
                                .apkDownloadUrl;
                            WhatsAppShareService.shareTrackOnWhatsApp(
                              track,
                              appDownloadUrl: apkUrl,
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showSpeedMenu(BuildContext context, PlayerProvider player) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (sheetCtx) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(14, 0, 14, 18),
          child: GlassContainer(
            borderRadius: 26,
            padding: const EdgeInsets.all(20),
            borderColor: AppColors.glassBorderStrong,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Playback Speed',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: _speedOptions.map((speed) {
                    final selected = player.playbackSpeed == speed;
                    return ChoiceChip(
                      label: Text('${speed}x'),
                      selected: selected,
                      selectedColor: AppColors.electricViolet,
                      backgroundColor: AppColors.obsidianBlack,
                      labelStyle: TextStyle(
                        color: selected ? Colors.white : AppColors.textSecondary,
                        fontWeight: FontWeight.w700,
                      ),
                      onSelected: (_) {
                        player.setPlaybackSpeed(speed);
                        Navigator.pop(sheetCtx);
                      },
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _UtilityButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool active;
  final VoidCallback? onTap;

  const _UtilityButton({
    required this.icon,
    required this.label,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final disabled = onTap == null;
    final color = disabled
        ? AppColors.textMuted.withValues(alpha: 0.4)
        : (active ? AppColors.softLavender : AppColors.textSecondary);

    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(height: 3),
            Text(
              label,
              style: TextStyle(
                color: color,
                fontSize: 11,
                fontWeight: active ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
