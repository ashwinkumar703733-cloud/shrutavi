import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import '../core/providers/config_provider.dart';
import '../core/providers/library_provider.dart';
import '../core/providers/player_provider.dart';
import '../core/theme/app_colors.dart';
import '../models/media_item_model.dart';
import '../models/playlist_model.dart';
import '../services/whatsapp_share_service.dart';
import '../widgets/glass_container.dart';
import '../widgets/track_card.dart';
import 'category_detail_screen.dart';

/// Screen 4 (Your Library): Filter chips ("Liked", "Playlists", "Podcasts", "Radio"),
/// pinned gradient "Liked Tracks" card, Data Protection Rule enforcement, and
/// JSON Backup & Restore + Remote Engine inspection.
class LibraryScreen extends StatefulWidget {
  const LibraryScreen({super.key});

  @override
  State<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends State<LibraryScreen> {
  String _selectedChip = 'Liked';

  static const List<String> _filters = [
    'Liked',
    'Playlists',
    'Podcasts',
    'Radio',
  ];

  @override
  Widget build(BuildContext context) {
    final config = context.watch<ConfigProvider>();
    final library = context.watch<LibraryProvider>();
    final player = context.watch<PlayerProvider>();

    final likedTracks = library.likedTracks;
    final playlists = library.playlists;
    final history = library.historyTracks;

    final List<ShrutiviTrack> filteredItems;
    switch (_selectedChip) {
      case 'Podcasts':
        filteredItems =
            likedTracks.where((t) => t.sourceType == 'podcast').toList();
        break;
      case 'Radio':
        filteredItems =
            likedTracks.where((t) => t.sourceType == 'radio').toList();
        break;
      case 'Liked':
      default:
        filteredItems = likedTracks;
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 185),
      children: [
        Row(
          children: [
            const Expanded(
              child: Text(
                'Your Library',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
            IconButton(
              icon: const Icon(
                Icons.settings_backup_restore_rounded,
                color: AppColors.softLavender,
              ),
              tooltip: 'Backup & Settings',
              onPressed: () => _showSettingsAndBackupSheet(context),
            ),
          ],
        ),
        const SizedBox(height: 12),

        // Filter Chips
        SizedBox(
          height: 36,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: _filters.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (context, index) {
              final chip = _filters[index];
              final active = chip == _selectedChip;
              return ChoiceChip(
                label: Text(chip),
                selected: active,
                selectedColor: AppColors.electricViolet,
                backgroundColor: AppColors.glassSurface,
                side: BorderSide(
                  color: active ? AppColors.softLavender : AppColors.glassBorder,
                ),
                labelStyle: TextStyle(
                  color: active ? Colors.white : AppColors.textSecondary,
                  fontWeight: FontWeight.w600,
                  fontSize: 12.5,
                ),
                onSelected: (_) => setState(() => _selectedChip = chip),
              );
            },
          ),
        ),
        const SizedBox(height: 16),

        // Pinned Purple Gradient Card for "Liked Tracks"
        GestureDetector(
          onTap: () {
            if (likedTracks.isNotEmpty) {
              player.playTrack(likedTracks.first, queue: likedTracks);
            }
          },
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              gradient: AppColors.likedCardGradient,
              border: Border.all(
                color: AppColors.softLavender.withValues(alpha: 0.4),
              ),
              boxShadow: [
                BoxShadow(
                  color: AppColors.electricViolet.withValues(alpha: 0.25),
                  blurRadius: 22,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            padding: const EdgeInsets.all(18),
            child: Row(
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Icon(
                    Icons.favorite_rounded,
                    color: Colors.white,
                    size: 28,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Liked Tracks',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        '${likedTracks.length} saved • Local-first Hive storage',
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 12.5,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  width: 42,
                  height: 42,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.electricViolet,
                  ),
                  child: const Icon(
                    Icons.play_arrow_rounded,
                    color: Colors.white,
                    size: 26,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),

        if (_selectedChip == 'Playlists') ...[
          Row(
            children: [
              const Text(
                'Your Playlists',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const Spacer(),
              TextButton.icon(
                onPressed: () => _showCreatePlaylistDialog(context),
                icon: const Icon(Icons.add_rounded, color: AppColors.softLavender),
                label: const Text(
                  'New Playlist',
                  style: TextStyle(color: AppColors.softLavender),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (playlists.isEmpty)
            GlassContainer(
              padding: const EdgeInsets.all(18),
              child: const Text(
                'No custom playlists yet. Tap "New Playlist" or the + icon on any track.',
                style: TextStyle(color: AppColors.textSecondary),
              ),
            )
          else
            ...playlists.map(
              (pl) => _PlaylistTile(
                playlist: pl,
                enableMusicEngine: config.enableMusicEngine,
              ),
            ),
        ] else ...[
          Text(
            _selectedChip == 'Liked'
                ? 'Saved Favorites'
                : 'Saved $_selectedChip',
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 10),
          if (filteredItems.isEmpty)
            GlassContainer(
              padding: const EdgeInsets.all(18),
              child: Text(
                'No $_selectedChip saved yet. Tap the heart icon on any track, podcast, or FM station.',
                style: const TextStyle(color: AppColors.textSecondary),
              ),
            )
          else
            ...filteredItems.map(
              (track) => TrackListTile(track: track, queue: filteredItems),
            ),
        ],

        if (history.isNotEmpty) ...[
          const SizedBox(height: 24),
          const Text(
            'Recently Played',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 10),
          ...history.take(10).map(
                (track) => TrackListTile(track: track, queue: history),
              ),
        ],

        const SizedBox(height: 22),

        // Viral WhatsApp Invite Card
        GlassContainer(
          borderRadius: 20,
          padding: const EdgeInsets.all(16),
          borderColor: AppColors.liveGreen.withValues(alpha: 0.35),
          onTap: () => WhatsAppShareService.shareAppInviteOnWhatsApp(
            appDownloadUrl: config.apkDownloadUrl,
          ),
          child: const Row(
            children: [
              Icon(
                Icons.share_rounded,
                color: AppColors.liveGreen,
              ),
              SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Share Shrutivi on WhatsApp',
                      style: TextStyle(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w700,
                        fontSize: 14.5,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'Send an instant invite with the free download link',
                      style: TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right_rounded, color: AppColors.textMuted),
            ],
          ),
        ),

        const SizedBox(height: 12),

        // Quick Backup & Restore Card
        GlassContainer(
          borderRadius: 20,
          padding: const EdgeInsets.all(16),
          onTap: () => _showSettingsAndBackupSheet(context),
          child: const Row(
            children: [
              Icon(
                Icons.cloud_done_outlined,
                color: AppColors.softLavender,
              ),
              SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Backup & Restore Data',
                      style: TextStyle(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w700,
                        fontSize: 14.5,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'Export or import playlists & likes as a portable .json file',
                      style: TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right_rounded, color: AppColors.textMuted),
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _showCreatePlaylistDialog(BuildContext context) async {
    final controller = TextEditingController();
    await showDialog<void>(
      context: context,
      builder: (dialogCtx) {
        return AlertDialog(
          backgroundColor: AppColors.slateGlass,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
            side: BorderSide(color: AppColors.glassBorderStrong),
          ),
          title: const Text(
            'Create Playlist',
            style: TextStyle(color: AppColors.textPrimary),
          ),
          content: TextField(
            controller: controller,
            autofocus: true,
            style: const TextStyle(color: AppColors.textPrimary),
            decoration: const InputDecoration(
              hintText: 'e.g. Late Night Vibes',
              hintStyle: TextStyle(color: AppColors.textMuted),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogCtx),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.electricViolet,
                foregroundColor: Colors.white,
              ),
              onPressed: () async {
                final name = controller.text.trim();
                if (name.isNotEmpty) {
                  await context.read<LibraryProvider>().createPlaylist(name);
                }
                if (dialogCtx.mounted) Navigator.pop(dialogCtx);
              },
              child: const Text('Create'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _showSettingsAndBackupSheet(BuildContext context) async {
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (sheetCtx) {
        return Consumer2<LibraryProvider, ConfigProvider>(
          builder: (context, library, config, _) {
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
                    const Text(
                      'Backup, Restore & Remote Engine',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'App v${config.installedVersion} • Remote v${config.latestVersion}',
                      style: const TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 16),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(
                        Icons.file_upload_outlined,
                        color: AppColors.softLavender,
                      ),
                      title: const Text(
                        'Export Backup (.json)',
                        style: TextStyle(
                          color: AppColors.textPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      subtitle: const Text(
                        'Save & share all likes, playlists, and settings',
                        style: TextStyle(
                          color: AppColors.textMuted,
                          fontSize: 12,
                        ),
                      ),
                      onTap: () async {
                        await _exportBackup(context, library);
                      },
                    ),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(
                        Icons.file_download_outlined,
                        color: AppColors.softLavender,
                      ),
                      title: const Text(
                        'Restore from Backup (.json)',
                        style: TextStyle(
                          color: AppColors.textPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      subtitle: const Text(
                        'Pick a previously exported Shrutivi JSON file',
                        style: TextStyle(
                          color: AppColors.textMuted,
                          fontSize: 12,
                        ),
                      ),
                      onTap: () async {
                        await _importBackup(context, library);
                      },
                    ),
                    const Divider(color: Color(0xFF2D2D42)),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      activeColor: AppColors.electricViolet,
                      title: const Text(
                        'Music Engine (Part 1 Switch)',
                        style: TextStyle(
                          color: AppColors.textPrimary,
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                        ),
                      ),
                      subtitle: const Text(
                        'Controlled remotely via config.json; toggle locally to preview Safe Core mode',
                        style: TextStyle(
                          color: AppColors.textMuted,
                          fontSize: 11.5,
                        ),
                      ),
                      value: config.enableMusicEngine,
                      onChanged: (val) => config.setMusicEnginePreview(val),
                    ),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(
                        Icons.refresh_rounded,
                        color: AppColors.softLavender,
                      ),
                      title: const Text(
                        'Sync Remote config.json Now',
                        style: TextStyle(
                          color: AppColors.textPrimary,
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                        ),
                      ),
                      onTap: () async {
                        await config.refreshConfig();
                        if (sheetCtx.mounted) {
                          Navigator.pop(sheetCtx);
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Remote configuration synced'),
                            ),
                          );
                        }
                      },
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

  Future<void> _exportBackup(
    BuildContext context,
    LibraryProvider library,
  ) async {
    try {
      final jsonStr = library.exportBackupJson();
      final dir = await getApplicationDocumentsDirectory();
      final fileName =
          'shrutivi_backup_${DateTime.now().millisecondsSinceEpoch}.json';
      final file = File('${dir.path}/$fileName');
      await file.writeAsString(jsonStr);

      await Share.shareXFiles(
        [XFile(file.path)],
        subject: 'Shrutivi Backup',
        text: 'My Shrutivi playlists and liked tracks backup.',
      );
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Export failed: $e')),
        );
      }
    }
  }

  Future<void> _importBackup(
    BuildContext context,
    LibraryProvider library,
  ) async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['json'],
      );
      if (result == null || result.files.single.path == null) return;
      final file = File(result.files.single.path!);
      final content = await file.readAsString();
      final count = await library.importBackupJson(content);
      if (context.mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Restored $count items from backup')),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Restore failed: $e')),
        );
      }
    }
  }
}

class _PlaylistTile extends StatelessWidget {
  final UserPlaylist playlist;
  final bool enableMusicEngine;

  const _PlaylistTile({
    required this.playlist,
    required this.enableMusicEngine,
  });

  @override
  Widget build(BuildContext context) {
    final visible = playlist.visibleTracks(enableMusicEngine: enableMusicEngine);
    return GlassContainer(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      borderRadius: 18,
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute<void>(
            builder: (_) => CategoryDetailScreen(
              title: playlist.name,
              subtitle: '${visible.length} tracks',
              preloadedTracks: visible,
            ),
          ),
        );
      },
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              gradient: AppColors.violetButtonGradient,
            ),
            child: const Icon(Icons.queue_music_rounded, color: Colors.white),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  playlist.name,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                  ),
                ),
                Text(
                  '${visible.length} tracks',
                  style: const TextStyle(
                    color: AppColors.textMuted,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(
              Icons.delete_outline_rounded,
              color: AppColors.textMuted,
            ),
            onPressed: () =>
                context.read<LibraryProvider>().deletePlaylist(playlist.id),
          ),
        ],
      ),
    );
  }
}
