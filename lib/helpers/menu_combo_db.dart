import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'dart:typed_data';
import 'dart:convert';
import 'package:intl/intl.dart'; // for time format 
import 'package:uuid/uuid.dart'; 
import 'dart:math'; 

import 'package:my_app/helpers/database.dart';
import 'package:my_app/helpers/combo_computation_db.dart';

import 'package:http/http.dart' as http;
import 'package:my_app/constants.dart';

class MenuComboDb {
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




  static Future<List<Map<String, dynamic>>> getIngredients(menuId) async {
    final db = await AndroidDatabase.getDatabase();
    return db.query('ingredients', where: 'is_deleted != ? AND menu_id = ?', whereArgs: [1, menuId],);
  }

  // static Future<List<Map<String, dynamic>>> getMenus() async {
  //    final db = await AndroidDatabase.getDatabase();
  //   await Combo.quantity_update();
  //   return db.query('menus', where: 'is_deleted != ?', whereArgs: [1],  orderBy: 'name ASC',);
  // }

static Future<Map<String, dynamic>> getMenus(int page, {int limit = 20}) async {
  final db = await AndroidDatabase.getDatabase();

  // ✅ Run quantity update only if really needed (optional optimization)
  // You can comment this out if it runs too often
  await Combo.quantity_update();

  final offset = (page - 1) * limit;

  // ✅ Run queries in parallel instead of batch (SQLite handles reads concurrently faster)
  final comboQuery = db.rawQuery('''
    SELECT id, name, category_id, department_id, quantity, price, is_combo, cloud_id
    FROM menus
    WHERE is_deleted = 0 AND is_combo = 1
    ORDER BY name ASC
    LIMIT ? OFFSET ?
  ''', [limit, offset]);

  final nonComboQuery = db.rawQuery('''
    SELECT id, name, category_id, department_id, quantity, price, is_combo, cloud_id
    FROM menus
    WHERE is_deleted = 0 AND is_combo = 0
    ORDER BY name ASC
  ''');

  final countQuery = db.rawQuery('''
    SELECT COUNT(*) as total
    FROM menus
    WHERE is_deleted = 0 AND is_combo = 1
  ''');

  // ⚡ Wait for all queries together (parallel)
  final results = await Future.wait([comboQuery, nonComboQuery, countQuery]);

  // ✅ Clean results
  final menus = (results[0] as List).cast<Map<String, dynamic>>();
  final isMenus = (results[1] as List).cast<Map<String, dynamic>>();
  final totalCount = Sqflite.firstIntValue(results[2] as List<Map<String, Object?>>) ?? 0;

  return {
    'data': menus,
    'data2': isMenus,
    'total': totalCount,
  };
}





static Future<Map<String, dynamic>> getMenusSearch(String? query) async {
  final db = await AndroidDatabase.getDatabase();

  final getmenus = await db.query(
    'menus',
    where: 'is_deleted = 0 AND is_combo = 1 AND name LIKE ?',
    whereArgs: ['%$query%'],
    orderBy: 'name ASC',
  );

  final menus = getmenus.isNotEmpty ? getmenus : [];

  final totalCount = Sqflite.firstIntValue(await db.rawQuery(
  'SELECT COUNT(*) FROM menus WHERE is_deleted != 1 AND is_combo = 1 AND name LIKE ?',
  ['%$query%'], 
  )) ?? 0;



  return {'menus': menus,
  'total': totalCount,};
}



  static Future<List<Map<String, dynamic>>> ismenus() async {
     final db = await AndroidDatabase.getDatabase();
    await Combo.quantity_update();
    return db.query('menus', where: 'is_deleted != ? AND is_combo != ?', whereArgs: [1,1],  orderBy: 'name ASC',);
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
    String? selectedType,
    List<Map<String, dynamic>> ingredients,
    ) async {
     try{
     final db = await AndroidDatabase.getDatabase();
    String menuname = get_menuname.toLowerCase();



    final check_name = await db.query('menus', where: 'name = ? AND is_deleted != ? AND is_combo = ?', whereArgs: [menuname , 1, 1],);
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
      'is_combo': 1,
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



    if(selectedType == 'alc'){
      final check_if_exist = (await db.query('menus', where: 'name = ? AND is_combo != ? AND is_deleted != ?', whereArgs:[menuname, 1, 1])).firstOrNull ?? {};

      if (check_if_exist.isNotEmpty){
        final r_uuid = Uuid();
        final get_id = check_if_exist['id'];

            await db.insert('ingredients', {
            'menu_id': menuId,
            'inventory_id': get_id,
            'quantity': 1,
            'is_deleted': 0,
            'created_at': formattedDate,
            'updated_at': formattedDate,
            'is_uuid': r_uuid.v4(),
            'is_sync': 0,
          });   
    }else{
        final slug2 = generateRandomSlug(60);
        final c_uuid = Uuid();
        final d_uuid = Uuid();
            final ing_menuId = await db.insert('menus', {
            'name': menuname,
            'category_id': selectedCategory,
            'department_id': selectedDepartment,
            'current_quantity': getquantity,
            'quantity': getquantity,
            'price': sellingprice.toString(),
            'image': savedImagePath,
            'slug': slug2,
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
            'is_uuid': c_uuid.v4(),
            'is_sync': 0,
          });

      await db.insert('ingredients', {
            'menu_id': menuId,
            'inventory_id': ing_menuId,
            'quantity': 1,
            'is_deleted': 0,
            'created_at': formattedDate,
            'updated_at': formattedDate,
            'is_uuid': d_uuid.v4(),
            'is_sync': 0,
          });   
    }

}else{
      for (var ingredient in ingredients) {
        final ing_uuid = Uuid();
        await db.insert('ingredients', {
          'menu_id': menuId,
          'inventory_id': ingredient['id'],
          'quantity': ingredient['quantity'],
          'is_deleted': 0,
          'created_at': formattedDate,
          'updated_at': formattedDate,
          'is_uuid': ing_uuid.v4(),
          'is_sync': 0,
        });
      }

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

  final check_other_name = (await db.query('menus',where: 'name = ? AND is_combo = ? AND is_deleted = ?', whereArgs:[name, 0, 0])).firstOrNull ?? {};
  final item_id = check_other_name['id'];

    final check_name = await db.query(
      'menus',
      where: 'name = ? AND id != ? AND id != ? AND is_deleted = ?',
      whereArgs: [name, id, item_id, 0],
    );
      print('$check_name');
      if (check_name.isNotEmpty) {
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
    // 'gift_type': '0',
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


//     await db.delete('ingredients',where:'menu_id = ?',whereArgs:[id],);

//     for (var ingredient in ingredients) {
//     print('edit_ing: $ingredient');
//      final ing_uuid = Uuid();  
//       await db.insert('ingredients', {
//         'menu_id': id,
//         'inventory_id': ingredient['id'],
//         'quantity':  ingredient['quantity'],
//         'is_deleted': 0,
//         'created_at': formattedDate,
//         'updated_at': formattedDate,
//         'is_uuid': ing_uuid.v4(),
//         'is_sync': 0,
//       });
//  }



  for (var ingredient in ingredients) {
   
   
    final existing = await db.query(
      'ingredients',
      where: 'menu_id = ? AND inventory_id = ?',
      whereArgs: [id, ingredient['id']],
    );

    if (existing.isNotEmpty) {
      // Update the existing ingredient
      await db.update(
        'ingredients',
        {
          'quantity': ingredient['quantity'],
          'updated_at': formattedDate,
          'is_deleted': 0, // in case it was previously deleted
          'is_sync' : 0,
        },
        where: 'menu_id = ? AND inventory_id = ?',
        whereArgs: [id, ingredient['id']],
      );
    } else {
      // Insert new ingredient
      final ing_uuid = Uuid();
      await db.insert('ingredients', {
        'menu_id': id,
        'inventory_id': ingredient['id'],
        'quantity': ingredient['quantity'],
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
        'ingredients',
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
  return result > 0;
}


static Future<bool> wasteQuantity(
  dynamic itemId,
  double getquantity, 

  
  ) async {
  final db = await AndroidDatabase.getDatabase();
  final result = await db.rawUpdate(
    'UPDATE menus SET current_quantity = current_quantity - ?, quantity = quantity - ?, is_sync = ? WHERE id = ?',
    [getquantity, getquantity, 0, itemId],
  );
  return result > 0;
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
  return result > 0;
}



static Future<Map<String, dynamic>> getIng_api() async {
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
            return {'message': 'success', };      
        }else{
          return {'message': 'failed', };    
      }
   


  }


  
}
