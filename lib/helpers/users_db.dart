import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'dart:math';
import 'package:bcrypt/bcrypt.dart';
import 'package:my_app/helpers/database.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';



import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:async';

import 'package:my_app/constants.dart';
class User_db {


static Future<Map<String, dynamic>> login_user(String username, String password) async {
  final db = await AndroidDatabase.getDatabase();

  try {

    final settings = await db.query('settings');
    final setting = settings.isNotEmpty ? settings.first : {};
    final branch_code = setting['branch_code'].toString();


    final verification_key = await db.query('verification_key');
    final key_result = verification_key.first;
    final expiredAtStr = key_result['expired_at'].toString();
    final expiredAt = DateTime.parse(expiredAtStr);
    final isnow = DateTime.now();
    if (expiredAt.isBefore(isnow)) {
      return {
        'message': 'expired',
      };
    }


    final result = await db.query(
      'users',
      where: 'username = ?',
      whereArgs: [username],
      limit: 1,
    );

    if (result.isEmpty) {
       final check_cloud = Uri.parse('$baseUrl/get_username').replace(queryParameters:{
          'username': username,
          'password': password,
          'branch_code': branch_code,
        }); 

        print('check_cloud: $check_cloud');

        final res = await http.get(check_cloud).timeout(
          const Duration(seconds: 10),
          onTimeout: () {
            throw TimeoutException('The connection has timed out, please try again!');
          },
        );

         if (res.statusCode == 200){
          try{
           final data = json.decode(res.body);   
           final thismessage = data['message'].toString();
           print('message: $thismessage');
            if(data['message'].toString() == 'success'){
                final getuser = data['user'];

                final name = getuser['firstname'].toString();
                final username = getuser['username'].toString();
                final get_password = getuser['password'].toString();
                final role = getuser['role']; 
                final slug = getuser['slug'].toString();
                // final emp_id =  getuser['emp_id'] ?? '';
                // final cloud_user_id =  getuser['id'];
                final created_at = getuser['created_at'].toString();
                final updated_at = getuser['updated_at'].toString();
                // final is_uuid = getuser['is_uuid'].toString();


                // final getstaff = data['staff'];
                // final staffname = getstaff['fname'].toString();
                // final stafflname = getstaff['lname'].toString();
                
                // final full_name = '$staffname $stafflname';


                final uuid = Uuid();

                final create_user = await db.insert('users',{
                'name': name,
                'username': username,
                'password':  get_password,
                'role':  role,
                'slug':  slug,
                'created_at': created_at,
                'updated_at': updated_at,
                'is_deleted': 0,
                'is_uuid': getuser['is_uuid'].toString(),
                'is_sync_status': '',
                'is_sync':  1,
                'cloud_id': getuser['id'],
                },);

                final save_user = await db.query('users',where: 'id = ?',whereArgs: [create_user],);
                final user = save_user.first;

              // if (user['emp_id'] == null || user['emp_id'].toString().isEmpty){
              //   return {
              //   'message': 'notstaff',
              //   };
              // }
                print('user_created: $create_user');
                print('data_user: $user');

                 /// update remember me
                  // await db.update('users',{'remember_token': '0'},);

                  // final data_settings = await db.query('settings');
                  // final first_data = data_settings.isNotEmpty ? data_settings.first : {};
                  // final is_remember = first_data['staff'].toString() ?? '0';
                  // if(is_remember == '1'){
                  //   await db.update('users', {
                  //       'remember_token': '1'},
                  //       where: 'id =?',
                  //       whereArgs:[create_user]);
                  // }

              //end update remember me 
                return {
                'message': 'success',
                'user': user,
                };

            }else if(data['message'].toString() == 'failed1'){
              return {'message': 'invalid'}; 
            }else {
              return {'message': 'wrong'};
            }   

         }catch(e){
          print('Error: $e');
          return {'message': 'wrong'};
         }
         }else{
          return {'message': 'wrong'};
        }
    }

    final user = result.first;
    final getUserId = user['id'];
    //  if (user['emp_id'] == null || user['emp_id'].toString().isEmpty){
    //   return {
    //   'message': 'notstaff',
    //   };
    // }

    if (!BCrypt.checkpw(password, user['password'] as String)) {
      return {'message': 'wrongpassword'};
    }

  // /// update remember me
  //     await db.update('users',{'remember_token': '0'},);

      // final data_settings = await db.query('settings');
      // final first_data = data_settings.isNotEmpty ? data_settings.first : {};
      // final is_remember = first_data['staff'].toString() ?? '0';
      // if(is_remember == '1'){
      //    await db.update('users', {
      //       'remember_token': '1'},
      //       where: 'id =?',
      //       whereArgs:[getUserId]);
      // }

  //end update remember me 

      return {
      'message': 'success',
      'user': user,
    };

  } catch (e) {
    print('Error: $e');
    return {'message': 'failed'};
  }
}



  static Future<List<Map<String, dynamic>>> get_users() async {
    final db = await AndroidDatabase.getDatabase();
   return db.query('users', where: 'is_deleted = ?',whereArgs: [0], orderBy: 'name ASC');
  }



    static Future<Map<String, dynamic>?> save_user(
        String name,
        String username,
        String getrole,
        String password,
    ) async {

      try{
        final db = await AndroidDatabase.getDatabase();
        
   
      final check_name = await db.query('users', where: 'username = ?', whereArgs: [username],);
      if (check_name.isNotEmpty) {
          return {
              'message': 'exist',
          };
      }  

          final hashedPassword = BCrypt.hashpw(password, BCrypt.gensalt());
          print('Hashed: $hashedPassword');
    
        
      String generateRandomSlug(int length) {
        const chars = 'abcdefghijklmnopqrstuvwxyz0123456789';
        final rand = Random();
        return List.generate(length, (_) => chars[rand.nextInt(chars.length)]).join();
      }
        final uuid = Uuid();
        final now = DateTime.now();
        final formattedDate = DateFormat('yyyy-MM-dd HH:mm:ss').format(now);
        final slug = generateRandomSlug(60);
        await db.insert(
            'users',
            {
              'name': name,
              'username': username,
              'password': hashedPassword,
              'role': getrole,
              'slug': slug,     
              'created_at': formattedDate,
              'updated_at': formattedDate,
              'is_deleted': 0,
              'is_uuid': uuid.v4(),
            },
            conflictAlgorithm: ConflictAlgorithm.replace,
          );

        return {'message': 'success',}; 
      } catch(e){
      print('Error: $e');
      return {'message': 'success',}; 
    }
  

}








 static Future<Map<String, dynamic>?> edit_user(
  int id,
  String name,
  String username,
  String getrole,
  String? password,
) async {
  try {
    final db = await AndroidDatabase.getDatabase();

  
  int userole = int.tryParse(getrole.toString()) ?? 0;
  if (id == 1) {
    final result = await db.query('users', where: 'id = ?', whereArgs: [1], limit: 1);
    if (result.first['username'] != username ) {
      return { 'message': 'admin' };
    }

    if (result.first['role'] != userole ) {
      return { 'message': 'role' };
    }
  }

   final check_name = await db.query('users', where: 'username = ? AND id != ?', whereArgs: [username,id],);
      if (check_name.isNotEmpty) {
          return {
              'message': 'exist',
          };
      }  

  Map<String, dynamic> updateData = {
      'name': name,
      'username': username,
      'role': getrole,
      'is_sync': 0,
    };

    if (password != null && password.isNotEmpty) {
      final hashedPassword = BCrypt.hashpw(password, BCrypt.gensalt());
      updateData['password'] = hashedPassword;
    }

    await db.update(
      'users',
      updateData,
      where: 'id = ?',
      whereArgs: [id],
      conflictAlgorithm: ConflictAlgorithm.replace,
    );

    return {'message': 'success'};
  } catch (e) {
    print('Error: $e');
    return {'message': 'error', 'details': e.toString()};
  }
}



static Future<bool> delete_user(int itemId) async {
    final db = await AndroidDatabase.getDatabase();
    final result = await db.update(
    'users',
    {'is_deleted': 1,
    'is_sync': 0},
    where: 'id = ?',
    whereArgs: [itemId],
  );
  return result > 0;
}









///////////////////////face recog
static Future<Map<String,dynamic>> saveFaceData(int id, List<double> embedding) async {

  double bestDistance = double.infinity;
  Map<String, Object?>? bestMatch;
  final db = await AndroidDatabase.getDatabase();
  final users = await db.query(
    'users',
    where: 'is_deleted != ? AND id != ?',
    whereArgs: [1, id],
  );

  for (var user in users) {
    final faceDataStr = user['slug'].toString() ?? '';
    if (faceDataStr == null || faceDataStr.toString().isEmpty) continue;

    // Decode embedding
    List<double> savedEmbedding = List<double>.from(
      jsonDecode(faceDataStr).map((e) => (e as num).toDouble()),
    );

    // Calculate distance
    double dist = _euclideanDistance(savedEmbedding, embedding);
    if (dist < 0.8 && dist < bestDistance) { // threshold can be tuned
      bestDistance = dist;
      bestMatch = user;
    }
  }

  if(bestMatch != null){
    return {'message': 'already',}; 
  }else{
  
   await db.update(
    'users',
    {'slug': jsonEncode(embedding)},
    where: 'id = ?',
    whereArgs: [id],
  );

  return {'message': 'success',}; 
  }

}



static Future<Map<String, dynamic?>?> getFace(List<double> newEmbedding) async {
  final db = await AndroidDatabase.getDatabase();
  double bestDistance = double.infinity;
  Map<String, Object?>? bestMatch;

  final users = await db.query(
    'users',
    where: 'is_deleted != ?',
    whereArgs: [1],
  );

  for (var user in users) {
    final faceDataStr = user['slug'].toString() ?? '';
    if (faceDataStr == null || faceDataStr.toString().isEmpty) continue;

    // Decode embedding
    List<double> savedEmbedding = List<double>.from(
      jsonDecode(faceDataStr).map((e) => (e as num).toDouble()),
    );

    // Calculate distance
    double dist = _euclideanDistance(savedEmbedding, newEmbedding);
    if (dist < 0.8 && dist < bestDistance) { // threshold can be tuned
      bestDistance = dist;
      bestMatch = user;
    }
  }

  return bestMatch; 
}

// Helper function
static double _euclideanDistance(List<double> a, List<double> b) {
  double sum = 0;
  for (int i = 0; i < a.length; i++) {
    double diff = a[i] - b[i];
    sum += diff * diff;
  }
  return sqrt(sum);
}




// static Future<List<double>?> getFaceData(int id) async {
//  final db = await AndroidDatabase.getDatabase();
//   final result = await db.query('users', where: 'id = ?', whereArgs: [id]);
//   if (result.isNotEmpty && result.first['face_embedding'] != null) {
//     return (jsonDecode(result.first['face_embedding']) as List)
//         .map((e) => (e as num).toDouble())
//         .toList();
//   }
//   return null;
// }



// static Future<Map<String, dynamic>?> updateUserInfo() async{
//   final db = await AndroidDatabase.getDatabase();

// try{
//   final getdata = await db.query('users', where: 'user != admin');
//   for(getdata in userdata){
//     final cloud_id = getdata['cloud_user_id'].toString();
//     final check_update = Uri.parse('$baseUrl/update_user').replace(queryParameters:{
//           'cloud_id': cloud_id,
//         });
//        if (res.statusCode == 200){
//           final data = json.decode(res.body); 
//            if(data['message'].toString() == 'success'){
//                 final user_date = data['user'];

//                 final update_user = await db.update('users',{
//                 'name': name,
//                 'username': username,
//                 'password':  get_password,
//                 'role':  role,
//                 'slug':  slug,
//                 'created_at': created_at,
//                 'updated_at': updated_at,
//                 'is_deleted': 0,
//                 'is_sync':  1,
//                 },
//                 where:'cloud_user_id = ?',
//                 whereArgs:[cloud_id]);
//            }
//        }
//   }
//    return{'message': 'success'}
//   }catch(e){
//     return{'message': 'failed'}
// }


// }

static Future<Map<String, dynamic>> updateUserInfo() async {
  final db = await AndroidDatabase.getDatabase();

  try {
    // Get all users except admin
    // final userdata = await db.query('users', where: 'cloud_id != ?', whereArgs: [null]);
    final userdata = await db.query('users',where: 'cloud_id IS NOT NULL AND cloud_id != ?',whereArgs: [''],);

    for (final user in userdata) {
      final cloudId = user['cloud_id'].toString();
     
      final uri = Uri.parse('$baseUrl/update_user').replace(queryParameters: {
        'cloud_id': cloudId,
      });
      print('update user: $uri');
      final res = await http.get(uri);
      if (res.statusCode == 200) {
        final data = json.decode(res.body);

        if (data['message'].toString() == 'success') {
          final cloudUser = data['user'];
          final cloud_slug = data['slug'].toString();
          final cloud_ids = cloudUser['id'];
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
            where: 'cloud_id = ?',
            whereArgs: [cloud_ids],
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




static Future<Map<String, dynamic>> check_rememberLogin() async {
  final db = await AndroidDatabase.getDatabase();

  try {
    final data = await db.query(
      'users',
      where: 'remember_token = ?',
      whereArgs: ['1'],
      limit: 1,
    );

    final firstData = data.isNotEmpty ? data.first : {};

    if (firstData.isNotEmpty) {
      return {
        'message': 'success',
        'user': firstData,
      };
    } else {
      return {
        'message': 'failed',
      };
    }
  } catch (e) {
    print('Error: $e');
    return {
      'message': 'failed',
    };
  }
}








}
