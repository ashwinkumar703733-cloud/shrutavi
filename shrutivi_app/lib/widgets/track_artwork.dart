import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import '../core/theme/app_colors.dart';

/// Rounded artwork renderer with smooth cached loading and obsidian-violet fallback.
class TrackArtwork extends StatelessWidget {
  final String imageUrl;
  final double size;
  final double borderRadius;
  final String sourceType;

  const TrackArtwork({
    super.key,
    required this.imageUrl,
    this.size = 56,
    this.borderRadius = 14,
    this.sourceType = 'lofi',
  });

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(borderRadius);
    if (!imageUrl.startsWith('http')) {
      return _fallbackBox(radius);
    }

    return ClipRRect(
      borderRadius: radius,
      child: CachedNetworkImage(
        imageUrl: imageUrl,
        width: size,
        height: size,
        fit: BoxFit.cover,
        placeholder: (context, url) => _fallbackBox(radius),
        errorWidget: (context, url, error) => _fallbackBox(radius),
      ),
    );
  }

  Widget _fallbackBox(BorderRadius radius) {
    final IconData icon;
    switch (sourceType) {
      case 'podcast':
        icon = Icons.mic_rounded;
        break;
      case 'radio':
        icon = Icons.radio_rounded;
        break;
      case 'music':
        icon = Icons.music_note_rounded;
        break;
      default:
        icon = Icons.graphic_eq_rounded;
    }

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: radius,
        gradient: const LinearGradient(
          colors: [Color(0xFF3B1D7A), Color(0xFF181826)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        border: Border.all(color: AppColors.glassBorder),
      ),
      child: Icon(
        icon,
        color: AppColors.softLavender,
        size: size * 0.42,
      ),
    );
  }
}
