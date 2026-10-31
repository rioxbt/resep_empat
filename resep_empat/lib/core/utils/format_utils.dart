/// Util format waktu dan durasi dalam bahasa Indonesia.
class FormatUtils {
  FormatUtils._();

  /// 180 -> "3 jam", 45 -> "45 mnt", 150 -> "2 jam 30 mnt".
  static String cookMinutes(int minutes) {
    if (minutes <= 0) return '-';
    final h = minutes ~/ 60;
    final m = minutes % 60;
    if (h == 0) return '$m mnt';
    if (m == 0) return h == 1 ? '1 jam' : '$h jam';
    return '$h jam $m mnt';
  }

  /// Stopwatch/timer: 45 menit -> "45:00", 1 jam 5 mnt -> "1:05:00".
  static String clock(Duration d) {
    final negative = d.isNegative;
    final total = d.inSeconds.abs();
    final h = total ~/ 3600;
    final m = (total % 3600) ~/ 60;
    final s = total % 60;
    final mm = m.toString().padLeft(2, '0');
    final ss = s.toString().padLeft(2, '0');
    final text = h > 0 ? '$h:$mm:$ss' : '$mm:$ss';
    return negative ? '-$text' : text;
  }

  /// Label porsi.
  static String servings(int n) => '$n porsi';
}
