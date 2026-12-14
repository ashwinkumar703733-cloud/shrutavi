# Shrutivi — Feel Every Frequency

Complete Flutter Android audio streaming application built with a **Dual-Engine Remote-Controlled Architecture**.

## Architecture

- `lib/core/theme/` — Deep Obsidian (`#0B0B13`), Electric Violet (`#8B5CF6`), Soft Lavender (`#C084FC`), and 75% opacity Dark Slate Glass (`#181826`).
- `lib/core/providers/` — `ConfigProvider`, `CatalogProvider`, `LibraryProvider`, `PlayerProvider`.
- `lib/models/` — `ShrutiviTrack` (`sourceType`: `music`, `podcast`, `radio`, `lofi`), `RemoteConfigModel`, `UserPlaylist`, `PodcastShow`.
- `lib/services/`
  - `MusicEngineService` (**Part 1**): `youtube_explode_dart` + Piped/Invidious fallback (`sourceType: "music"`), toggled via `enable_music_engine`.
  - `RadioService` (**Part 2 Safe Core**): Open-source Radio Browser API (`bycountry/india`).
  - `PodcastService` (**Part 2 Safe Core**): iTunes Search API + `xml` RSS feed parser.
  - `LofiService` (**Part 2 Safe Core**): Built-in royalty-free Lo-Fi, Chill & Devotional streams.
  - `LocalStorageService`: Local-first Hive persistence with Data Protection filtering and `.json` Backup & Restore.
  - `ShrutiviAudioHandler`: Background playback via `just_audio` + `audio_service` + `audio_session`.
  - `WhatsAppShareService`: Auto-formatted WhatsApp share messages for tracks, podcasts, live FM, and app invites.
- `lib/screens/` & `lib/widgets/` — Home, Explore & Search, Live Radio, Your Library, Full-Screen Now Playing, Floating Mini-Player, Glass Bottom Nav, Sleep Timer, Equalizer, Lyrics/Notes, AdBannerWidget, and APK Auto-Updater popup.

## Remote Control (`config.json`)

Update `AppConstants.remoteConfigUrl` in `lib/core/constants/app_constants.dart` with your GitHub Raw `config.json` URL:

```json
{
  "enable_music_engine": true,
  "show_ads": false,
  "latest_version": "1.0.0",
  "apk_download_url": "https://shrutivi.netlify.app",
  "announcement_text": ""
}
```

## Cloud Build & Test (GitHub Actions — Recommended)

1. Push `d:\shrutivi` (or `d:\shrutivi\shrutivi_app`) to a GitHub repository.
2. Open the **Actions** tab → **Build & Test Shrutivi APK**.
3. GitHub automatically scaffolds the Android Gradle wrapper, runs `flutter pub get`, `flutter analyze`, `flutter test`, and builds `app-release.apk`.
4. Download `shrutivi-release-apk` from the workflow **Artifacts** (or push a `v1.0.0` tag to auto-create a GitHub Release with the APK attached).

## Local Build & Run Commands

```bash
cd d:\shrutivi\shrutivi_app
flutter create . --org com.shrutivi --project-name shrutivi --platforms=android
flutter pub get
flutter test
flutter run
flutter build apk --release
```
