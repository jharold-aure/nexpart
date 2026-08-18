import 'package:sqflite/sqflite.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:my_app/helpers/database.dart';

import 'package:my_app/constants.dart';
import 'package:intl/intl.dart';  // for date



class UsersSync {
  Future<void> sync() async {

    final db = await AndroidDatabase.getDatabase();
    final users = await db.query('users', where: 'is_sync != ?', whereArgs: [1]);
    


    Map<String, Object?> user = {};
    final settings = await db.query('settings');
    final setting = settings.isNotEmpty ? settings.first : {};
    final branch_code = setting['branch_code'].toString();



    
    final now = DateTime.now();
    final formattedDate = DateFormat('yyyy-MM-dd HH:mm:ss').format(now);

    if (branch_code.isEmpty) return print("No Branch Code.");
    if (users.isEmpty) return print("No users to sync.");
    for (var row in users) {
      try {
          user = Map<String, Object?>.from(row); 
          user['branch_code'] = branch_code;
          
        final res = await http.post(
          Uri.parse("$baseUrl/sync_users"),
          headers: {"Content-Type": "application/json"},
          body: jsonEncode(user),
        );


        if (res.statusCode == 200) {
          await db.update('users', 
          {'is_sync': 1,
          'updated_at': formattedDate}, 
          where: 'id=?', 
          whereArgs: [user['id']]);
          print("✅User Synced ${user['id']}");
        } else {
          print("❌ Failed ${user['id']}: ${res.statusCode} ${res.body}");
        }
      } catch (e) {
        print("⚠️ Error ${user['id']}: $e");
      }
    }


    
  }
}