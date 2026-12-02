import '../models/problem.dart';
import '../models/problem_filter.dart';
import '../utils/problem_query.dart';
import 'database_helper.dart';
import 'database_schema.dart';

/// SQLite repository for CRUD operations on solved problems.
class ProblemRepository {
  ProblemRepository(this._dbHelper);

  final DatabaseHelper _dbHelper;

  Future<Problem> insert(Problem problem) async {
    final db = await _dbHelper.database;
    final id = await db.insert(
      DatabaseSchema.problemsTable,
      problem.copyWith(clearId: true).toMap(),
    );
    return problem.copyWith(id: id);
  }

  Future<void> update(Problem problem) async {
    if (problem.id == null) {
      throw ArgumentError('Cannot update a problem without an id');
    }
    final db = await _dbHelper.database;
    await db.update(
      DatabaseSchema.problemsTable,
      problem.toMap(),
      where: 'id = ?',
      whereArgs: <Object?>[problem.id],
    );
  }

  Future<void> delete(int id) async {
    final db = await _dbHelper.database;
    await db.delete(
      DatabaseSchema.problemsTable,
      where: 'id = ?',
      whereArgs: <Object?>[id],
    );
  }

  Future<Problem?> getById(int id) async {
    final db = await _dbHelper.database;
    final rows = await db.query(
      DatabaseSchema.problemsTable,
      where: 'id = ?',
      whereArgs: <Object?>[id],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return Problem.fromMap(rows.first);
  }

  Future<List<Problem>> getAll() async {
    final db = await _dbHelper.database;
    final rows = await db.query(
      DatabaseSchema.problemsTable,
      orderBy: 'solved_at DESC, id DESC',
    );
    return rows.map(Problem.fromMap).toList();
  }

  Future<List<Problem>> query(ProblemFilter filter) async {
    final all = await getAll();
    return ProblemQuery.apply(all, filter);
  }

  Future<void> deleteAll() async {
    final db = await _dbHelper.database;
    await db.delete(DatabaseSchema.problemsTable);
  }
}
