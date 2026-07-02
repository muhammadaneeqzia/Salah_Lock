abstract final class PrayerCountdownFormatter {
  static String format(Duration duration) {
    final totalSeconds = duration.inSeconds.clamp(0, 86400 * 2);
    final hours = totalSeconds ~/ 3600;
    final minutes = (totalSeconds % 3600) ~/ 60;
    final seconds = totalSeconds % 60;

    if (hours > 0) {
      return '${_two(hours)}h ${_two(minutes)}m ${_two(seconds)}s';
    }
    if (minutes > 0) {
      return '${_two(minutes)}m ${_two(seconds)}s';
    }
    return '${_two(seconds)}s';
  }

  static String untilLabel({
    required Duration remaining,
    required String nextPrayerName,
  }) {
    return '${format(remaining)} until $nextPrayerName';
  }

  static String _two(int value) => value.toString().padLeft(2, '0');
}
