import 'package:sqflite/sqflite.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:my_app/helpers/database.dart';

import 'package:my_app/constants.dart';
import 'package:intl/intl.dart';  // for date



class IngredientSync {
  Future<void> sync() async {

    final db = await AndroidDatabase.getDatabase();
    final data = await db.query('ingredients', where: 'is_sync != ?', whereArgs: [1]);

    Map<String, Object?> getdata = {};
    final settings = await db.query('settings');
    final setting = settings.isNotEmpty ? settings.first : {};
    final branch_code = setting['branch_code'].toString();


    
    final now = DateTime.now();
    final formattedDate = DateFormat('yyyy-MM-dd HH:mm:ss').format(now);

    if (branch_code.isEmpty) return print("No Branch Code.");
    if (data.isEmpty) return print("No Ingredients to sync.");
    for (var row in data) {
      try {
        //  print("➡️ Sending: ${jsonEncode(getdata)}");
          getdata = Map<String, Object?>.from(row); 
          getdata['branch_code'] = branch_code;
          final res = await http.post(
          Uri.parse("$baseUrl/sync_ingredients"),
          headers: {"Content-Type": "application/json"},
          body: jsonEncode(getdata),
        );
        if (res.statusCode == 200) {
          await db.update('ingredients', 
          {'is_sync': 1,
          'updated_at': formattedDate}, 
          where: 'id=?', 
          whereArgs: [getdata['id']]);
          print("✅ Ingredients Synced ${getdata['id']}");
        } else {
          print("❌ Ingredients, Failed ${getdata['id']}: ${res.statusCode} ${res.body}");
        }
      } catch (e) {
        print("⚠️ Ingredients, Error id:${getdata['id']}: $e");
        return;
      }
    }
  }
}