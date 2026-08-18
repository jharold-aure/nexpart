import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'dart:typed_data';
import 'dart:convert';
import 'package:intl/intl.dart'; // for time format 
import 'package:uuid/uuid.dart'; 
import 'dart:math'; 

import 'package:my_app/helpers/combo_computation_db.dart';
import 'package:my_app/helpers/database.dart';

import 'package:http/http.dart' as http;
import 'package:my_app/constants.dart';
class MenuDb {
// static Future<Database> _db() async {
//   final path = join(await getDatabasesPath(), 'pos.db');
//   final db = await openDatabase(
//     path,
//     version: 1,
//   );

//   // ✅ Ensure 'menus' table exists immediately after opening
//   await db.execute('''
//     CREATE TABLE IF NOT EXISTS menus (
//       id INTEGER PRIMARY KEY AUTOINCREMENT,
//       name TEXT,
//       category_id TEXT,
//       department_id TEXT,
//       current_quantity REAL,
//       quantity REAL,
//       price REAL,
//       image TEXT,
//       slug TEXT,
//       created_at TEXT,
//       updated_at TEXT,
//       servings INTEGER,
//       is_combo INTEGER,
//       is_gift INTEGER,
//       gift_amount REAL,
//       gift_type TEXT,
//       food_cost REAL,
//       unit TEXT,
//       is_hidden INTEGER,
//       reorder_point INTEGER,
//       is_deleted INTEGER,
//       is_sync INTEGER NOT NULL DEFAULT 0
//     )
//   ''');

//   return db;
// }






  // static Future<List<Map<String, dynamic>>> getMenus(int page, {int limit = 20}) async {
  // final db = await AndroidDatabase.getDatabase();
  //   await Combo.quantity_update();
  //   return db.query('menus', where: 'is_deleted != ? AND is_combo != ?', whereArgs: [1,1],  orderBy: 'name ASC',);
  // }

static Future<Map<String, dynamic>> getMenus(int page, {int limit = 20}) async {
  final db = await AndroidDatabase.getDatabase();
  // await Combo.quantity_update();

  final offset = (page - 1) * limit;

  final menus = await db.query(
    'menus',
    where: 'is_deleted != ? AND is_combo != ?',
    whereArgs: [1, 1],
    orderBy: 'name ASC',
    limit: limit,
    offset: offset,
  );

      final raw = await db.query(
      'raw_materials',
      where: 'is_deleted != ? AND is_combo != ?',
      whereArgs: [1, 1],
      orderBy: 'name ASC',
      limit: limit,
      offset: offset,
    );

    final countResult = await db.rawQuery('''
      SELECT COUNT(*) as total
      FROM menus
      WHERE is_deleted != 1 AND is_combo != 1
    ''');

  final total = Sqflite.firstIntValue(countResult) ?? 0;

  return {
    'data': menus,
    'total': total,
    'raw': raw,
  };
}

static Future<Map<String, dynamic>> getMenusSearch(String? query) async {
  final db = await AndroidDatabase.getDatabase();

  final getmenus = await db.query(
    'menus',
    where: 'is_deleted = 0 AND is_combo = 0 AND name LIKE ?',
    whereArgs: ['%$query%'],
    orderBy: 'name ASC',
  );

  final menus = getmenus.isNotEmpty ? getmenus : [];

  final totalCount = Sqflite.firstIntValue(await db.rawQuery(
  'SELECT COUNT(*) FROM menus WHERE is_deleted != 1 AND is_combo = 0 AND name LIKE ?',
  ['%$query%'], 
  )) ?? 0;


  return {'menus': menus,
  'total': totalCount,};
}

   static Future<List<Map<String, dynamic>>> getIngredients(menuId) async {
    final db = await AndroidDatabase.getDatabase();
    return db.query('ingredients', where: 'is_deleted != ? AND menu_id = ?', whereArgs: [1, menuId],);
  }

   static Future<List<Map<String, dynamic>>> getIngredients_stocks(menuId) async {
  final db = await AndroidDatabase.getDatabase();

    return await db.rawQuery('''
      SELECT 
        ingredients.*, 
        raw_materials.current_quantity, raw_materials.name as raw_name
      FROM ingredients 
      LEFT JOIN raw_materials  
        ON ingredients.inventory_id = raw_materials.id
      WHERE ingredients.is_deleted != ? 
        AND ingredients.menu_id = ?
    ''', [1, menuId]);
  }



  static Future<Map<String, dynamic>> updateStock(int menu_id, 
  double add_quantity,   
  List<Map<String, dynamic>> results
  ) async {
    final db = await AndroidDatabase.getDatabase();
    try{

        await db.rawUpdate(
          'UPDATE menus SET  current_quantity = current_quantity + ?, quantity = quantity + ?, is_sync = ? WHERE id = ?',
          [add_quantity, add_quantity, 0, menu_id],
        );
      
      for(var res in results){
              final ing_id = res['id'];
              double new_quantity = res['newStock'];
              await db.update('raw_materials',{
              'current_quantity': new_quantity,
              'quantity': new_quantity,
              'is_sync': 0,
             },where:'id = ?',
             whereArgs: [ing_id]);
        }



        return {'message': 'success',};

        
    }catch(e,stackTrace){
       print('Error: $e');
      print("STACK TRACE:\n$stackTrace");
      return {'message': 'failed',};
    }

      
  }




   static Future<Map<String, dynamic>> savemenu(
    String get_menuname,
    String selectedCategory,
    String selectedDepartment,
    double sellingprice,
    double acquicost,
    int reorderpoint,
    int servings,
    String? savedImagePath,
    List<Map<String, dynamic>> ingredients,
    ) async {
     try{
    final db = await AndroidDatabase.getDatabase();
    String menuname = get_menuname.toLowerCase();
    final check_name = await db.query('menus', where: 'name = ? AND is_deleted != ? AND is_combo = ?', whereArgs: [menuname , 1, 0],);
      if (check_name.isNotEmpty) {
        return {'message': 'exist'};
      }  


    final uuid = Uuid();
    final now = DateTime.now();
    final formattedDate = DateFormat('yyyy-MM-dd HH:mm:ss').format(now);

      String generateRandomSlug(int length) {
        const chars = 'abcdefghijklmnopqrstuvwxyz0123456789';
        final rand = Random();
        return List.generate(length, (_) => chars[rand.nextInt(chars.length)]).join();
      }

     final slug = generateRandomSlug(60);
    
    double? getquantity;
    final check_inv = (await db.query('settings', where:'id = ?', whereArgs: [1])).firstOrNull;
    int inv = int.tryParse(check_inv?['is_inv'].toString() ?? '0') ?? 0;

    getquantity = 0.00;
  
    
      final menuId = await db.insert('menus', {
      'name': menuname,
      'category_id': selectedCategory,
      'department_id': selectedDepartment,
      'current_quantity': getquantity,
      'quantity': getquantity,
      'price': sellingprice.toString(),
      'image': savedImagePath,
      'slug': slug,
      'created_at': formattedDate,
      'updated_at': formattedDate,
      'servings': servings,
      'is_combo': 0,
      'is_gift': 0,
      'gift_amount': 0.00,
      'gift_type': '',
      'food_cost': acquicost,
      'unit': 'pc/s',
      'is_hidden': 0,
      'reorder_point': reorderpoint,
      'is_deleted': 0,
      'is_uuid': uuid.v4(),
      'is_sync': 0,
    });


    for (var ingredient in ingredients) {
        final ing_uuid = Uuid();
        final get_raw = await db.query('raw_materials', where: 'id = ?', whereArgs: [ingredient['id']]);
        final data_get_raw = get_raw.isNotEmpty ? get_raw.first : {};
        final unit = data_get_raw['unit'];
        await db.insert('ingredients', {
          'menu_id': menuId,
          'inventory_id': ingredient['id'],
          'quantity': ingredient['quantity'],
          'is_menu': 0,
          'unit': unit,
          'is_deleted': 0,
          'created_at': formattedDate,
          'updated_at': formattedDate,
          'is_uuid': ing_uuid.v4(),
          'is_sync': 0,
        });
      }



       return {'message': 'success',};

     }catch(e){
      print('Error $e');
      return {'message': 'failed',};
     }  
    }




static Future<Map<String, dynamic>>editmenu(
  dynamic id,
  String get_menuname,
  String category,
  String department,
  double price,
  double acquicost,
  int reorder,
  int serve,
  String? imagePath, // file path as String or null
   List<Map<String, dynamic>> ingredients,
) async {
  final db = await AndroidDatabase.getDatabase();
  String name = get_menuname.toLowerCase();
  final check_combo_name = (await db.query('menus',where: 'name = ? AND is_combo = ? AND is_deleted = ?', whereArgs:[name, 1, 0])).firstOrNull ?? {};
  final combo_id = check_combo_name['id'];
  
  final check_name = await db.query(
    'menus', where: 'name = ? AND id != ? AND id != ? AND is_deleted = ?',
    whereArgs: [name, id, combo_id, 0],
  );
  if (check_name.isNotEmpty) {
    print('$check_name');
    return {'message': 'exist'};
  }

    final now = DateTime.now();
    final formattedDate = DateFormat('yyyy-MM-dd HH:mm:ss').format(now);

  final Map<String, dynamic> updateData = {
    'name': name,
    // 'category_id': category.toString(),
    // 'department_id': department.toString(),
    // 'price': price.toString(),
    // 'food_cost': acquicost,
    // 'reorder_point': reorder,
    // 'servings': serve,
    'is_sync': 0,
  };

  
  if (imagePath != null && imagePath.isNotEmpty) {
    updateData['image'] = imagePath;
  }

    await db.update(
    'menus',
    updateData,
    where: 'id = ?',
    whereArgs: [id],
  );

  for (var ingredient in ingredients) {
   
    final existing = await db.query('ingredients',
      where: 'menu_id = ? AND inventory_id = ?',
      whereArgs: [id, ingredient['id']],
    );

    if (existing.isNotEmpty) {
      // Update the existing ingredient
        final get_raw = await db.query('raw_materials', where: 'id = ?', whereArgs: [ingredient['id']]);
        final data_get_raw = get_raw.isNotEmpty ? get_raw.first : {};
        final unit = data_get_raw['unit'];
      await db.update(
        'ingredients',
        {
          'quantity': ingredient['quantity'],
          'updated_at': formattedDate,
          'is_menu': 0,
          'is_deleted': 0, // in case it was previously deleted
          'unit': unit,
          'is_sync' : 0,
        },
        where: 'menu_id = ? AND inventory_id = ?',
        whereArgs: [id, ingredient['id']],
      );
    } else {
      // Insert new ingredient
      final ing_uuid = Uuid();
        final get_raw = await db.query('raw_materials', where: 'id = ?', whereArgs: [ingredient['id']]);
        final data_get_raw = get_raw.isNotEmpty ? get_raw.first : {};
        final unit = data_get_raw['unit'];


      await db.insert('ingredients', {
        'menu_id': id,
        'inventory_id': ingredient['id'],
        'quantity': ingredient['quantity'],
        'is_menu': 0,
        'unit': unit,
        'is_deleted': 0,
        'created_at': formattedDate,
        'updated_at': formattedDate,
        'is_uuid': ing_uuid.v4(),
        'is_sync': 0,
      });
    }
  }

  // Optional: mark removed ingredients as deleted
  final ingredientIds = ingredients.map((e) => e['id']).toList();
      await db.update(
        'raw_ingredients',
        {
          'is_deleted': 1,
          'updated_at': formattedDate,
        },
        where: 'menu_id = ? AND is_deleted = 0 AND inventory_id NOT IN (${List.filled(ingredientIds.length, '?').join(',')})',
        whereArgs: [id, ...ingredientIds],
      );


    return {'message': 'success'};
}



static Future<bool> addquantity(
  dynamic itemId,
  double getquantity, 

  
  ) async {
  final db = await AndroidDatabase.getDatabase();
  final result = await db.rawUpdate(
    'UPDATE menus SET  current_quantity = current_quantity + ?, quantity = quantity + ?, is_sync = ? WHERE id = ?',
    [getquantity, getquantity, 0, itemId],
  );


  // status for update combo
  final check_ing = await db.query('ingredients', where: 'inventory_id = ?', whereArgs:[itemId]);
  for (final row in check_ing){
    final menuId = row['menu_id'];
    await db.update('menus', {'gift_type': '0'},
    where: 'id = ?',
    whereArgs:[menuId]);
  }

   // status for update end

  return result > 0;
}


static Future<Map<String,dynamic>>wasteQuantity(
  dynamic itemId,
  double getquantity, 
  ) async {
  final db = await AndroidDatabase.getDatabase();
  final check_quantity = (await db.query('menus', where: 'id = ?', whereArgs:[itemId])).firstOrNull ?? {};
  
  final current_quantity = double.tryParse(check_quantity['current_quantity']?.toString() ?? '') ?? 0.0;

  if (getquantity > current_quantity){
  return {'message' : 'error'};
  }
  else{
     final result = await db.rawUpdate(
    'UPDATE menus SET current_quantity = current_quantity - ?, quantity = quantity - ?, is_sync = ? WHERE id = ?',
    [getquantity, getquantity, 0, itemId],);

     // status for update combo
     final check_ing = await db.query('ingredients', where: 'inventory_id = ?', whereArgs:[itemId]);
      for (final row in check_ing){
        final menuId = row['menu_id'];
        await db.update('menus', {'gift_type': '0'},
        where: 'id = ?',
        whereArgs:[menuId]);
      }
      // end


    
    return {'message' : 'success'};
  }
 

}


static Future<Map<String, dynamic>> ismenu(bool isMenuActive) async {
 final db = await AndroidDatabase.getDatabase();

  // // if ON → add 100000, if OFF → subtract 100000
  // int increment = isMenuActive ? -10000000 : 10000000;
  int value = isMenuActive ? 1 : 0;

  // // Update all rows in menus
  // await db.rawUpdate(
  //   '''
  //   UPDATE menus
  //   SET current_quantity = current_quantity + ?,
  //       quantity = quantity + ?
  //   ''',
  //   [increment, increment],
  // );


  await db.update(
    'settings',
    {'is_inv': value,
    'is_sync': 0},
    where: 'id = ?',
    whereArgs: [1],
  );


  return {'message': 'success'};
}




static Future<bool> delete_menus(int menusId) async {
  final db = await AndroidDatabase.getDatabase();
  final result = await db.update(
    'menus',
    {'is_deleted': 1,
    'is_sync': 0}, 
    where: 'id = ?',
    whereArgs: [menusId],
  );

   // status for update combo
  final check_ing = await db.query('ingredients', where: 'inventory_id = ?', whereArgs:[menusId]);
  for (final row in check_ing){
    final menuId = row['menu_id'];
    await db.update('menus', {'gift_type': '0'},
    where: 'id = ?',
    whereArgs:[menuId]);
  }

   // status for update end



  return result > 0;
}

static Future<Map<String, dynamic>> get_api_function() async {
  try{
      await getmenu_api();
       await getIng_api();

     return {'message': 'success', };      
  }catch(e){
    print('Error: $e');
     return {'message': 'failed', };   

  }
}



static Future<void> getmenu_api() async {
   final db = await AndroidDatabase.getDatabase();
try {
    List <dynamic> cloud_data = []; 
    final settings = await db.query('settings');
    final setting = settings.isNotEmpty ? settings.first : {};
    final branch_code = setting['branch_code'].toString();


    final uri = Uri.parse('$baseUrl/getData_menu').replace(queryParameters: {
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
                                // 'current_quantity': cloudDate['current_quantity'],
                                // 'quantity': cloudDate['quantity'],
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
                              where: 'is_uuid = ?',
                              whereArgs: [cloud_uuid],
                            ); 

                  }
              }   
            print("✅ Menu Synced ");
        }else{
        print("⚠️ Menu Error ");
         print('${res.body}');
      }
   
      } catch (e, stackTrace) {
        print("⚠️ Menu, Error catch",);
         print('Error: $e');
         print(stackTrace);
      }

  }



static Future<void> getIng_api() async {
   final db = await AndroidDatabase.getDatabase();

    List <dynamic> cloud_data = []; 
    final settings = await db.query('settings');
    final setting = settings.isNotEmpty ? settings.first : {};
    final branch_code = setting['branch_code'].toString();


    final uri = Uri.parse('$baseUrl/getData_Ing').replace(queryParameters: {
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
                        final data_exist = await db.query('ingredients', where: 'is_uuid = ?', whereArgs:[cloud_uuid]);
                         if (data_exist.isEmpty){     
                              final int result = await db.insert('ingredients', {
                              'menu_id': cloudDate['menu_id'],
                              'inventory_id': cloudDate['inventory_id'],
                              'quantity': cloudDate['quantity'],
                              'unit': cloudDate['unit'],
                              'created_at': cloudDate['created_at'],
                              'updated_at': cloudDate['updated_at'],
                              'computed_quantity': cloudDate['computed_quantity'],
                              'is_menu': cloudDate['is_menu'],
                              'is_deleted': cloudDate['is_deleted'],
                              'is_uuid': cloudDate['is_uuid'],
                              'is_sync': 1,

                        },
                     );                   
            
                      }else{

                          final cloud_date = cloudDate['updated_at'];
                            final int result = await db.update(
                              'ingredients',
                              {
                                 'menu_id': cloudDate['menu_id'],
                              'inventory_id': cloudDate['inventory_id'],
                              'quantity': cloudDate['quantity'],
                              'unit': cloudDate['unit'],
                              'created_at': cloudDate['created_at'],
                              'updated_at': cloudDate['updated_at'],
                              'computed_quantity': cloudDate['computed_quantity'],
                              'is_menu': cloudDate['is_menu'],
                              'is_deleted': cloudDate['is_deleted'],
                              'is_uuid': cloudDate['is_uuid'],
                              'is_sync': 1,
                                },
                              where: 'is_uuid = ?',
                              whereArgs: [cloud_uuid],
                            ); 

                  }
              }   
              print("✅ Ingredients Synced ");   
        }else{
          print("⚠️ Ingredients Error ");  
      }
   


  }


  
}
