import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:my_app/helpers/database.dart';
import 'package:intl/intl.dart';  // for date
import 'dart:math'; 
import 'package:uuid/uuid.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:my_app/helpers/database.dart';
import 'package:my_app/constants.dart';

class Tables_DB {
  static Future<List<Map<String, dynamic>>> get_table() async {
    final db = await AndroidDatabase.getDatabase();
    return db.query('tables', where: 'is_deleted = ?',whereArgs: [0],orderBy: 'id ASC');
  }


 static Future<Map<String, dynamic>?> save_table(String name) async {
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
  
    final check_name = await db.query('tables', where: 'name = ?', whereArgs: [name],);
    if (check_name.isNotEmpty) {
        return {
            'message': 'exist',
        };
    }  
    else{
        final result = await db.insert(
            'tables',
            {
                'name': name,
                'status': 0,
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


 static Future<Map<String, dynamic>?> edit_table(String gettablaname, int tableID) async {
  final db = await AndroidDatabase.getDatabase();

   final now = DateTime.now();
    final formattedDate = DateFormat('yyyy-MM-dd HH:mm:ss').format(now);
  
    final check_name = await db.query('tables', where: 'name = ? AND id != ?', whereArgs: [gettablaname, tableID],);
          if (check_name.isNotEmpty) {
            return {
                'message': 'exist',
            };
          }
  else {
    final result = await db.update(
            'tables',
            {
            'name': gettablaname,
            'slug': gettablaname.toLowerCase().replaceAll(' ', '_'),
            'updated_at': formattedDate,
            'is_sync': 0,
            },
            where: 'id = ?',
            whereArgs: [tableID],
        );
        return {
                'message': 'success',
            };
        }
 }

 static Future<Map<String, dynamic>?>  delete_table(int tableID) async {
    final db = await AndroidDatabase.getDatabase();
  final result = await db.update(
    'tables',
    {'is_deleted': 1,
    'is_sync': 0,},
    where: 'id = ?',
    whereArgs: [tableID],
  );
return {'message': 'success',};
}



static Future<Map<String, dynamic>> updateUserInfo() async {
  final db = await AndroidDatabase.getDatabase();

  try {
    // Get all users except admin
    final userdata = await db.query('users', where: 'username != ?', whereArgs: ['admin']);

    for (final user in userdata) {
      final cloudId = user['cloud_user_id'].toString();
     
      final uri = Uri.parse('$baseUrl/update_user').replace(queryParameters: {
        'cloud_id': cloudId,
      });

      final res = await http.get(uri);
      if (res.statusCode == 200) {
        final data = json.decode(res.body);

        if (data['message'].toString() == 'success') {
          final cloudUser = data['user'];
          final cloud_slug = data['slug'].toString();
          // Update local DB with cloud data
          await db.update(
            'users',
            {
              'name': cloudUser['firstname'],
              'username': cloudUser['username'],
              'password': cloudUser['password'],
              'role': cloudUser['role'],
              
              'created_at': cloudUser['created_at'],
              'updated_at': cloudUser['updated_at'],
              'is_deleted': 0,
              'is_sync': 1,
            },
            where: 'slug = ?',
            whereArgs: [cloud_slug],
          );
        }
      }
    }

    return {'message': 'success'};
  } catch (e) {
    print("Error updating users: $e");
    return {'message': 'failed'};
  }
}









static Future<Map<String, dynamic>> getclientlsit() async {
   final db = await AndroidDatabase.getDatabase();


    List <dynamic> cloud_data = []; 
    final settings = await db.query('settings');
    final setting = settings.isNotEmpty ? settings.first : {};
    final branch_code = setting['branch_code'].toString();






   final uri = Uri.parse('$baseUrl/getData_table').replace(queryParameters: {
      // 'store_code': store_code,
      'branch_code': branch_code,
      }); 
        final res = await http.get(uri);
        print('res:$uri');
       if (res.statusCode == 200){
                 final data = json.decode(res.body);
                 cloud_data = data['getdata'] ?? [];

                  for (var cloudDate in cloud_data){ 
                        final uuid = Uuid();
                        final cloud_uuid = cloudDate['is_uuid'];
                        final data_exist = await db.query('tables', where: 'is_uuid = ?', whereArgs:[cloud_uuid]);
                         if (data_exist.isEmpty){     
                              final int result = await db.insert('tables', {
                              'name': cloudDate['name'],
                              'status': cloudDate['status'],
                              'slug': cloudDate['slug'],  
                              'created_at': cloudDate['created_at'],
                              'updated_at': cloudDate['updated_at'],
                              'is_deleted': cloudDate['is_deleted'],
                              'is_uuid': cloudDate['is_uuid'],
                              'is_sync': 1,
                              'cloud_id': cloudDate['id'],
                              // 'branch_code': cloudDate['branch_code'],
                              // 'store_code': cloudDate['store_code'],
                              // 'cloud_id': cloudDate['id'],
                        },
                     );                   
                      }else{
                          final cloud_date = cloudDate['updated_at'];
                            final int result = await db.update(
                              'tables',
                              {
                              'name': cloudDate['name'],
                              // 'status': cloudDate['status'],
                              'slug': cloudDate['slug'],  
                              'created_at': cloudDate['created_at'],
                              'updated_at': cloudDate['updated_at'],
                              'is_deleted': cloudDate['is_deleted'],
                              'is_uuid': cloudDate['is_uuid'],
                              'is_sync': 1,
                              'cloud_id': cloudDate['id'],
                                // 'branch_code': cloudDate['branch_code'],
                                // 'store_code': cloudDate['store_code'],
                                // 'cloud_id': cloudDate['id'],
                                },
                              where: 'is_uuid = ? AND updated_at != ?',
                              whereArgs: [cloud_uuid, cloud_date],
                            );


                  }
              }  
            return {'message': 'success', };      
        }else{
          return {'message': 'failed', };    
      }
   







  }
  
}










