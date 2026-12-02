/// Built-in 15 DSA topics tracked by CodeLog.
abstract final class BuiltInTopics {
  static const List<String> all = <String>[
    'Arrays',
    'Strings',
    'Dynamic Programming',
    'Graphs',
    'Trees',
    'Hashing',
    'Two Pointers',
    'Sliding Window',
    'Greedy',
    'Binary Search',
    'Stacks & Queues',
    'Linked Lists',
    'Recursion',
    'Math',
    'Bit Manipulation',
  ];

  static bool isBuiltIn(String topic) {
    final normalized = topic.trim().toLowerCase();
    return all.any((t) => t.toLowerCase() == normalized);
  }

  static String canonicalize(String topic) {
    final normalized = topic.trim().toLowerCase();
    for (final preset in all) {
      if (preset.toLowerCase() == normalized) return preset;
    }
    return topic.trim();
  }
}
