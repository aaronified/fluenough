/// How often the start worked out what it keeps for Today and the queues
/// (wiki Plan-Refactor, batch 2): the session queues built, the times
/// Today's numbers were worked out, and the times a kept value was dropped,
/// each with what had changed. The start's marks write them to the app log
/// at the first ready frame and ten seconds in, so that a phone's log says
/// which notification made Today work its numbers out again.
///
/// Counting only: nothing here decides what is kept.
class QueueCounts {
  /// Session queues built, a queue kept and handed out again not counted.
  int sessions = 0;

  /// Times Today's numbers were worked out, by why: `first`, or the parts of
  /// their stamp that had changed (such as `settings`, `structure+clock`),
  /// or `idle value pending` when the last ones could not be kept.
  final Map<String, int> todayWorked = <String, int>{};

  /// Times what is kept about a language (its queues, its dot) was dropped,
  /// by the parts of the stamp that had changed.
  final Map<String, int> keptDropped = <String, int>{};

  /// Notifications that made every kept value stale, by their cause.
  final Map<String, int> structural = <String, int>{};

  void countToday(String why) => _add(todayWorked, why);

  void countDropped(String why) => _add(keptDropped, why);

  void countStructural(String cause) => _add(structural, cause);

  static void _add(Map<String, int> counts, String key) =>
      counts[key] = (counts[key] ?? 0) + 1;

  static String _told(Map<String, int> counts) => counts.isEmpty
      ? 'none'
      : <String>[for (final e in counts.entries) '${e.key} x${e.value}']
            .join('; ');

  static int _sum(Map<String, int> counts) =>
      counts.values.fold<int>(0, (sum, n) => sum + n);

  /// The counts so far, for one line of the app log.
  Map<String, Object?> toCounts() => <String, Object?>{
    'sessions': sessions,
    'today': _sum(todayWorked),
    'today why': _told(todayWorked),
    'kept dropped': _sum(keptDropped),
    'dropped why': _told(keptDropped),
    'structural': _told(structural),
  };
}
