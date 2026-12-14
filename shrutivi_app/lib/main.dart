import 'package:audio_service/audio_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'core/providers/catalog_provider.dart';
import 'core/providers/config_provider.dart';
import 'core/providers/library_provider.dart';
import 'core/providers/player_provider.dart';
import 'core/theme/app_colors.dart';
import 'core/theme/app_theme.dart';
import 'screens/main_shell.dart';
import 'services/audio_player_handler.dart';
import 'services/local_storage_service.dart';
import 'services/music_engine_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: AppColors.obsidianBlack,
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );

  final localStorage = LocalStorageService();
  await localStorage.init();

  final musicEngine = MusicEngineService();
  final audioHandler = await AudioService.init<ShrutiviAudioHandler>(
    builder: () => ShrutiviAudioHandler(musicEngine: musicEngine),
    config: const AudioServiceConfig(
      androidNotificationChannelId: 'com.shrutivi.audio.channel',
      androidNotificationChannelName: 'Shrutivi Playback',
      androidNotificationOngoing: true,
      androidStopForegroundOnPause: true,
    ),
  );

  final configProvider = ConfigProvider();
  await configProvider.initialize();

  final libraryProvider = LibraryProvider(storage: localStorage)
    ..updateMusicEngineFlag(configProvider.enableMusicEngine);

  final catalogProvider = CatalogProvider(musicService: musicEngine)
    ..updateMusicEngineFlag(configProvider.enableMusicEngine)
    ..loadInitialCatalog();

  final playerProvider = PlayerProvider(
    handler: audioHandler,
    library: libraryProvider,
  );

  runApp(
    ShrutiviApp(
      configProvider: configProvider,
      libraryProvider: libraryProvider,
      catalogProvider: catalogProvider,
      playerProvider: playerProvider,
    ),
  );
}

class ShrutiviApp extends StatelessWidget {
  final ConfigProvider configProvider;
  final LibraryProvider libraryProvider;
  final CatalogProvider catalogProvider;
  final PlayerProvider playerProvider;

  const ShrutiviApp({
    super.key,
    required this.configProvider,
    required this.libraryProvider,
    required this.catalogProvider,
    required this.playerProvider,
  });

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: configProvider),
        ChangeNotifierProvider.value(value: libraryProvider),
        ChangeNotifierProvider.value(value: catalogProvider),
        ChangeNotifierProvider.value(value: playerProvider),
      ],
      child: MaterialApp(
        title: 'Shrutivi',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.darkTheme,
        home: const MainShell(),
      ),
    );
  }
}
