import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/providers/player_provider.dart';
import '../core/theme/app_colors.dart';
import 'glass_container.dart';

/// Modal sheet displaying Shrutivi's 5-band frequency profile & EQ presets.
Future<void> showEqualizerSheet(BuildContext context) {
  const Map<String, List<double>> presetCurves = {
    'Deep Obsidian': [0.75, 0.62, 0.55, 0.68, 0.80],
    'Bass Boost': [0.95, 0.82, 0.50, 0.55, 0.60],
    'Lo-Fi Warm': [0.72, 0.78, 0.65, 0.45, 0.35],
    'Podcast Vocal': [0.35, 0.48, 0.85, 0.88, 0.60],
    'Flat Studio': [0.55, 0.55, 0.55, 0.55, 0.55],
  };
  const bands = ['60Hz', '230Hz', '910Hz', '3.6k', '14k'];

  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: Colors.transparent,
    builder: (sheetCtx) {
      return Consumer<PlayerProvider>(
        builder: (context, player, _) {
          final currentPreset = presetCurves.containsKey(player.eqPreset)
              ? player.eqPreset
              : 'Deep Obsidian';
          final levels = presetCurves[currentPreset]!;

          return Padding(
            padding: const EdgeInsets.fromLTRB(14, 0, 14, 18),
            child: GlassContainer(
              borderRadius: 28,
              padding: const EdgeInsets.all(22),
              borderColor: AppColors.glassBorderStrong,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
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
                  const Row(
                    children: [
                      Icon(Icons.equalizer_rounded, color: AppColors.softLavender),
                      SizedBox(width: 10),
                      Text(
                        'Frequency Equalizer',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  SizedBox(
                    height: 120,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: List.generate(bands.length, (i) {
                        final level = levels[i];
                        return Column(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            AnimatedContainer(
                              duration: const Duration(milliseconds: 280),
                              curve: Curves.easeOutCubic,
                              width: 22,
                              height: 82 * level,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(10),
                                gradient: const LinearGradient(
                                  colors: [
                                    AppColors.softLavender,
                                    AppColors.electricViolet,
                                  ],
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: AppColors.electricViolet
                                        .withValues(alpha: 0.35),
                                    blurRadius: 10,
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              bands[i],
                              style: const TextStyle(
                                color: AppColors.textMuted,
                                fontSize: 11,
                              ),
                            ),
                          ],
                        );
                      }),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: presetCurves.keys.map((preset) {
                      final selected = preset == currentPreset;
                      return ChoiceChip(
                        label: Text(preset),
                        selected: selected,
                        onSelected: (_) => player.setEqPreset(preset),
                        selectedColor: AppColors.electricViolet,
                        backgroundColor: AppColors.obsidianBlack.withValues(alpha: 0.6),
                        labelStyle: TextStyle(
                          color: selected ? Colors.white : AppColors.textSecondary,
                          fontWeight: FontWeight.w600,
                          fontSize: 12.5,
                        ),
                        side: BorderSide(
                          color: selected
                              ? AppColors.softLavender
                              : AppColors.glassBorder,
                        ),
                      );
                    }).toList(),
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
