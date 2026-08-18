import 'package:sqflite/sqflite.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:my_app/helpers/database.dart';
import 'package:collection/collection.dart';

import 'package:my_app/constants.dart';
import 'package:intl/intl.dart';  // for date

import 'package:my_app/helpers/database.dart';
import 'package:uuid/uuid.dart';


class MenuGet {
  Future<void> get() async {
    List <dynamic> cloud_data = []; 
    final db = await AndroidDatabase.getDatabase();
    final getdata = (await db.query('verification_key')).firstOrNull;


    final settings = await db.query('settings');
    final setting = settings.isNotEmpty ? settings.first : {};
    final branch_code = setting['branch_code'].toString();
    // final store_code = setting['store_code'].toString();
    if (branch_code.isEmpty) return print("No Branch Code.");

    
    
    final now = DateTime.now();
    final formattedDate = DateFormat('yyyy-MM-dd HH:mm:ss').format(now);
    

      if (getdata == null) return print("No verification_key");
      if (getdata != null){
      try {
          final db = await AndroidDatabase.getDatabase();
          final token = getdata['name'].toString() ?? '' ;
          final uri = Uri.parse('$baseUrl/getData_menu').replace(queryParameters: {
            // 'store_code': store_code,
            'branch_code': branch_code,
            });
          print('Link: $uri');
          final res = await http.get(uri);
          
          if (res.statusCode == 200) {
              final data = json.decode(res.body);
              cloud_data = data['getdata'] ?? [];
              
              if (cloud_data.isEmpty){
                return print('No Data Table');
              }

              for (var cloudDate in cloud_data){ 
                        final uuid = Uuid();
                        final cloud_uuid = cloudDate['is_uuid'];
                        final data_exist = await db.query('menus', where: 'is_uuid = ?', whereArgs:[cloud_uuid]);
                         if (data_exist.isEmpty){     
                              final int result = await db.insert('menus', {
                              'name': cloudDate['name'],
                              'category_id': cloudDate['category_id'],
                              'department_id': cloudDate['department'],
                              'current_quantity': 0.0,
                              'quantity': 0.0,
                              'price': cloudDate['price'],
                              'image': null,
                              'slug': cloudDate['slug'],
                              'created_at': cloudDate['created_at'],
                              'updated_at': cloudDate['updated_at'],
                              'servings': cloudDate['servings'],
                              'is_combo': cloudDate['is_combo'],
                              'is_gift': 0,
                              'gift_amount': 0.0,
                              'gift_type': '',
                              'food_cost': 0.00,
                              'unit': 'pcs',
                              'is_hidden': 0,
                              'reorder_point': 1,
                              'is_deleted': cloudDate['is_deleted'],
                              'is_uuid': cloudDate['is_uuid'],
                              'is_sync': 1,
                              'cloud_id': cloudDate['id'],
                        },
                     );                   
            
                      }else{

                          final cloud_date = cloudDate['updated_at'];
                            final int result = await db.update(
                              'menus',
                              {
                                'name': cloudDate['name'],
                                'category_id': cloudDate['category_id'],
                                'department_id': cloudDate['department'],
                                'price': cloudDate['price'],
                                'image': null,
                                'slug': cloudDate['slug'],
                                'created_at': cloudDate['created_at'],
                                'updated_at': cloudDate['updated_at'],
                                'servings': cloudDate['servings'],
                                'is_combo': cloudDate['is_combo'],
                                'is_gift': 0,
                                'gift_amount': 0.0,
                                'gift_type': '',
                                'food_cost': 0.00,
                                'unit': 'pcs',
                                'is_hidden': 0,
                                'reorder_point': 1,
                                'is_deleted': cloudDate['is_deleted'],
                                'is_uuid': cloudDate['is_uuid'],
                                'is_sync': 1,
 
                                // 'branch_code': cloudDate['branch_code'],
                                // 'store_code': cloudDate['store_code'],
                                'cloud_id': cloudDate['id'],
                                },
                              where: 'is_uuid = ? AND updated_at != ?',
                              whereArgs: [cloud_uuid, cloud_date],
                            );
                        // }else{
                        //   print('skip $cmenus_uuid');
                        // }

                          // if (result > 0) {
                          // // ✅ SUCCESS
                          // print('Menu inserted successfully. ID: $result');
                          // final current_uuid = cloudDate['is_uuid'];
                          // final uri = Uri.parse('$baseUrl/getData_menu_groceries_update').replace(queryParameters: {
                          //   'current_uuid': current_uuid,});
                          //   print('Link: $uri');
                          //   final res_update = await http.get(uri);
                          //   if (res_update.statusCode == 200){
                          //     return print('Cloud Updated');
                          //   }
                          // } else {
                          //   // ❌ FAILED
                          //   return print('❌ Cloud Update Failed');
                          // }

                  }
              }     
          print('✅ Done Get&Save Menus');
        } else {
          return print("❌ Menus Get Failed");
        }
      } catch (e) {
        return print("⚠️ Menus Error: $e" );
      }  
    }
  }
}