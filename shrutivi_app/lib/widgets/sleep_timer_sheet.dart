import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/providers/player_provider.dart';
import '../core/theme/app_colors.dart';
import '../core/utils/version_utils.dart';
import 'glass_container.dart';

/// Modal sheet for setting a working Sleep Timer (15m, 30m, 45m, 60m, or Off).
Future<void> showSleepTimerSheet(BuildContext context) {
  const presets = [15, 30, 45, 60];

  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: Colors.transparent,
    builder: (sheetCtx) {
      return Consumer<PlayerProvider>(
        builder: (context, player, _) {
          final remaining = player.sleepTimerRemaining;
          return Padding(
            padding: const EdgeInsets.fromLTRB(14, 0, 14, 18),
            child: GlassContainer(
              borderRadius: 28,
              padding: const EdgeInsets.all(22),
              borderColor: AppColors.glassBorderStrong,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 42,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppColors.textMuted.withValues(alpha: 0.4),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      const Icon(
                        Icons.bedtime_rounded,
                        color: AppColors.softLavender,
                      ),
                      const SizedBox(width: 10),
                      const Text(
                        'Sleep Timer',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const Spacer(),
                      if (remaining != null)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.electricViolet.withValues(alpha: 0.22),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            VersionUtils.formatDuration(remaining),
                            style: const TextStyle(
                              color: AppColors.softLavender,
                              fontWeight: FontWeight.w700,
                              fontSize: 12.5,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  ...presets.map((minutes) {
                    return ListTile(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 6),
                      leading: const Icon(
                        Icons.timer_outlined,
                        color: AppColors.textSecondary,
                      ),
                      title: Text(
                        '$minutes minutes',
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      trailing: const Icon(
                        Icons.chevron_right_rounded,
                        color: AppColors.textMuted,
                      ),
                      onTap: () {
                        player.startSleepTimer(Duration(minutes: minutes));
                        Navigator.pop(sheetCtx);
                      },
                    );
                  }),
                  if (remaining != null) ...[
                    const Divider(color: Color(0xFF2D2D42)),
                    ListTile(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 6),
                      leading: const Icon(
                        Icons.cancel_outlined,
                        color: AppColors.liveRose,
                      ),
                      title: const Text(
                        'Turn off timer',
                        style: TextStyle(
                          color: AppColors.liveRose,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      onTap: () {
                        player.cancelSleepTimer();
                        Navigator.pop(sheetCtx);
                      },
                    ),
                  ],
                ],
              ),
            ),
          );
        },
      );
    },
  );
}
