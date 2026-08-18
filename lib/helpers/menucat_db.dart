import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:intl/intl.dart';  // for date
import 'package:my_app/helpers/database.dart';
import 'package:uuid/uuid.dart';
import 'dart:math'; 

class MenuCatDb {
  // static Future<Database> _db() async {
  //   final path = join(await getDatabasesPath(), 'pos.db');
  //   final db = await openDatabase(
  //   path,
  //   version: 1,
  // );

  //   await db.execute('''
  //       CREATE TABLE IF NOT EXISTS menu_categories (
  //         id INTEGER PRIMARY KEY AUTOINCREMENT,
  //         name TEXT,
  //         slug TEXT,
  //         created_at TEXT,
  //         updated_at TEXT,
  //         is_hidden INTEGER,
  //         is_deleted INTEGER,
  //         is_sync INTEGER NOT NULL DEFAULT 0
  //       )
  //     ''');
  //     return db;
  // }

  static Future<List<Map<String, dynamic>>> getCategories() async {
    final db = await AndroidDatabase.getDatabase();
     return db.query('menu_categories', where: 'is_deleted = ?',whereArgs: [0], orderBy: 'name ASC');
  }

  //   static Future<List<Map<String, dynamic>>> getCategoriesall() async {
  //   final db = await AndroidDatabase.getDatabase();
  //    return db.query('menu_categories', orderBy: 'name ASC');
  // }


static Future<Map<String, dynamic>?> savemenu_category(String name) async {
  try {
    final db = await AndroidDatabase.getDatabase();
    final now = DateTime.now();
    final formattedDate = DateFormat('yyyy-MM-dd HH:mm:ss').format(now);

     String generateRandomSlug(int length) {
        const chars = 'abcdefghijklmnopqrstuvwxyz0123456789';
        final rand = Random();
        return List.generate(length, (_) => chars[rand.nextInt(chars.length)]).join();
      }
      final slug = generateRandomSlug(60);

      final uuid = Uuid();

  final check_name = await db.query('menu_categories', where: 'name = ?', whereArgs: [name],);
    if (check_name.isNotEmpty) {
        return {  'message': 'exist',};
    }  
    else {
        final result = await db.insert(
        'menu_categories',
        {
          'name': name,
          'slug': slug,
          'created_at': formattedDate,
          'updated_at': formattedDate,
          'is_hidden': 0,
          'is_deleted': 0,
          'is_uuid': uuid.v4(),
          'is_sync': 0,
        },
        conflictAlgorithm: ConflictAlgorithm.replace,
      );

        return {'message': 'success',}; 
    }
  } catch (e) {
    print('Error saving category: $e');
    return {'message': 'failed',};
  }
}


static Future<Map<String, dynamic>?> editmenu_category(String getcatname, int catID) async {
  final db = await AndroidDatabase.getDatabase();
  final now = DateTime.now();
  final formattedDate = DateFormat('yyyy-MM-dd HH:mm:ss').format(now);


  final check_name = await db.query('menu_categories', where: 'name = ? AND id != ?', whereArgs: [getcatname, catID],);
   if (check_name.isNotEmpty) {
        return {  'message': 'exist',};
    }  
   else {
      final result = await db.update(
        'menu_categories',
        {
          'name': getcatname,
          'is_sync': 0,
        },
        where: 'id = ?',
        whereArgs: [catID],
      );
        return {'message': 'success',};

    }
  }
static Future<Map<String, dynamic>?> delete_category(int catID) async {
  final db = await AndroidDatabase.getDatabase();
  final result = await db.update(
    'menu_categories',
    {'is_deleted': 1,
    'is_sync': 0},
    where: 'id = ?',
    whereArgs: [catID],
  );
  return {'message': 'success',};
}


}

