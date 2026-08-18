import 'package:sqflite/sqflite.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:my_app/helpers/database.dart';
import 'package:collection/collection.dart';

import 'package:my_app/constants.dart';
import 'package:intl/intl.dart';  // for date



class SettingsSync {
  Future<void> sync() async {

    final db = await AndroidDatabase.getDatabase();
    final getdata = (await db.query('settings', where: 'is_sync != ?', whereArgs: [1])).firstOrNull;

    
    final now = DateTime.now();
    final formattedDate = DateFormat('yyyy-MM-dd HH:mm:ss').format(now);

        if (getdata == null || 
        getdata['branch_code'] == null || 
        getdata['branch_code'].toString().isEmpty) {
          print("No Branch Code.");
          return;
        }
      if (getdata == null) return print("No Settings to sync.");
      if (getdata != null){
      try {
          final res = await http.post(
          Uri.parse("$baseUrl/sync_settings"),
          headers: {"Content-Type": "application/json"},
          body: jsonEncode(getdata),);
          if (res.statusCode == 200) {

                    await db.update('settings', 
                    {'is_sync': 1,
                    'updated_at': formattedDate}, 
                    where: 'id=?', 
                    whereArgs: [getdata['id']]);
                    print("✅ Settings Synced");     
             
        } else {
          print("❌ Settings, Failed ${getdata['id']}: ${res.statusCode} ${res.body}");
        }
      } catch (e) {
        print("⚠️ Settings, Error id:${getdata['id']}: $e");
      }  
    }
  }
}