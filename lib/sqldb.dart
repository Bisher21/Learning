import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class SqlDb {
  static Database? _db;

  Future<Database?> get db async {
    if (_db == null) {
      _db = await intialDb();
      return _db;
    } else {
      return _db;
    }
  }

  intialDb() async {
    String databasepath = await getDatabasesPath();
    String path = join(databasepath, 'bisher.db');
    Database mydb = await openDatabase(path, onCreate: _onCreate, version: 1);
    return mydb;
  }

  _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE "teachers" (
        "id" INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
        "username" TEXT NOT NULL,
        "password" TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE "students" (
        "id" INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT, 
        "username" TEXT NOT NULL,
        "password" TEXT NOT NULL 
      )
    ''');

    await db.execute('''
      CREATE TABLE "units" (
        "u_id" INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
        "unit" TEXT NOT NULL 
      )
    ''');

    await db.execute('''
      CREATE TABLE "questions" (
        "id" INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT, 
        "question_text" TEXT NOT NULL,
        "Q_unit" INTEGER NOT NULL,
        "type" TEXT NOT NULL DEFAULT 'multiple',
        "correct_answer" TEXT,
        FOREIGN KEY ("Q_unit") REFERENCES 'units'("u_id") 
      )
    ''');

    await db.execute('''
      CREATE TABLE "choices" (
        "id" INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT, 
        "choices_text" TEXT NOT NULL,
        "is_correct" INTEGER DEFAULT 0,
        "Q_id" INTEGER NOT NULL,
        "Q_unit" INTEGER NOT NULL,
        FOREIGN KEY ("Q_id") REFERENCES 'questions'("id") 
      )
    ''');

    await db.execute('''
      CREATE TABLE "matching_pairs" (
        "id" INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
        "question_id" INTEGER NOT NULL,
        "left_item" TEXT NOT NULL,
        "right_item" TEXT NOT NULL,
        FOREIGN KEY("question_id") REFERENCES questions(id)
      )
    ''');

    await db.execute('''
      CREATE TABLE "scores" (
        "id" INTEGER PRIMARY KEY AUTOINCREMENT,
        "student_email" TEXT NOT NULL,
        "unit_id" INTEGER NOT NULL,
        "score" INTEGER NOT NULL
      )
    ''');

    await db.execute('''
  CREATE TABLE "grammars" (
    "id" INTEGER PRIMARY KEY AUTOINCREMENT,
    "unit_id" INTEGER NOT NULL,
    "title" TEXT NOT NULL,
    "content" TEXT NOT NULL,
    "image_path" TEXT,
    FOREIGN KEY("unit_id") REFERENCES units(u_id)
  )
''');

    print("onCreate =====================================");
  }

  Future<List<Map>> readData(String sql, List<dynamic> arguments) async {
    Database? mydb = await db;
    return await mydb!.rawQuery(sql, arguments);
  }

  Future<void> mydeleteDatabase() async {
    String databasepath = await getDatabasesPath();
    String path = join(databasepath, 'bisher.db');
    await deleteDatabase(path);
    _db = null;
    print("Database deleted completely.");
  }

  Future<int> addUnit(String unitName) async {
    Database? dbClient = await db;
    return await dbClient!.insert('units', {'unit': unitName});
  }

  Future<List<Map<String, dynamic>>> getAllUnits() async {
    Database? dbClient = await db;
    return await dbClient!.query('units', orderBy: 'u_id ASC');
  }

  

  Future<int> deleteUnit(int id) async {
    Database? dbClient = await db;
    return await dbClient!.delete('units', where: 'u_id = ?', whereArgs: [id]);
  }

  // Future<int> deleteAllUnits() async {
  //   Database? dbClient = await db;
  //   return await dbClient!.delete('units');
  // }

  Future<void> addQuestionAndOptions(
    String questionText,
    int unitId,
    List<String> options,
    int correctIndex, {
    String type = 'multiple',
  }) async {
    Database? db = await this.db;

    int questionId = await db!.insert('questions', {
      'question_text': questionText,
      'Q_unit': unitId,
      'type': type,
      'correct_answer': null,
    });

    for (int i = 0; i < options.length; i++) {
      await db.insert('choices', {
        'choices_text': options[i],
        'Q_id': questionId,
        'is_correct': i == correctIndex ? 1 : 0,
        'Q_unit': unitId,
      });
    }
  }

  Future<void> addShortAnswerQuestion(
    String questionText,
    int unitId,
    String correctAnswer,
  ) async {
    Database? db = await this.db;
    await db!.insert('questions', {
      'question_text': questionText,
      'Q_unit': unitId,
      'type': 'short',
      'correct_answer': correctAnswer,
    });
  }

  Future<void> addMatchingQuestion(
    String questionText,
    int unitId,
    List<Map<String, String>> pairs,
  ) async {
    Database? db = await this.db;

    int questionId = await db!.insert('questions', {
      'question_text': questionText,
      'Q_unit': unitId,
      'type': 'matching',
      'correct_answer': null,
    });

    for (var pair in pairs) {
      await db.insert('matching_pairs', {
        'question_id': questionId,
        'left_item': pair['left']!,
        'right_item': pair['right']!,
      });
    }
  }

  Future<void> deleteAllQuestions() async {
    Database? dbClient = await db;
    await dbClient!.delete('questions');
  }

  Future<void> saveStudentScore(String email, int unitId, int score) async {
    Database? dbClient = await db;
    await dbClient!.insert('scores', {
      'student_email': email,
      'unit_id': unitId,
      'score': score,
    });
  }

  Future<List<Map<String, dynamic>>> getAllScores() async {
    Database? dbClient = await db;
    return await dbClient!.rawQuery('''
    SELECT s.id, s.student_email, s.score, u.unit 
    FROM scores s
    JOIN units u ON s.unit_id = u.u_id
  ''');
  }

  Future<int> addGrammar(
    int unitId,
    String title,
    String content,
    String? imagePath,
  ) async {
    Database? dbClient = await db;
    return await dbClient!.insert('grammars', {
      'unit_id': unitId,
      'title': title,
      'content': content,
      'image_path': imagePath,
    });
  }

  

  Future<List<Map<String, dynamic>>> getAllGrammars() async {
    Database? dbClient = await db;
    return await dbClient!.query('grammars');
  }

  Future<int> deleteGrammar(int id) async {
    Database? dbClient = await db;
    return await dbClient!.delete('grammars', where: 'id = ?', whereArgs: [id]);
  }

  Future<int> deleteData(String sql, List<dynamic> arguments) async {
    Database? mydb = await db;
    return await mydb!.rawDelete(sql, arguments);
  }

  Future<int> updateData(String sql, List<dynamic> arguments) async {
    var database = await this.db;
    if (database == null) {
      throw Exception('Database not initialized');
    }
    int count = await database.rawUpdate(sql, arguments);
    return count;
  }

  Future<int> getStudentScore(String studentEmail, int unitId) async {
    Database? dbClient = await db;
    var result = await dbClient!.rawQuery(
      'SELECT score FROM scores WHERE student_email = ? AND unit_id = ? ORDER BY id DESC LIMIT 1',
      [studentEmail, unitId],
    );
    return result.isNotEmpty ? result.first['score'] as int : 0;
  }


  Future<int> getUnitQuestionCount(int unitId) async {
    Database? dbClient = await db;
    var result = await dbClient!.rawQuery(
      'SELECT COUNT(*) as count FROM questions WHERE Q_unit = ?',
      [unitId],
    );
    return result.first['count'] as int;
  }
}
