import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import '../core/constants/app_constants.dart';
import '../models/media_item_model.dart';

/// Builds auto-formatted viral WhatsApp share messages for tracks, podcasts,
/// live FM stations, and Shrutivi app invites, then opens WhatsApp directly
/// (with graceful fallback to `wa.me` or the system share sheet).
class WhatsAppShareService {
  WhatsAppShareService._();

  static String buildTrackShareMessage(
    ShrutiviTrack track, {
    String? appDownloadUrl,
  }) {
    final downloadUrl = (appDownloadUrl != null && appDownloadUrl.trim().isNotEmpty)
        ? appDownloadUrl.trim()
        : AppConstants.fallbackApkUrl;

    final String emoji;
    final String verb;
    switch (track.sourceType) {
      case 'podcast':
        emoji = '🎙️';
        verb = 'Listening to this podcast on Shrutivi';
        break;
      case 'radio':
        emoji = '📻';
        verb = 'Tuned into Live FM on Shrutivi';
        break;
      case 'lofi':
        emoji = '🎧';
        verb = 'Vibing to Lo-Fi frequencies on Shrutivi';
        break;
      case 'music':
      default:
        emoji = '🎵';
        verb = 'Listening on Shrutivi';
        break;
    }

    return '$emoji $verb:\n'
        '*${track.title}* — ${track.artist}\n\n'
        '✨ Free Music, Hindi Podcasts & Live FM Radio (No Ads Wall, 100% Free):\n'
        '📲 Download Shrutivi: $downloadUrl';
  }

  static String buildAppInviteMessage({String? appDownloadUrl}) {
    final downloadUrl = (appDownloadUrl != null && appDownloadUrl.trim().isNotEmpty)
        ? appDownloadUrl.trim()
        : AppConstants.fallbackApkUrl;

    return '🎧 *Shrutivi — Feel Every Frequency*\n\n'
        'Stream trending Music, Top Hindi Podcasts, Chill Lo-Fi & Live Indian FM Radio 100% FREE with background playback!\n\n'
        '📲 Download Shrutivi App now:\n'
        '$downloadUrl';
  }

  static Future<void> shareTrackOnWhatsApp(
    ShrutiviTrack track, {
    String? appDownloadUrl,
  }) async {
    final message = buildTrackShareMessage(
      track,
      appDownloadUrl: appDownloadUrl,
    );
    await shareTextOnWhatsApp(message, subject: '${track.title} — Shrutivi');
  }

  static Future<void> shareAppInviteOnWhatsApp({String? appDownloadUrl}) async {
    final message = buildAppInviteMessage(appDownloadUrl: appDownloadUrl);
    await shareTextOnWhatsApp(message, subject: 'Shrutivi — Feel Every Frequency');
  }

  /// Opens WhatsApp directly with pre-filled [message]. Falls back to `wa.me`
  /// in browser and then to the native share sheet if WhatsApp isn't installed.
  static Future<void> shareTextOnWhatsApp(
    String message, {
    String? subject,
  }) async {
    final encoded = Uri.encodeComponent(message);
    final whatsappScheme = Uri.parse('whatsapp://send?text=$encoded');

    try {
      if (await canLaunchUrl(whatsappScheme)) {
        final launched = await launchUrl(
          whatsappScheme,
          mode: LaunchMode.externalApplication,
        );
        if (launched) return;
      }
    } catch (_) {}

    final waWebUrl = Uri.parse('https://wa.me/?text=$encoded');
    try {
      if (await canLaunchUrl(waWebUrl)) {
        final launched = await launchUrl(
          waWebUrl,
          mode: LaunchMode.externalApplication,
        );
        if (launched) return;
      }
    } catch (_) {}

    await Share.share(message, subject: subject);
  }
}
