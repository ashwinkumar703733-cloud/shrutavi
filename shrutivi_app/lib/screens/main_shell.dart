import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/providers/catalog_provider.dart';
import '../core/providers/config_provider.dart';
import '../core/providers/library_provider.dart';
import '../core/theme/app_colors.dart';
import '../widgets/ad_banner_widget.dart';
import '../widgets/floating_mini_player.dart';
import '../widgets/glass_bottom_nav.dart';
import '../widgets/update_bottom_sheet.dart';
import 'explore_screen.dart';
import 'home_screen.dart';
import 'library_screen.dart';
import 'radio_screen.dart';

/// Root navigation shell with 4 tabs (Home, Explore, Radio, Library),
/// persistent floating glass mini-player, banner ad slots on Explore/Library,
/// and automatic remote APK update check.
class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _currentIndex = 0;
  bool _updateSheetShown = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkAndShowUpdatePopup();
    });
  }

  void _checkAndShowUpdatePopup() {
    if (!mounted || _updateSheetShown) return;
    final config = context.read<ConfigProvider>();
    if (config.isUpdateAvailable) {
      _updateSheetShown = true;
      showUpdateAvailableSheet(
        context,
        currentVersion: config.installedVersion,
        latestVersion: config.latestVersion,
        downloadUrl: config.apkDownloadUrl,
        onDismiss: config.dismissUpdate,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final config = context.watch<ConfigProvider>();

    // Propagate Kill Switch changes cleanly to Catalog and Library without side effects.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context
          .read<CatalogProvider>()
          .updateMusicEngineFlag(config.enableMusicEngine);
      context
          .read<LibraryProvider>()
          .updateMusicEngineFlag(config.enableMusicEngine);
      if (config.isUpdateAvailable && !_updateSheetShown) {
        _checkAndShowUpdatePopup();
      }
    });

    final showAdSlot = _currentIndex == 1 || _currentIndex == 3;

    return Scaffold(
      backgroundColor: AppColors.obsidianBlack,
      body: Stack(
        children: [
          // Subtle ambient radial purple glow behind the obsidian surface
          Positioned(
            top: -120,
            left: -80,
            child: Container(
              width: 320,
              height: 320,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    AppColors.electricViolet.withValues(alpha: 0.22),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
          SafeArea(
            bottom: false,
            child: IndexedStack(
              index: _currentIndex,
              children: [
                HomeScreen(
                  onOpenSearch: () => setState(() => _currentIndex = 1),
                  onOpenRadioTab: () => setState(() => _currentIndex = 2),
                  onOpenLibraryTab: () => setState(() => _currentIndex = 3),
                ),
                const ExploreScreen(),
                const RadioScreen(),
                const LibraryScreen(),
              ],
            ),
          ),

          // Pinned bottom stack: AdBannerWidget (Explore/Library) + Mini-Player + BottomNav
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (showAdSlot)
                  AdBannerWidget(
                    placementId:
                        _currentIndex == 1 ? 'explore_banner' : 'library_banner',
                  ),
                const FloatingMiniPlayer(),
                GlassBottomNav(
                  currentIndex: _currentIndex,
                  onTap: (idx) => setState(() => _currentIndex = idx),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
