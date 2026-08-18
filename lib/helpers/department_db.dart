import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:intl/intl.dart';  // for date
import 'dart:math';
import 'package:uuid/uuid.dart';




class Deptdb {
  static Future<Database> _db() async {
    final path = join(await getDatabasesPath(), 'pos.db');
    final db = await openDatabase(
    path,
    version: 1,
  );

       String generateRandomSlug(int length) {
        const chars = 'abcdefghijklmnopqrstuvwxyz0123456789';
        final rand = Random();
        return List.generate(length, (_) => chars[rand.nextInt(chars.length)]).join();
      }
    final now = DateTime.now();
    final formattedDate = DateFormat('yyyy-MM-dd HH:mm:ss').format(now);
    final slug = generateRandomSlug(60);
    final uuid = Uuid();


    await db.execute('''
        CREATE TABLE IF NOT EXISTS department (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          name TEXT,
          slug TEXT,
          created_at TEXT,
          updated_at TEXT,
          is_hidden INTEGER,
          is_deleted INTEGER,
          is_uuid TEXT UNIQUE,
          is_sync INTEGER NOT NULL DEFAULT 0
        )
      ''');



      final departmentyexist = await db.query('department');
         if (departmentyexist.isEmpty) {
        await db.insert('department',{
          'name': 'Kitchen',
          'slug': slug,
          'created_at': formattedDate,
          'updated_at': formattedDate,
          'is_hidden': 0,
          'is_deleted': 0,
          'is_uuid': uuid.v4(),
          'is_sync': 0,
           },
        );
      }



      return db;
  }


  static Future<List<Map<String, dynamic>>> getDepartment() async {
    final db = await _db();
    return db.query('department', where: 'is_deleted = ?',whereArgs: [0], orderBy: 'name ASC');

  }

  // static Future<List<Map<String, dynamic>>> getDepartmentall() async {
  //   final db = await _db();
  //   return db.query('department', orderBy: 'name ASC');

  // }

static Future<Map<String, dynamic>?> save_department(String name) async {
  try {
    final db = await _db();
    final now = DateTime.now();
    final formattedDate = DateFormat('yyyy-MM-dd HH:mm:ss').format(now);

     String generateRandomSlug(int length) {
        const chars = 'abcdefghijklmnopqrstuvwxyz0123456789';
        final rand = Random();
        return List.generate(length, (_) => chars[rand.nextInt(chars.length)]).join();
      }
     final slug = generateRandomSlug(60);
    final uuid = Uuid();

    final check_name = await db.query('department', where: 'name = ?', whereArgs: [name],);
    if (check_name.isNotEmpty) {
        return { 'message': 'exist',};
    }  

    else {
      final result = await db.insert(
      'department',{
          'name': name,
          'slug': slug,
          'created_at': formattedDate,
          'updated_at': formattedDate,
          'is_hidden': 0,
          'is_deleted': 0,
          'is_uuid': uuid.v4(),
          'is_sync': 0,
          },
            conflictAlgorithm: ConflictAlgorithm.replace,);
          return {  'message': 'success',};
        }
    } catch (e) {
      print('Error saving department: $e');
      return {  'message': 'failed',};
    }
}


static Future<Map<String, dynamic>?>edit_department(String getname, int deptID) async {
  final db = await _db();
  final now = DateTime.now();
 final formattedDate = DateFormat('yyyy-MM-dd HH:mm:ss').format(now);


  try {
    final check_name = await db.query('department', where: 'name = ? AND id != ?', whereArgs: [getname, deptID],);
        if (check_name.isNotEmpty) {
            return { 'message': 'exist',};
        }  
    else{
      final result = await db.update(
        'department', {
          'name': getname,
          'slug': getname.toLowerCase().replaceAll(' ', '_'),
          'updated_at': formattedDate,
          'is_sync': 0,},
          where: 'id = ?',
          whereArgs: [deptID], );
      return {'message': 'success',};
      }
    }
    catch (e) {
      print('Error saving category: $e');
      return { 'message': 'failed',};
    }
}

    static Future<Map<String, dynamic>?> delete_department(int catID) async {
      final db = await _db();
      final result = await db.update(
        'department',
        {'is_deleted': 1,
        'is_sync': 0,},
        where: 'id = ?',
        whereArgs: [catID],
      );
      return { 'message': 'success',};
    }

  
  
}
