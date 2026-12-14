import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/providers/catalog_provider.dart';
import '../core/theme/app_colors.dart';
import '../widgets/glass_container.dart';
import '../widgets/track_card.dart';

/// Live FM Radio tab powered by the free open-source Radio Browser API.
class RadioScreen extends StatefulWidget {
  const RadioScreen({super.key});

  @override
  State<RadioScreen> createState() => _RadioScreenState();
}

class _RadioScreenState extends State<RadioScreen> {
  final TextEditingController _searchController = TextEditingController();
  Timer? _debounce;
  String _selectedChip = 'All India';

  static const List<Map<String, String>> _quickFilters = [
    {'label': 'All India', 'query': ''},
    {'label': 'Hindi / Bollywood', 'query': 'hindi'},
    {'label': 'Devotional', 'query': 'bhajan'},
    {'label': 'Chill / Lo-Fi', 'query': 'chill'},
    {'label': 'News & Talk', 'query': 'news'},
  ];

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
      context.read<CatalogProvider>().loadRadioStations(query: value);
    });
  }

  @override
  Widget build(BuildContext context) {
    final catalog = context.watch<CatalogProvider>();

    return RefreshIndicator(
      color: AppColors.electricViolet,
      backgroundColor: AppColors.slateGlass,
      onRefresh: () => catalog.loadRadioStations(query: _searchController.text),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 160),
        children: [
          Row(
            children: [
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Live Radio',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    SizedBox(height: 3),
                    Text(
                      'Real-time Indian & global FM via Radio Browser',
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: AppColors.liveGreen.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: AppColors.liveGreen.withValues(alpha: 0.45),
                  ),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.sensors_rounded,
                        color: AppColors.liveGreen, size: 15),
                    SizedBox(width: 5),
                    Text(
                      'ON AIR',
                      style: TextStyle(
                        color: AppColors.liveGreen,
                        fontWeight: FontWeight.w800,
                        fontSize: 10.5,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Instant Station Search
          GlassContainer(
            borderRadius: 18,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
            child: Row(
              children: [
                const Icon(Icons.search_rounded, color: AppColors.softLavender),
                const SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    controller: _searchController,
                    onChanged: _onSearchChanged,
                    style: const TextStyle(color: AppColors.textPrimary),
                    decoration: const InputDecoration(
                      hintText: 'Search FM stations, cities, genres...',
                      hintStyle: TextStyle(color: AppColors.textMuted),
                      border: InputBorder.none,
                    ),
                  ),
                ),
                if (_searchController.text.isNotEmpty)
                  IconButton(
                    icon: const Icon(
                      Icons.close_rounded,
                      color: AppColors.textMuted,
                      size: 20,
                    ),
                    onPressed: () {
                      _searchController.clear();
                      setState(() => _selectedChip = 'All India');
                      catalog.loadRadioStations();
                    },
                  ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Quick Filter Chips
          SizedBox(
            height: 36,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: _quickFilters.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final item = _quickFilters[index];
                final label = item['label']!;
                final active = label == _selectedChip;
                return ChoiceChip(
                  label: Text(label),
                  selected: active,
                  selectedColor: AppColors.electricViolet,
                  backgroundColor: AppColors.glassSurface,
                  side: BorderSide(
                    color: active
                        ? AppColors.softLavender
                        : AppColors.glassBorder,
                  ),
                  labelStyle: TextStyle(
                    color: active ? Colors.white : AppColors.textSecondary,
                    fontWeight: FontWeight.w600,
                    fontSize: 12.5,
                  ),
                  onSelected: (_) {
                    setState(() => _selectedChip = label);
                    _searchController.text = item['query']!;
                    catalog.loadRadioStations(query: item['query']!);
                  },
                );
              },
            ),
          ),
          const SizedBox(height: 16),

          if (catalog.isLoadingRadio)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 48),
              child: Center(
                child: CircularProgressIndicator(
                  color: AppColors.electricViolet,
                ),
              ),
            )
          else if (catalog.radioStations.isEmpty)
            GlassContainer(
              padding: const EdgeInsets.all(20),
              child: const Text(
                'No radio stations matched your search. Pull down to reload Indian FM stations.',
                style: TextStyle(color: AppColors.textSecondary),
              ),
            )
          else
            ...catalog.radioStations.map(
              (station) => TrackListTile(
                track: station,
                queue: catalog.radioStations,
              ),
            ),
        ],
      ),
    );
  }
}
