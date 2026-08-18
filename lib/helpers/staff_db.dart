import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'dart:math';
import 'package:intl/intl.dart';
import 'package:my_app/helpers/database.dart';
import 'package:uuid/uuid.dart';

class StaffDb {

  static Future<List<Map<String, dynamic>>> get_staff() async {
    final db = await AndroidDatabase.getDatabase();
   return db.query('staff', where: 'is_deleted = ?',whereArgs: [0], orderBy: 'fname ASC');
  }


static Future<List<Map<String, dynamic>>> get_server() async {
    final db = await AndroidDatabase.getDatabase();
    return db.query('staff', where: 'is_deleted = ?',whereArgs: [0],);
  }



static Future<Map<String, dynamic>?> save_staffinfo(
  String firstname,
  String middlename,
  String lastname,
  String position,
  String sec_code,
  double getsalary,
  ) async {
  try {
  
  String generateRandomSlug(int length) {
      const chars = 'abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
      final rand = Random.secure();
      return List.generate(length, (_) => chars[rand.nextInt(chars.length)]).join();
    }


    final db = await AndroidDatabase.getDatabase();
    final now = DateTime.now();
    final formattedDate = DateFormat('yyyy-MM-dd HH:mm:ss').format(now);
    final uuid = Uuid();
    String slug = generateRandomSlug(60);



  // final check_name = await db.query('staff', where: 'name = ?', whereArgs: [name],);
  //   if (check_name.isNotEmpty) {
  //       return { 'message': 'exist',};
  //   }  
  //   else {
        final result = await db.insert(
        'staff',
        {
          'fname': firstname,
          'mname': middlename,
          'lname': lastname,
          'sec_id': sec_code,
          'position_id': position,
          'salary': getsalary,
          'slug': slug,
          'created_at': formattedDate,
          'updated_at': formattedDate,
          'is_deleted': 0,
          'is_uuid': uuid.v4(),
          'is_sync': 0
        },
        conflictAlgorithm: ConflictAlgorithm.replace,
      );

        return {'message': 'success',}; 
    // }
  } catch (e) {
    print('Error saving Staff: $e');
    return {'message': 'failed',};
  }
}


static Future<Map<String, dynamic>?> edit_staffinfo(
  dynamic id,
  String firstname,
  String middlename,
  String lastname,
  String position,
  String sec_code,
  double getsalary, 
  ) async {

  final db = await AndroidDatabase.getDatabase();

  // final check_name = await db.query('menu_categories', where: 'name = ?', whereArgs: [getcatname],);
  //  if (check_name.isNotEmpty) {
  //       return {  'message': 'exist',};
  //   }  
  //   else {
      final result = await db.update(
        'staff',
        {
          'fname': firstname,
          'mname': middlename,
          'lname': lastname,
          'sec_id': sec_code,
          'position_id': position,
          'salary': getsalary,
          'is_sync': 0
        },
        where: 'id = ?',
        whereArgs: [id], );

        return {'message': 'success',};
    // }
  }

static Future<bool> delete_staff(int thisid) async {
  final db = await AndroidDatabase.getDatabase();
  final result = await db.update(
    'staff',
    {'is_deleted': 1,
    'is_sync': 0},
    where: 'id = ?',
    whereArgs: [thisid],
  );
  return result > 0;
}

}

