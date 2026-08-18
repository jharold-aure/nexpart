import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:my_app/helpers/database.dart';
import 'package:intl/intl.dart'; // for data
import 'dart:math'; 
import 'package:uuid/uuid.dart';



class Position_DB {
  static Future<List<Map<String, dynamic>>> get_position() async {
    final db = await AndroidDatabase.getDatabase();
    return db.query('position', where: 'is_deleted = ?',whereArgs: [0], orderBy: 'name ASC');
  }


 static Future<Map<String, dynamic>?> save_position(String getname) async {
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
    
    final check_name = await db.query('position', where: 'name = ?', whereArgs: [getname],);
    if (check_name.isNotEmpty) {
        return {
            'message': 'exist',
        };
    }  
    else{
        final result = await db.insert(
            'position',
            {
                'name': getname,
                'slug': slug,
                'created_at': formattedDate,
                'updated_at': formattedDate,
                'is_deleted': 0,
                'is_uuid': uuid.v4(),
                'is_sync': 0,
            },
            conflictAlgorithm: ConflictAlgorithm.replace,
            );
    print('Insert result: $result');
    return {'message': 'success',};
    }
  } catch (e) {
    print('Error saving table: $e');
   return {'message': 'failed', };
  }
}


 static Future<Map<String, dynamic>?> edit_table(String newName, int id) async {
  final db = await AndroidDatabase.getDatabase();

    final now = DateTime.now();
    final formattedDate = DateFormat('yyyy-MM-dd HH:mm:ss').format(now);

  
    final check_name = await db.query('position', where: 'name = ? AND id != ?', whereArgs: [newName, id],);
          if (check_name.isNotEmpty) {
            return {'message': 'exist', };
          }
  else {
    final result = await db.update(
            'position',
            {
            'name': newName,
            'updated_at': formattedDate,
            'is_sync': 0,
            },
            where: 'id = ?',
            whereArgs: [id],
        );
        return {
                'message': 'success',
            };
        }
 }

 static Future<Map<String, dynamic>?>  delete_table(int id) async {
    final db = await AndroidDatabase.getDatabase();
  final result = await db.update(
    'position',
    {'is_deleted' : 1,
    'is_sync': 0,},
    where: 'id = ?',
    whereArgs: [id],
  );
return {'message': 'success',};
}


  
}










