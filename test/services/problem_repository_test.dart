import 'package:codelog/models/difficulty.dart';
import 'package:codelog/models/problem.dart';
import 'package:codelog/models/problem_filter.dart';
import 'package:codelog/services/database_helper.dart';
import 'package:codelog/services/problem_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  sqfliteFfiInit();

  group('ProblemRepository CRUD', () {
    late DatabaseHelper dbHelper;
    late ProblemRepository repo;

    setUp(() {
      dbHelper = DatabaseHelper(
        databaseFactory: databaseFactoryFfi,
        databasePath: inMemoryDatabasePath,
      );
      repo = ProblemRepository(dbHelper);
    });

    tearDown(() async {
      await dbHelper.close();
    });

    test('starts empty with zero problems', () async {
      expect(await repo.getAll(), isEmpty);
      expect(await repo.getById(1), isNull);
    });

    test('inserts and retrieves a problem by id', () async {
      final solvedAt = DateTime(2026, 12, 2, 11, 30);
      final inserted = await repo.insert(
        Problem(
          title: 'Valid Parentheses',
          platform: 'LeetCode',
          topic: 'Stacks & Queues',
          difficulty: Difficulty.easy,
          language: 'Python',
          timeMinutes: 15,
          solvedAt: solvedAt,
          notes: 'Push opening brackets, pop on close.',
        ),
      );

      expect(inserted.id, isNotNull);
      final fetched = await repo.getById(inserted.id!);
      expect(fetched, equals(inserted));
    });

    test('updates an existing problem and throws if id is null', () async {
      final inserted = await repo.insert(
        Problem(
          title: 'Coin Change',
          platform: 'LeetCode',
          topic: 'Dynamic Programming',
          difficulty: Difficulty.medium,
          language: 'C++',
          timeMinutes: 35,
          solvedAt: DateTime(2026, 12, 2, 10, 0),
        ),
      );

      final modified = inserted.copyWith(
        difficulty: Difficulty.hard,
        timeMinutes: 50,
        notes: '1D bottom-up DP',
      );
      await repo.update(modified);

      final fetched = await repo.getById(inserted.id!);
      expect(fetched, equals(modified));

      await expectLater(
        repo.update(modified.copyWith(clearId: true)),
        throwsArgumentError,
      );
    });

    test('deletes a problem by id', () async {
      final p1 = await repo.insert(
        Problem(
          title: 'P1',
          platform: 'LeetCode',
          topic: 'Arrays',
          difficulty: Difficulty.easy,
          language: 'Dart',
          timeMinutes: 10,
          solvedAt: DateTime(2026, 12, 1),
        ),
      );
      final p2 = await repo.insert(
        Problem(
          title: 'P2',
          platform: 'Codeforces',
          topic: 'Math',
          difficulty: Difficulty.medium,
          language: 'C++',
          timeMinutes: 20,
          solvedAt: DateTime(2026, 12, 2),
        ),
      );

      await repo.delete(p1.id!);
      expect(await repo.getById(p1.id!), isNull);
      final all = await repo.getAll();
      expect(all.length, 1);
      expect(all.first.id, p2.id);
    });

    test('query searches, filters, and sorts persisted problems', () async {
      await repo.insert(
        Problem(
          title: 'Two Sum',
          platform: 'LeetCode',
          topic: 'Hashing',
          difficulty: Difficulty.easy,
          language: 'Python',
          timeMinutes: 15,
          solvedAt: DateTime(2026, 12, 1, 9, 0),
        ),
      );
      await repo.insert(
        Problem(
          title: 'Three Sum',
          platform: 'LeetCode',
          topic: 'Two Pointers',
          difficulty: Difficulty.medium,
          language: 'Python',
          timeMinutes: 30,
          solvedAt: DateTime(2026, 12, 2, 9, 0),
        ),
      );
      await repo.insert(
        Problem(
          title: 'Watermelon',
          platform: 'Codeforces',
          topic: 'Math',
          difficulty: Difficulty.easy,
          language: 'C++',
          timeMinutes: 0,
          solvedAt: DateTime(2026, 12, 2, 12, 0),
        ),
      );

      final search = await repo.query(const ProblemFilter(searchQuery: 'sum'));
      expect(search.length, 2);

      final filtered = await repo.query(
        const ProblemFilter(
          platform: 'LeetCode',
          language: 'Python',
          difficulty: Difficulty.medium,
        ),
      );
      expect(filtered.map((p) => p.title), <String>['Three Sum']);

      final sorted = await repo.query(
        const ProblemFilter(sortBy: ProblemSortBy.timeAsc),
      );
      expect(
        sorted.map((p) => p.title),
        <String>['Two Sum', 'Three Sum', 'Watermelon'],
      );
    });

    test('deleteAll wipes every stored problem', () async {
      await repo.insert(
        Problem(
          title: 'Binary Search',
          platform: 'LeetCode',
          topic: 'Binary Search',
          difficulty: Difficulty.easy,
          language: 'Dart',
          timeMinutes: 10,
          solvedAt: DateTime(2026, 12, 2),
        ),
      );

      expect(await repo.getAll(), isNotEmpty);
      await repo.deleteAll();
      expect(await repo.getAll(), isEmpty);
    });
  });
}
