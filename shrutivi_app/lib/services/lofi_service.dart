import '../models/media_item_model.dart';

/// Safe Core Engine: Built-in curated royalty-free Lo-Fi, Chill, Instrumental,
/// and Devotional / Meditation streams (`sourceType: "lofi"`).
///
/// Always available immediately on first launch without external API latency.
class LofiService {
  static const List<ShrutiviTrack> curatedTracks = [
    ShrutiviTrack(
      id: 'lofi_midnight_horizons',
      title: 'Midnight Horizons',
      artist: 'Shrutivi Studio Sessions',
      artworkUrl:
          'https://images.unsplash.com/photo-1518609878373-06d740f60d8b?auto=format&fit=crop&w=800&q=80',
      streamUrl: 'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-1.mp3',
      sourceType: 'lofi',
      durationSeconds: 372,
      description:
          'A cinematic synth-chill journey crafted for late-night focus, creative flow, and deep relaxation.',
      lyricsOrNotes:
          'Instrumental Ambient Session • 432 Hz Warm Pad & Analog Keys\n\nClose your eyes and drift through electric violet frequencies.',
      isLive: false,
      tags: ['lofi', 'chill', 'featured', 'ambient', 'study'],
    ),
    ShrutiviTrack(
      id: 'lofi_velvet_skies',
      title: 'Velvet Skies (Lo-Fi)',
      artist: 'Lumen Grove',
      artworkUrl:
          'https://images.unsplash.com/photo-1534447677768-be436bb09401?auto=format&fit=crop&w=800&q=80',
      streamUrl: 'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-2.mp3',
      sourceType: 'lofi',
      durationSeconds: 425,
      description:
          'Soft downtempo beats blended with dusty Rhodes chords for peaceful evening listening.',
      lyricsOrNotes:
          'Instrumental Lo-Fi Beats • 78 BPM\nWarm vinyl crackle and mellow stereo pads.',
      isLive: false,
      tags: ['lofi', 'chill', 'study', 'night'],
    ),
    ShrutiviTrack(
      id: 'lofi_city_pulse',
      title: 'City Pulse Chillhop',
      artist: 'Neon Drift Collective',
      artworkUrl:
          'https://images.unsplash.com/photo-1470225620780-dba8ba36b745?auto=format&fit=crop&w=800&q=80',
      streamUrl: 'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-3.mp3',
      sourceType: 'lofi',
      durationSeconds: 344,
      description:
          'Rhythmic late-night chillhop and warm sub-bass grooves for coding and workouts.',
      lyricsOrNotes:
          'Instrumental Chillhop • 92 BPM\nClean stereo imaging for headphones.',
      isLive: false,
      tags: ['lofi', 'workout', 'focus', 'electronic'],
    ),
    ShrutiviTrack(
      id: 'lofi_groove_salad_live',
      title: 'Groove Salad 24/7 Chill',
      artist: 'SomaFM Ambient Radio',
      artworkUrl:
          'https://images.unsplash.com/photo-1511671782779-c97d3d27a1d4?auto=format&fit=crop&w=800&q=80',
      streamUrl: 'https://ice1.somafm.com/groovesalad-128-mp3',
      sourceType: 'lofi',
      durationSeconds: 0,
      description:
          'Continuous ambient and downtempo beat stream — zero interruptions, 128 kbps MP3.',
      lyricsOrNotes:
          'Live 24/7 Royalty-Free Chill Stream • Ambient / Downtempo',
      isLive: true,
      tags: ['lofi', 'chill', 'live', 'study'],
    ),
    ShrutiviTrack(
      id: 'lofi_drone_meditation',
      title: 'Sacred Silence & Flute',
      artist: 'SomaFM Drone Zone',
      artworkUrl:
          'https://images.unsplash.com/photo-1506126613408-eca07ce68773?auto=format&fit=crop&w=800&q=80',
      streamUrl: 'https://ice1.somafm.com/dronezone-128-mp3',
      sourceType: 'lofi',
      durationSeconds: 0,
      description:
          'Deep atmospheric soundscapes designed for meditation, yoga, and devotional stillness.',
      lyricsOrNotes:
          'Live 24/7 Meditation & Devotional Soundscape\nBreathe deeply and tune into calm frequencies.',
      isLive: true,
      tags: ['devotional', 'meditation', 'lofi', 'sleep'],
    ),
    ShrutiviTrack(
      id: 'lofi_cosmic_mantra',
      title: 'Deep Space Serenity',
      artist: 'Celestial Frequencies',
      artworkUrl:
          'https://images.unsplash.com/photo-1462331940025-496dfbfc7564?auto=format&fit=crop&w=800&q=80',
      streamUrl: 'https://ice1.somafm.com/deepspaceone-128-mp3',
      sourceType: 'lofi',
      durationSeconds: 0,
      description:
          'Expansive ambient textures for sleep timer sessions and deep devotional mindfulness.',
      lyricsOrNotes:
          'Live Ambient Space Stream • Ideal with Shrutivi Sleep Timer.',
      isLive: true,
      tags: ['devotional', 'meditation', 'sleep', 'lofi'],
    ),
    ShrutiviTrack(
      id: 'lofi_dawn_energy',
      title: 'Dawn Horizon Uplift',
      artist: 'Aura Pulse',
      artworkUrl:
          'https://images.unsplash.com/photo-1514525253161-7a46d19cd819?auto=format&fit=crop&w=800&q=80',
      streamUrl: 'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-8.mp3',
      sourceType: 'lofi',
      durationSeconds: 326,
      description:
          'Upbeat synth-driven instrumental track tailored for morning runs and workout focus.',
      lyricsOrNotes:
          'Upbeat Instrumental • 118 BPM\nProgressive synth leads & driving percussion.',
      isLive: false,
      tags: ['workout', 'upbeat', 'instrumental'],
    ),
    ShrutiviTrack(
      id: 'lofi_lush_vocals',
      title: 'Lush Dreamwave',
      artist: 'Ethereal Echoes',
      artworkUrl:
          'https://images.unsplash.com/photo-1493225457124-a3eb161ffa5f?auto=format&fit=crop&w=800&q=80',
      streamUrl: 'https://ice1.somafm.com/lush-128-mp3',
      sourceType: 'lofi',
      durationSeconds: 0,
      description:
          'Warm electronic chill and dreamwave melodies for unwinding after work.',
      lyricsOrNotes: 'Live 24/7 Dreamwave & Mellow Electronic Stream.',
      isLive: true,
      tags: ['lofi', 'chill', 'electronic'],
    ),
  ];

  List<ShrutiviTrack> getCuratedTracks() => List.unmodifiable(curatedTracks);

  List<ShrutiviTrack> search(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return getCuratedTracks();
    return curatedTracks.where((track) {
      return track.title.toLowerCase().contains(q) ||
          track.artist.toLowerCase().contains(q) ||
          track.description.toLowerCase().contains(q) ||
          track.tags.any((tag) => tag.toLowerCase().contains(q));
    }).toList();
  }
}
