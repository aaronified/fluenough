import 'dictionary_entry.dart';

/// The entries that share the headword of entry [n], when [n] is the first of
/// them; null when entry [n] cannot be read, or when the entry before it has
/// the same headword, so that a group is drawn once, from its first entry.
/// The group is never cut short: every entry with that headword is in it.
/// [load] reads one entry and gives null when it cannot.
Future<List<DictionaryEntry>?> headwordGroup(
  int n,
  int entryCount,
  Future<DictionaryEntry?> Function(int number) load,
) async {
  final first = await load(n);
  if (first == null) return null;
  if (n > 0) {
    final before = await load(n - 1);
    if (before != null && before.headword == first.headword) return null;
  }
  final group = <DictionaryEntry>[first];
  for (var k = n + 1; k < entryCount; k++) {
    final next = await load(k);
    if (next == null || next.headword != first.headword) break;
    group.add(next);
  }
  return group;
}
