import '../constants/topics.dart';
import '../models/custom_topic.dart';
import '../utils/text_normalizer.dart';
import 'database_helper.dart';
import 'database_schema.dart';

/// SQLite repository for user-defined custom coding topics.
class TopicRepository {
  TopicRepository(this._dbHelper);

  final DatabaseHelper _dbHelper;

  Future<List<CustomTopic>> getCustomTopics() async {
    final db = await _dbHelper.database;
    final rows = await db.query(
      DatabaseSchema.customTopicsTable,
      orderBy: 'name COLLATE NOCASE ASC',
    );
    return rows.map(CustomTopic.fromMap).toList();
  }

  /// Persists a custom topic if it is non-empty and not already built-in or stored.
  Future<CustomTopic?> addCustomTopic(
    String rawName, {
    DateTime? createdAt,
  }) async {
    final name = TextNormalizer.collapseWhitespace(rawName);
    if (name.isEmpty || BuiltInTopics.isBuiltIn(name)) {
      return null;
    }

    final db = await _dbHelper.database;
    final existing = await db.query(
      DatabaseSchema.customTopicsTable,
      where: 'LOWER(name) = LOWER(?)',
      whereArgs: <Object?>[name],
      limit: 1,
    );
    if (existing.isNotEmpty) {
      return CustomTopic.fromMap(existing.first);
    }

    final topic = CustomTopic(
      name: name,
      createdAt: createdAt ?? DateTime.now(),
    );
    final id = await db.insert(
      DatabaseSchema.customTopicsTable,
      topic.toMap(),
    );
    return CustomTopic(
      id: id,
      name: topic.name,
      createdAt: topic.createdAt,
    );
  }

  Future<void> deleteCustomTopic(int id) async {
    final db = await _dbHelper.database;
    await db.delete(
      DatabaseSchema.customTopicsTable,
      where: 'id = ?',
      whereArgs: <Object?>[id],
    );
  }

  Future<void> deleteAllCustomTopics() async {
    final db = await _dbHelper.database;
    await db.delete(DatabaseSchema.customTopicsTable);
  }
}
