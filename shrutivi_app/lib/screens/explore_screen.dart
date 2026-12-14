import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/constants/app_constants.dart';
import '../core/providers/catalog_provider.dart';
import '../core/providers/config_provider.dart';
import '../core/theme/app_colors.dart';
import '../widgets/glass_container.dart';
import '../widgets/track_card.dart';
import 'category_detail_screen.dart';

/// Screen 3 (Explore & Search): Unified debounced search bar across all active
/// engines + 2-column grid of vibrant gradient category cards.
class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key});

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  final TextEditingController _searchController = TextEditingController();
  Timer? _debounce;

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 450), () {
      if (!mounted) return;
      context.read<CatalogProvider>().searchAll(value);
    });
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final config = context.watch<ConfigProvider>();
    final catalog = context.watch<CatalogProvider>();
    final musicEnabled = config.enableMusicEngine;

    final visibleCategories = AppConstants.exploreCategories
        .where((cat) => musicEnabled || !cat.requiresMusicEngine)
        .toList();

    final query = _searchController.text.trim();

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 185),
      children: [
        const Text(
          'Explore',
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.w800,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          musicEnabled
              ? 'Search music, Hindi podcasts, Lo-Fi, and live FM stations'
              : 'Search Hindi podcasts, Lo-Fi chill, and live FM stations',
          style: const TextStyle(
            color: AppColors.textSecondary,
            fontSize: 13,
          ),
        ),
        const SizedBox(height: 16),

        // Unified Search Bar
        GlassContainer(
          borderRadius: 18,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
          borderColor: query.isNotEmpty
              ? AppColors.electricViolet
              : AppColors.glassBorder,
          child: Row(
            children: [
              const Icon(Icons.search_rounded, color: AppColors.softLavender),
              const SizedBox(width: 10),
              Expanded(
                child: TextField(
                  controller: _searchController,
                  onChanged: _onSearchChanged,
                  style: const TextStyle(color: AppColors.textPrimary),
                  decoration: InputDecoration(
                    hintText: musicEnabled
                        ? 'Artists, songs, podcasts, FM...'
                        : 'Podcasts, Lo-Fi, FM stations...',
                    hintStyle: const TextStyle(color: AppColors.textMuted),
                    border: InputBorder.none,
                  ),
                ),
              ),
              if (query.isNotEmpty)
                IconButton(
                  icon: const Icon(
                    Icons.close_rounded,
                    color: AppColors.textMuted,
                    size: 20,
                  ),
                  onPressed: () {
                    _searchController.clear();
                    catalog.searchAll('');
                    setState(() {});
                  },
                ),
            ],
          ),
        ),

        const SizedBox(height: 20),

        if (query.isNotEmpty) ...[
          Row(
            children: [
              const Text(
                'Search Results',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const Spacer(),
              if (catalog.isSearching)
                const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: AppColors.electricViolet,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          if (!catalog.isSearching && catalog.searchResults.isEmpty)
            GlassContainer(
              padding: const EdgeInsets.all(20),
              child: Text(
                'No results found for "$query". Try another keyword.',
                style: const TextStyle(color: AppColors.textSecondary),
              ),
            )
          else
            ...catalog.searchResults.map(
              (track) => TrackListTile(
                track: track,
                queue: catalog.searchResults,
              ),
            ),
        ] else ...[
          const Text(
            'Browse Categories',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 14),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: visibleCategories.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 1.42,
            ),
            itemBuilder: (context, index) {
              final cat = visibleCategories[index];
              return GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute<void>(
                      builder: (_) => CategoryDetailScreen(
                        title: cat.title,
                        subtitle: cat.subtitle,
                        query: cat.searchQuery,
                        sourceFilter: cat.sourceFilter,
                      ),
                    ),
                  );
                },
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(22),
                    gradient: LinearGradient(
                      colors: cat.gradientColors,
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.16),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: cat.gradientColors.first.withValues(alpha: 0.3),
                        blurRadius: 16,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  padding: const EdgeInsets.all(15),
                  child: Stack(
                    children: [
                      Positioned(
                        right: -6,
                        bottom: -6,
                        child: Icon(
                          cat.icon,
                          size: 56,
                          color: Colors.white.withValues(alpha: 0.18),
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(cat.icon, color: Colors.white, size: 24),
                          const Spacer(),
                          Text(
                            cat.title,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                              fontSize: 15.5,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            cat.subtitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.8),
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ],
    );
  }
}
