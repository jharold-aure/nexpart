import 'package:sqflite/sqflite.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:my_app/helpers/database.dart';
import 'package:collection/collection.dart';


import 'package:my_app/constants.dart';
import 'package:intl/intl.dart';  // for date
import 'dart:io';
import 'dart:async';




class MenuSync {
  Future<void> sync() async {

    final db = await AndroidDatabase.getDatabase();
    
   

    final getToken = (await db.query('verification_key')).firstOrNull;
    String? token;
    if (getToken != null){
      token = getToken['name'].toString() ?? '' ;
    }else{
      token = '';
    }
    

    final data = await db.query('menus', where: 'is_sync != ?', whereArgs: [1]);

    final settings = await db.query('settings');
    final setting = settings.isNotEmpty ? settings.first : {};
    final branch_code = setting['branch_code'].toString();

  
    final now = DateTime.now();
    final formattedDate = DateFormat('yyyy-MM-dd HH:mm:ss').format(now);
    if (branch_code.isEmpty) return print("No Branch Code.");
    if (data.isEmpty) return print("No Menus to sync.");
    for (var row in data)  {
        Map<String, Object?> getdata = Map<String, Object?>.from(row); 
      try {
          if(getdata['image'] != null){
                String? imagePath = getdata['image'] as String?;
          try {
                if (imagePath != null && imagePath.isNotEmpty) {
                  File imgFile = File(imagePath);
                  List<int> imgBytes = await imgFile.readAsBytes();
                  String base64Image = base64Encode(imgBytes);
                  getdata['image'] = base64Image;
                  // print('image: ${getdata['image']}');
                } else {
                  getdata['image'] = null;
                }
           } catch (e) {
            getdata['image'] = null;
            print('File not found or failed to read: ${imagePath ?? "unknown"}');
          }
          }

            final settings = (await db.query('settings')).firstOrNull;
            if (settings == null || settings['is_inv'] != 1){ 
            getdata['current_quantity'] = 0.0;
            getdata['quantity'] = 0.0;
            }
            getdata['token'] = token;
            getdata['branch_code'] = branch_code;
            final res = await http.post(
            Uri.parse("$baseUrl/sync_poscare_menus"),
            headers: {"Content-Type": "application/json"},
            body: jsonEncode(getdata),
          );
           print("➡️ Sending: ${jsonEncode(getdata)}");
          // print("URL: $res");
          // print("BODY: ${jsonEncode(getdata)}");

          if (res.statusCode == 200) {
            await db.update('Menus', 
            {'is_sync': 1,
            'updated_at': formattedDate}, 
            where: 'id=?', 
            whereArgs: [getdata['id']]);
            print("✅ Menus Synced ${getdata['id']}");
          } else {
            print("❌ Menus, Failed ${getdata['id']}: ${res.statusCode} ${res.body}");
          }
      }catch (e) {
        print('Other exception: $e');
        return;
      }
    }


    
  }




  Future<void> rawsync() async {

    final db = await AndroidDatabase.getDatabase();
    
    final getToken = (await db.query('verification_key')).firstOrNull;
    String? token;
    if (getToken != null){
      token = getToken['name'].toString() ?? '' ;
    }else{
      token = '';
    }
    

    final data = await db.query('raw_materials', where: 'is_sync != ?', whereArgs: [1]);

    final settings = await db.query('settings');
    final setting = settings.isNotEmpty ? settings.first : {};
    final branch_code = setting['branch_code'].toString();

  
    final now = DateTime.now();
    final formattedDate = DateFormat('yyyy-MM-dd HH:mm:ss').format(now);
    if (branch_code.isEmpty) return print("No Branch Code.");
    if (data.isEmpty) return print("No Menus to sync.");
    for (var row in data)  {
        Map<String, Object?> getdata = Map<String, Object?>.from(row); 
      try {
            final settings = (await db.query('settings')).firstOrNull;
            if (settings == null || settings['is_inv'] != 1){ 
            getdata['current_quantity'] = 0.0;
            getdata['quantity'] = 0.0;
            }
            getdata['token'] = token;
            getdata['branch_code'] = branch_code;
            final res = await http.post(
            Uri.parse("$baseUrl/sync_raw"),
            headers: {"Content-Type": "application/json"},
            body: jsonEncode(getdata),
          );
           print("➡️ Sending: ${jsonEncode(getdata)}");
          // print("URL: $res");
          // print("BODY: ${jsonEncode(getdata)}");

          if (res.statusCode == 200) {
            await db.update('raw_materials', 
            {'is_sync': 1,
            'updated_at': formattedDate}, 
            where: 'id=?', 
            whereArgs: [getdata['id']]);
            print("✅ Raw Materials Synced ${getdata['id']}");
          } else {
            print("❌ Raw Materials, Failed ${getdata['id']}: ${res.statusCode} ${res.body}");
          }
      }catch (e) {
        print('Other exception: $e');
        return;
      }
    }


    
  }


  
}