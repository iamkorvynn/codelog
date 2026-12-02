import 'package:codelog/constants/languages.dart';
import 'package:codelog/constants/platforms.dart';
import 'package:codelog/constants/topics.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('BuiltInPlatforms', () {
    test('contains all 5 expected preset platforms plus Custom', () {
      expect(BuiltInPlatforms.presets, <String>[
        'LeetCode',
        'Codeforces',
        'HackerRank',
        'CodeChef',
        'GeeksforGeeks',
      ]);
      expect(BuiltInPlatforms.allWithCustom.last, 'Custom');
      expect(BuiltInPlatforms.allWithCustom.length, 6);
    });

    test('isBuiltIn matches case-insensitively and ignores whitespace', () {
      expect(BuiltInPlatforms.isBuiltIn('leetcode'), isTrue);
      expect(BuiltInPlatforms.isBuiltIn(' Codeforces '), isTrue);
      expect(BuiltInPlatforms.isBuiltIn('AtCoder'), isFalse);
      expect(BuiltInPlatforms.canonicalize(' leetcode '), 'LeetCode');
      expect(BuiltInPlatforms.canonicalize(' AtCoder '), 'AtCoder');
    });
  });

  group('BuiltInTopics', () {
    test('contains all 15 built-in DSA topics without duplicates', () {
      expect(BuiltInTopics.all.length, 15);
      expect(BuiltInTopics.all.toSet().length, 15);
      expect(BuiltInTopics.all, containsAll(<String>[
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
      ]));
    });

    test('isBuiltIn checks built-in topics cleanly', () {
      expect(BuiltInTopics.isBuiltIn('dynamic programming'), isTrue);
      expect(BuiltInTopics.isBuiltIn('Segment Tree'), isFalse);
      expect(BuiltInTopics.canonicalize(' two pointers '), 'Two Pointers');
      expect(BuiltInTopics.canonicalize(' Trie '), 'Trie');
    });
  });

  group('CommonLanguages', () {
    test('contains common languages and Custom option', () {
      expect(CommonLanguages.presets, contains('Dart'));
      expect(CommonLanguages.presets, contains('Python'));
      expect(CommonLanguages.presets, contains('C++'));
      expect(CommonLanguages.allWithCustom.last, 'Custom');
      expect(CommonLanguages.canonicalize(' python '), 'Python');
      expect(CommonLanguages.canonicalize('c++'), 'C++');
      expect(CommonLanguages.canonicalize('Zig'), 'Zig');
    });
  });
}
