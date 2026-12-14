import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/providers/config_provider.dart';
import '../core/theme/app_colors.dart';
import 'glass_container.dart';

/// Reusable monetization banner slot placed cleanly above the mini-player on
/// Explore and Library screens. Controlled remotely via `config.json` (`show_ads`).
///
/// To integrate Start.io or AppLovin MAX later:
/// Replace the inner placeholder `Row` with `StartAppBanner(...)` or
/// `MaxAdView(adUnitId: ..., adFormat: AdFormat.banner)`.
class AdBannerWidget extends StatelessWidget {
  final String placementId;

  const AdBannerWidget({
    super.key,
    this.placementId = 'shrutivi_banner_default',
  });

  @override
  Widget build(BuildContext context) {
    final showAds = context.select<ConfigProvider, bool>((c) => c.showAds);
    if (!showAds) return const SizedBox.shrink();

    return GlassContainer(
      margin: const EdgeInsets.fromLTRB(14, 4, 14, 4),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      borderRadius: 14,
      borderColor: AppColors.glassBorder,
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
            decoration: BoxDecoration(
              color: AppColors.electricViolet.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(6),
            ),
            child: const Text(
              'AD',
              style: TextStyle(
                color: AppColors.softLavender,
                fontSize: 10,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.6,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Sponsored Audio Slot ($placementId) • Ready for Start.io / AppLovin MAX',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 11.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
