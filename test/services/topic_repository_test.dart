import 'package:codelog/services/database_helper.dart';
import 'package:codelog/services/topic_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  sqfliteFfiInit();

  group('TopicRepository', () {
    late DatabaseHelper dbHelper;
    late TopicRepository repo;

    setUp(() {
      dbHelper = DatabaseHelper(
        databaseFactory: databaseFactoryFfi,
        databasePath: inMemoryDatabasePath,
      );
      repo = TopicRepository(dbHelper);
    });

    tearDown(() async {
      await dbHelper.close();
    });

    test('starts with zero custom topics', () async {
      expect(await repo.getCustomTopics(), isEmpty);
    });

    test('ignores blank names and built-in topic duplicates', () async {
      expect(await repo.addCustomTopic('   '), isNull);
      expect(await repo.addCustomTopic('arrays'), isNull);
      expect(await repo.addCustomTopic('Dynamic Programming'), isNull);
      expect(await repo.getCustomTopics(), isEmpty);
    });

    test('adds custom topics and deduplicates case-insensitively', () async {
      final created = await repo.addCustomTopic('  Segment   Tree ');
      expect(created, isNotNull);
      expect(created!.name, 'Segment Tree');

      final duplicate = await repo.addCustomTopic('segment tree');
      expect(duplicate?.id, created.id);

      final all = await repo.getCustomTopics();
      expect(all.length, 1);
      expect(all.first.name, 'Segment Tree');
    });

    test('deletes single and all custom topics', () async {
      final t1 = await repo.addCustomTopic('Trie');
      await repo.addCustomTopic('Union Find');

      await repo.deleteCustomTopic(t1!.id!);
      var remaining = await repo.getCustomTopics();
      expect(remaining.map((t) => t.name), <String>['Union Find']);

      await repo.deleteAllCustomTopics();
      remaining = await repo.getCustomTopics();
      expect(remaining, isEmpty);
    });
  });
}
