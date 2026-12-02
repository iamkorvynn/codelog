/// Suggested programming languages for quick selection when logging a problem.
abstract final class CommonLanguages {
  static const String customOption = 'Custom';

  static const List<String> presets = <String>[
    'Python',
    'C++',
    'Java',
    'JavaScript',
    'TypeScript',
    'Dart',
    'Go',
    'Rust',
    'Kotlin',
    'Swift',
    'C#',
    'C',
  ];

  static const List<String> allWithCustom = <String>[
    ...presets,
    customOption,
  ];
}
