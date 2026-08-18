import 'package:sqflite/sqflite.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:my_app/helpers/database.dart';

import 'package:my_app/constants.dart';
import 'package:intl/intl.dart';  // for date



class MenuCategorySync {
  Future<void> sync() async {

    final db = await AndroidDatabase.getDatabase();
    final data = await db.query('menu_categories', where: 'is_sync != ?', whereArgs: [1]);


    Map<String, Object?> getdata = {};
    final settings = await db.query('settings');
    final setting = settings.isNotEmpty ? settings.first : {};
    final branch_code = setting['branch_code'].toString();


    
    final now = DateTime.now();
    final formattedDate = DateFormat('yyyy-MM-dd HH:mm:ss').format(now);

   if (branch_code.isEmpty) return print("No Branch Code.");
    if (data.isEmpty) return print("No Menu Categories to sync.");
    for (var row in data) {
      try {
        //  print("➡️ Sending: ${jsonEncode(getdata)}");

          getdata = Map<String, Object?>.from(row); 
          getdata['branch_code'] = branch_code;



        final res = await http.post(
          Uri.parse("$baseUrl/sync_menucategory"),
          headers: {"Content-Type": "application/json"},
          body: jsonEncode(getdata),
        );
        if (res.statusCode == 200) {
          await db.update('menu_categories', 
          {'is_sync': 1,
          'updated_at': formattedDate}, 
          where: 'id=?', 
          whereArgs: [getdata['id']]);
          print("✅ Menu Category Synced ${getdata['id']}");
        } else {
          print("❌Menu Category, Failed ${getdata['id']}: ${res.statusCode} ${res.body}");
        }
      } catch (e) {
        print("⚠️Menu Category, Error id:${getdata['id']}: $e");
      }
    }


    
  }



     Future<void> raw() async {

    final db = await AndroidDatabase.getDatabase();
    final data = await db.query('raw_categories', where: 'is_sync != ?', whereArgs: [1]);


    Map<String, Object?> getdata = {};
    final settings = await db.query('settings');
    final setting = settings.isNotEmpty ? settings.first : {};
    final branch_code = setting['branch_code'].toString();


    
    final now = DateTime.now();
    final formattedDate = DateFormat('yyyy-MM-dd HH:mm:ss').format(now);

   if (branch_code.isEmpty) return print("No Branch Code.");
    if (data.isEmpty) return print("No Raw Categories to sync.");
    for (var row in data) {
      try {
        //  print("➡️ Sending: ${jsonEncode(getdata)}");

          getdata = Map<String, Object?>.from(row); 
          getdata['branch_code'] = branch_code;



        final res = await http.post(
          Uri.parse("$baseUrl/sync_rawcategory"),
          headers: {"Content-Type": "application/json"},
          body: jsonEncode(getdata),
        );
        if (res.statusCode == 200) {
          await db.update('raw_categories', 
          {'is_sync': 1,
          'updated_at': formattedDate}, 
          where: 'id=?', 
          whereArgs: [getdata['id']]);
          print("✅ Raw Category Synced ${getdata['id']}");
        } else {
          print("❌Raw Category, Failed ${getdata['id']}: ${res.statusCode} ${res.body}");
        }
      } catch (e) {
        print("⚠️Raw Category, Error id:${getdata['id']}: $e");
      }
    }


    
  }
}