/// Built-in coding platforms supported by CodeLog.
abstract final class BuiltInPlatforms {
  static const String customOption = 'Custom';

  static const List<String> presets = <String>[
    'LeetCode',
    'Codeforces',
    'HackerRank',
    'CodeChef',
    'GeeksforGeeks',
  ];

  static const List<String> allWithCustom = <String>[
    ...presets,
    customOption,
  ];

  static bool isBuiltIn(String platform) {
    final normalized = platform.trim().toLowerCase();
    return presets.any((p) => p.toLowerCase() == normalized);
  }
}
