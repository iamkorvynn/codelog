/// Problem difficulty levels supported by CodeLog.
enum Difficulty {
  easy(label: 'Easy', dbValue: 'easy', rank: 1),
  medium(label: 'Medium', dbValue: 'medium', rank: 2),
  hard(label: 'Hard', dbValue: 'hard', rank: 3);

  const Difficulty({
    required this.label,
    required this.dbValue,
    required this.rank,
  });

  final String label;
  final String dbValue;
  final int rank;

  static Difficulty fromString(String value) {
    final normalized = value.trim().toLowerCase();
    return switch (normalized) {
      'easy' => Difficulty.easy,
      'medium' => Difficulty.medium,
      'hard' => Difficulty.hard,
      _ => throw ArgumentError.value(value, 'value', 'Unknown difficulty'),
    };
  }
}
