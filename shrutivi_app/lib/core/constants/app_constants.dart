import 'package:flutter/material.dart';

/// Central application constants, remote endpoints, and curated fallback feeds.
class AppConstants {
  AppConstants._();

  static const String appName = 'Shrutivi';
  static const String appTagline = 'Feel Every Frequency';
  static const String fallbackAppVersion = '1.0.0';

  /// Placeholder GitHub Raw URL for remote feature switch & APK auto-updater.
  /// Replace this URL with your own GitHub repository's raw `config.json` link.
  static const String remoteConfigUrl =
      'https://raw.githubusercontent.com/shrutivi-app/config/main/config.json';

  static const String fallbackApkUrl = 'https://shrutivi.netlify.app';

  /// Open-source Radio Browser API mirrors.
  static const List<String> radioBrowserMirrors = [
    'https://de1.api.radio-browser.info',
    'https://at1.api.radio-browser.info',
    'https://nl1.api.radio-browser.info',
  ];

  /// Free iTunes Podcast Search API endpoint.
  static const String itunesPodcastSearchBase =
      'https://itunes.apple.com/search';

  /// Public Piped / Invidious fallback instances for Part 1 Music Engine.
  static const List<String> pipedInstances = [
    'https://pipedapi.kavin.rocks',
    'https://pipedapi.tokhmi.xyz',
    'https://api.piped.private.coffee',
  ];

  static const List<String> invidiousInstances = [
    'https://iv.ggtyler.dev',
    'https://inv.nadeko.net',
    'https://yewtu.be',
  ];

  /// Explore screen gradient category cards.
  static const List<ExploreCategory> exploreCategories = [
    ExploreCategory(
      id: 'trending_hits',
      title: 'Trending Hits',
      subtitle: 'Bollywood, Punjabi & Global',
      searchQuery: 'Trending Hindi Bollywood Songs 2026',
      sourceFilter: 'music',
      requiresMusicEngine: true,
      gradientColors: [Color(0xFF8B5CF6), Color(0xFF4C1D95)],
      icon: Icons.local_fire_department_rounded,
    ),
    ExploreCategory(
      id: 'lofi_chill',
      title: 'Lo-Fi Chill',
      subtitle: 'Focus, Study & Late Night',
      searchQuery: 'lofi',
      sourceFilter: 'lofi',
      requiresMusicEngine: false,
      gradientColors: [Color(0xFF6366F1), Color(0xFF312E81)],
      icon: Icons.nights_stay_rounded,
    ),
    ExploreCategory(
      id: 'hindi_podcasts',
      title: 'Hindi Podcasts',
      subtitle: 'Stories, Tech & Motivation',
      searchQuery: 'hindi podcast',
      sourceFilter: 'podcast',
      requiresMusicEngine: false,
      gradientColors: [Color(0xFFEC4899), Color(0xFF831843)],
      icon: Icons.mic_rounded,
    ),
    ExploreCategory(
      id: 'live_fm',
      title: 'Live FM',
      subtitle: 'Indian & Global Stations',
      searchQuery: 'hindi',
      sourceFilter: 'radio',
      requiresMusicEngine: false,
      gradientColors: [Color(0xFF10B981), Color(0xFF064E3B)],
      icon: Icons.radio_rounded,
    ),
    ExploreCategory(
      id: 'devotional',
      title: 'Devotional',
      subtitle: 'Mantras, Flute & Peace',
      searchQuery: 'devotional meditation',
      sourceFilter: 'lofi',
      requiresMusicEngine: false,
      gradientColors: [Color(0xFFF59E0B), Color(0xFF78350F)],
      icon: Icons.self_improvement_rounded,
    ),
    ExploreCategory(
      id: 'workout',
      title: 'Workout',
      subtitle: 'High Energy & Bass Boost',
      searchQuery: 'workout upbeat bass electronic',
      sourceFilter: 'all',
      requiresMusicEngine: false,
      gradientColors: [Color(0xFFEF4444), Color(0xFF7F1D1D)],
      icon: Icons.bolt_rounded,
    ),
  ];
}

class ExploreCategory {
  final String id;
  final String title;
  final String subtitle;
  final String searchQuery;
  final String sourceFilter;
  final bool requiresMusicEngine;
  final List<Color> gradientColors;
  final IconData icon;

  const ExploreCategory({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.searchQuery,
    required this.sourceFilter,
    required this.requiresMusicEngine,
    required this.gradientColors,
    required this.icon,
  });
}
