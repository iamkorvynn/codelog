import 'package:material_ui/material_ui.dart';

import 'codelog_colors.dart';

/// Resolves semantic colors for coding platforms and difficulties.
abstract final class SemanticColors {
  static Color forDifficultyName(String difficultyName) {
    return switch (difficultyName.trim().toLowerCase()) {
      'easy' => CodeLogColors.easy,
      'medium' => CodeLogColors.medium,
      'hard' => CodeLogColors.hard,
      _ => CodeLogColors.textSecondary,
    };
  }

  static Color forPlatformName(String platformName) {
    return switch (platformName.trim().toLowerCase()) {
      'leetcode' => const Color(0xFFFFA116),
      'codeforces' => const Color(0xFF60A5FA),
      'hackerrank' => const Color(0xFF2EC866),
      'codechef' => const Color(0xFFD97706),
      'geeksforgeeks' => const Color(0xFF2F8D46),
      _ => CodeLogColors.accent,
    };
  }

  static Color subtleTint(Color base, {double alpha = 0.16}) {
    return base.withValues(alpha: alpha);
  }
}
