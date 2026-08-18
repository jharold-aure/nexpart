import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:intl/intl.dart';  // for date
import 'package:my_app/helpers/database.dart';
import 'package:uuid/uuid.dart';
import 'dart:math'; 

class ExpensesCatDb {

  static Future<List<Map<String, dynamic>>> getCateogries() async {
    final db = await AndroidDatabase.getDatabase();
     return db.query('expenses_categories', where: 'is_deleted = ?',whereArgs: [0], orderBy: 'name ASC');
  }

static Future<Map<String, dynamic>?> save_category(String name) async {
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

  final check_name = await db.query('expenses_categories', where: 'name = ?', whereArgs: [name],);
    if (check_name.isNotEmpty) {
        return {  'message': 'exist',};
    }  
    else {
        final result = await db.insert(
        'expenses_categories',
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


static Future<Map<String, dynamic>?> edit_category(String getname, int id) async {
  final db = await AndroidDatabase.getDatabase();
  final now = DateTime.now();
  final formattedDate = DateFormat('yyyy-MM-dd HH:mm:ss').format(now);


  final check_name = await db.query('expenses_categories', where: 'name = ? AND id != ?', whereArgs: [getname, id],);
   if (check_name.isNotEmpty) {
        return {  'message': 'exist',};
    }  
   else {
      final result = await db.update(
        'expenses_categories',
        {
          'name': getname,
          'is_sync': 0,
        },
        where: 'id = ?',
        whereArgs: [id],
      );
        return {'message': 'success',};

    }
  }
static Future<Map<String, dynamic>?> delete_category(int id) async {
  final db = await AndroidDatabase.getDatabase();
  final result = await db.update(
    'expenses_categories',
    {'is_deleted': 1,
    'is_sync': 0},
    where: 'id = ?',
    whereArgs: [id],
  );
  return {'message': 'success',};
}


}

