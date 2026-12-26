import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';
import '../models/activity_card.dart';
import '../models/completion_log.dart';
import '../models/reward_item.dart';
import '../models/routine.dart';
import '../models/step_item.dart';
import 'seed_data.dart';

/// Offline-first SQLite database helper with normalized relational tables.
class DatabaseHelper {
  DatabaseHelper._internal();
  static final DatabaseHelper instance = DatabaseHelper._internal();

  static const String _dbName = 'autiroutine.db';
  static const int _dbVersion = 1;

  Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final fullPath = p.join(dbPath, _dbName);
    return openDatabase(
      fullPath,
      version: _dbVersion,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: (db, version) async {
        await _createSchema(db);
        await _seedInitialData(db);
      },
    );
  }

  Future<void> _createSchema(Database db) async {
    await db.execute('''
      CREATE TABLE routines (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        icon_key TEXT NOT NULL DEFAULT 'sun',
        color_key TEXT NOT NULL DEFAULT 'teal',
        sort_order INTEGER NOT NULL DEFAULT 0,
        description TEXT NOT NULL DEFAULT ''
      )
    ''');

    await db.execute('''
      CREATE TABLE activity_cards (
        id TEXT PRIMARY KEY,
        routine_id TEXT NOT NULL,
        title TEXT NOT NULL,
        icon_id TEXT NOT NULL DEFAULT 'wake',
        color_key TEXT NOT NULL DEFAULT 'teal',
        duration_minutes INTEGER NOT NULL DEFAULT 5,
        stars INTEGER NOT NULL DEFAULT 1,
        sort_order INTEGER NOT NULL DEFAULT 0,
        time_label TEXT NOT NULL DEFAULT '',
        note TEXT NOT NULL DEFAULT '',
        is_completed INTEGER NOT NULL DEFAULT 0,
        FOREIGN KEY (routine_id) REFERENCES routines(id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE step_items (
        id TEXT PRIMARY KEY,
        card_id TEXT NOT NULL,
        text TEXT NOT NULL,
        sort_order INTEGER NOT NULL DEFAULT 0,
        is_done INTEGER NOT NULL DEFAULT 0,
        FOREIGN KEY (card_id) REFERENCES activity_cards(id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE rewards (
        id TEXT PRIMARY KEY,
        title TEXT NOT NULL,
        emoji TEXT NOT NULL DEFAULT '⭐',
        cost INTEGER NOT NULL DEFAULT 10,
        description TEXT NOT NULL DEFAULT '',
        redeemed_count INTEGER NOT NULL DEFAULT 0
      )
    ''');

    await db.execute('''
      CREATE TABLE completion_logs (
        id TEXT PRIMARY KEY,
        card_title TEXT NOT NULL,
        routine_name TEXT NOT NULL DEFAULT '',
        icon_id TEXT NOT NULL DEFAULT 'star',
        color_key TEXT NOT NULL DEFAULT 'teal',
        stars_earned INTEGER NOT NULL DEFAULT 1,
        date_iso TEXT NOT NULL,
        time_label TEXT NOT NULL DEFAULT ''
      )
    ''');

    await db.execute('CREATE INDEX idx_cards_routine ON activity_cards(routine_id, sort_order)');
    await db.execute('CREATE INDEX idx_steps_card ON step_items(card_id, sort_order)');
    await db.execute('CREATE INDEX idx_logs_date ON completion_logs(date_iso)');
  }

  Future<void> _seedInitialData(Database db) async {
    final batch = db.batch();
    for (final routine in SeedData.defaultRoutines()) {
      batch.insert('routines', routine.toMap());
      for (final card in routine.cards) {
        batch.insert('activity_cards', card.toMap());
        for (final step in card.steps) {
          batch.insert('step_items', step.toMap());
        }
      }
    }
    for (final reward in SeedData.defaultRewards()) {
      batch.insert('rewards', reward.toMap());
    }
    await batch.commit(noResult: true);
  }

  // ---------------------------------------------------------------------------
  // Routines CRUD
  // ---------------------------------------------------------------------------
  Future<List<Routine>> getAllRoutinesWithChildren() async {
    final db = await database;
    final routineRows = await db.query('routines', orderBy: 'sort_order ASC');
    final cardRows = await db.query('activity_cards', orderBy: 'sort_order ASC');
    final stepRows = await db.query('step_items', orderBy: 'sort_order ASC');

    final stepsByCard = <String, List<StepItem>>{};
    for (final row in stepRows) {
      final step = StepItem.fromMap(row);
      stepsByCard.putIfAbsent(step.cardId, () => []).add(step);
    }

    final cardsByRoutine = <String, List<ActivityCard>>{};
    for (final row in cardRows) {
      final cardId = row['id'] as String;
      final card = ActivityCard.fromMap(
        row,
        steps: stepsByCard[cardId] ?? const [],
      );
      cardsByRoutine.putIfAbsent(card.routineId, () => []).add(card);
    }

    return routineRows.map((row) {
      final routineId = row['id'] as String;
      return Routine.fromMap(
        row,
        cards: cardsByRoutine[routineId] ?? const [],
      );
    }).toList();
  }

  Future<void> upsertRoutine(Routine routine) async {
    final db = await database;
    await db.insert(
      'routines',
      routine.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> deleteRoutine(String routineId) async {
    final db = await database;
    await db.delete('routines', where: 'id = ?', whereArgs: [routineId]);
  }

  // ---------------------------------------------------------------------------
  // Activity Cards & Steps CRUD
  // ---------------------------------------------------------------------------
  Future<void> saveCardWithSteps(ActivityCard card) async {
    final db = await database;
    await db.transaction((txn) async {
      await txn.insert(
        'activity_cards',
        card.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
      await txn.delete('step_items', where: 'card_id = ?', whereArgs: [card.id]);
      for (var i = 0; i < card.steps.length; i++) {
        final step = card.steps[i].copyWith(cardId: card.id, sortOrder: i);
        await txn.insert('step_items', step.toMap());
      }
    });
  }

  Future<void> deleteCard(String cardId) async {
    final db = await database;
    await db.delete('activity_cards', where: 'id = ?', whereArgs: [cardId]);
  }

  Future<void> reorderCards(List<ActivityCard> orderedCards) async {
    final db = await database;
    final batch = db.batch();
    for (var i = 0; i < orderedCards.length; i++) {
      batch.update(
        'activity_cards',
        {'sort_order': i},
        where: 'id = ?',
        whereArgs: [orderedCards[i].id],
      );
    }
    await batch.commit(noResult: true);
  }

  Future<void> setStepDone(String stepId, bool isDone) async {
    final db = await database;
    await db.update(
      'step_items',
      {'is_done': isDone ? 1 : 0},
      where: 'id = ?',
      whereArgs: [stepId],
    );
  }

  Future<void> setCardCompleted(String cardId, bool isCompleted, {bool markSteps = false}) async {
    final db = await database;
    await db.transaction((txn) async {
      await txn.update(
        'activity_cards',
        {'is_completed': isCompleted ? 1 : 0},
        where: 'id = ?',
        whereArgs: [cardId],
      );
      if (markSteps) {
        await txn.update(
          'step_items',
          {'is_done': isCompleted ? 1 : 0},
          where: 'card_id = ?',
          whereArgs: [cardId],
        );
      }
    });
  }

  Future<void> resetRoutineProgress(String routineId) async {
    final db = await database;
    await db.transaction((txn) async {
      final cards = await txn.query(
        'activity_cards',
        columns: ['id'],
        where: 'routine_id = ?',
        whereArgs: [routineId],
      );
      await txn.update(
        'activity_cards',
        {'is_completed': 0},
        where: 'routine_id = ?',
        whereArgs: [routineId],
      );
      for (final row in cards) {
        await txn.update(
          'step_items',
          {'is_done': 0},
          where: 'card_id = ?',
          whereArgs: [row['id']],
        );
      }
    });
  }

  // ---------------------------------------------------------------------------
  // Rewards CRUD
  // ---------------------------------------------------------------------------
  Future<List<RewardItem>> getAllRewards() async {
    final db = await database;
    final rows = await db.query('rewards', orderBy: 'cost ASC');
    return rows.map(RewardItem.fromMap).toList();
  }

  Future<void> upsertReward(RewardItem reward) async {
    final db = await database;
    await db.insert(
      'rewards',
      reward.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> deleteReward(String rewardId) async {
    final db = await database;
    await db.delete('rewards', where: 'id = ?', whereArgs: [rewardId]);
  }

  // ---------------------------------------------------------------------------
  // Completion Logs
  // ---------------------------------------------------------------------------
  Future<List<CompletionLog>> getRecentLogs({int limit = 50}) async {
    final db = await database;
    final rows = await db.query(
      'completion_logs',
      orderBy: 'rowid DESC',
      limit: limit,
    );
    return rows.map(CompletionLog.fromMap).toList();
  }

  Future<void> insertLog(CompletionLog log) async {
    final db = await database;
    await db.insert(
      'completion_logs',
      log.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> deleteLatestLogForTitle(String cardTitle) async {
    final db = await database;
    final rows = await db.query(
      'completion_logs',
      columns: ['id'],
      where: 'card_title = ?',
      whereArgs: [cardTitle],
      orderBy: 'rowid DESC',
      limit: 1,
    );
    if (rows.isNotEmpty) {
      await db.delete('completion_logs', where: 'id = ?', whereArgs: [rows.first['id']]);
    }
  }

  // ---------------------------------------------------------------------------
  // Factory Reset
  // ---------------------------------------------------------------------------
  Future<void> resetAllToDefaults() async {
    final db = await database;
    await db.transaction((txn) async {
      await txn.delete('step_items');
      await txn.delete('activity_cards');
      await txn.delete('routines');
      await txn.delete('rewards');
      await txn.delete('completion_logs');
    });
    await _seedInitialData(db);
  }
}
