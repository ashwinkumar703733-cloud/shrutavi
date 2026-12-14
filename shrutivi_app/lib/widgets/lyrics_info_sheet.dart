import 'package:flutter/material.dart';
import '../core/theme/app_colors.dart';
import '../models/media_item_model.dart';
import 'glass_container.dart';

/// Bottom sheet displaying synced notes, podcast episode descriptions,
/// or live radio station metadata.
Future<void> showLyricsInfoSheet(BuildContext context, ShrutiviTrack track) {
  final bodyText = track.lyricsOrNotes.trim().isNotEmpty
      ? track.lyricsOrNotes
      : (track.description.trim().isNotEmpty
          ? track.description
          : 'Playing ${track.title} by ${track.artist} via Shrutivi ${track.sourceLabel} Engine.');

  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: Colors.transparent,
    isScrollControlled: true,
    builder: (sheetCtx) {
      return DraggableScrollableSheet(
        initialChildSize: 0.55,
        minChildSize: 0.35,
        maxChildSize: 0.85,
        expand: false,
        builder: (context, scrollController) {
          return Padding(
            padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
            child: GlassContainer(
              borderRadius: 28,
              padding: const EdgeInsets.all(22),
              borderColor: AppColors.glassBorderStrong,
              child: ListView(
                controller: scrollController,
                children: [
                  Center(
                    child: Container(
                      width: 42,
                      height: 4,
                      decoration: BoxDecoration(
                        color: AppColors.textMuted.withValues(alpha: 0.4),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      const Icon(
                        Icons.lyrics_rounded,
                        color: AppColors.softLavender,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          track.sourceType == 'podcast'
                              ? 'Episode Show Notes'
                              : track.sourceType == 'radio'
                                  ? 'Station Broadcast Details'
                                  : 'Lyrics & Audio Notes',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    track.title,
                    style: const TextStyle(
                      color: AppColors.softLavender,
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                    ),
                  ),
                  Text(
                    track.artist,
                    style: const TextStyle(
                      color: AppColors.textMuted,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    bodyText,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 14.5,
                      height: 1.65,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      );
    },
  );
}
