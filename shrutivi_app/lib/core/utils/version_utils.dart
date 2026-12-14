/// Semantic version comparison and time formatting helpers.
class VersionUtils {
  VersionUtils._();

  /// Returns true if [remoteVersion] is strictly newer than [currentVersion].
  static bool isNewerVersion(String remoteVersion, String currentVersion) {
    final remoteParts = _parseParts(remoteVersion);
    final currentParts = _parseParts(currentVersion);
    final length = remoteParts.length > currentParts.length
        ? remoteParts.length
        : currentParts.length;

    for (var i = 0; i < length; i++) {
      final r = i < remoteParts.length ? remoteParts[i] : 0;
      final c = i < currentParts.length ? currentParts[i] : 0;
      if (r > c) return true;
      if (r < c) return false;
    }
    return false;
  }

  static List<int> _parseParts(String version) {
    final cleaned = version.trim().replaceFirst(RegExp(r'^v', caseSensitive: false), '');
    final base = cleaned.split('+').first.split('-').first;
    return base
        .split('.')
        .map((segment) => int.tryParse(segment.trim()) ?? 0)
        .toList();
  }

  /// Formats a [Duration] as `mm:ss` or `hh:mm:ss`.
  static String formatDuration(Duration duration) {
    if (duration.isNegative) return '00:00';
    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60).toString().padLeft(2, '0');
    final seconds = duration.inSeconds.remainder(60).toString().padLeft(2, '0');
    if (hours > 0) {
      return '$hours:$minutes:$seconds';
    }
    return '$minutes:$seconds';
  }
}
