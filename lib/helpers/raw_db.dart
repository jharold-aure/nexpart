import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'dart:typed_data';
import 'dart:convert';
import 'package:intl/intl.dart'; // for time format 
import 'package:uuid/uuid.dart'; 
import 'dart:math'; 

import 'package:my_app/helpers/combo_computation_db.dart';
import 'package:my_app/helpers/database.dart';
import '/globals.dart';
import 'package:uuid/uuid.dart';

class MenuDb {


static Future<Map<String, dynamic>> getItem(int itemId) async {
  final db = await AndroidDatabase.getDatabase();
  try{  
    // final data = await db.query('ingredients', where: 'inventory_id = ? AND is_menu = ?', whereArgs:[itemId, 0]);
      final data = await db.rawQuery(
        '''
        SELECT ingredients.*, menus.name AS menu_name
        FROM ingredients
        LEFT JOIN menus
          ON ingredients.menu_id = menus.id
        WHERE ingredients.inventory_id = ?
          AND ingredients.is_menu = ?

        ''',
        [itemId, 0],
      );

    return {'message': 'success',
              'data' : data};
  }catch(e){
    print('Error: $e');
    return {'message': 'faield'};
  }
}


static Future<Map<String, dynamic>> getMenus(int page, {int limit = 20}) async {
  final db = await AndroidDatabase.getDatabase();
  // await Combo.quantity_update();

  final offset = (page - 1) * limit;

  final menus = await db.query(
    'raw_materials',
    where: 'is_deleted != ? AND is_combo != ?',
    whereArgs: [1, 1],
    orderBy: 'name ASC',
    limit: limit,
    offset: offset,
  );

  final countResult = await db.rawQuery('''
    SELECT COUNT(*) as total
    FROM raw_materials
    WHERE is_deleted != 1 AND is_combo != 1
  ''');

  final total = Sqflite.firstIntValue(countResult) ?? 0;

  return {
    'data': menus,
    'total': total,
  };
}

static Future<Map<String, dynamic>> getMenusSearch(String? query) async {
  final db = await AndroidDatabase.getDatabase();

  final getmenus = await db.query(
    'raw_materials',
    where: 'is_deleted = 0 AND is_combo = 0 AND name LIKE ?',
    whereArgs: ['%$query%'],
    orderBy: 'name ASC',
  );

  final menus = getmenus.isNotEmpty ? getmenus : [];

  final totalCount = Sqflite.firstIntValue(await db.rawQuery(
  'SELECT COUNT(*) FROM raw_materials WHERE is_deleted != 1 AND is_combo = 0 AND name LIKE ?',
  ['%$query%'], 
  )) ?? 0;


  return {'menus': menus,
  'total': totalCount,};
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
    String? selectedUnit,

    ) async {
     try{
    final db = await AndroidDatabase.getDatabase();
    String menuname = get_menuname.toLowerCase();
    final check_name = await db.query('raw_materials', where: 'name = ? AND is_deleted != ? AND is_combo = ?', whereArgs: [menuname , 1, 0],);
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
  
    
      await db.insert('raw_materials', {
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
      'unit': selectedUnit,
      'is_hidden': 0,
      'reorder_point': reorderpoint,
      'is_deleted': 0,
      'is_uuid': uuid.v4(),
      'is_sync': 0,
    });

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
  String? selectedUnit,
) async {
  final db = await AndroidDatabase.getDatabase();
  String name = get_menuname.toLowerCase();
  final check_combo_name = (await db.query('raw_materials',where: 'name = ? AND is_combo = ? AND is_deleted = ?', whereArgs:[name, 1, 0])).firstOrNull ?? {};
  final combo_id = check_combo_name['id'];
  
  final check_name = await db.query(
    'raw_materials', where: 'name = ? AND id != ? AND id != ? AND is_deleted = ?',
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
    'category_id': category.toString(),
    'department_id': department.toString(),
    'price': price.toString(),
    'food_cost': acquicost,
    'unit': selectedUnit,
    'reorder_point': reorder,
    'servings': serve,
    'is_sync': 0,
  };

  
  if (imagePath != null && imagePath.isNotEmpty) {
    updateData['image'] = imagePath;
  }

    await db.update(
    'raw_materials',
    updateData,
    where: 'id = ?',
    whereArgs: [id],
  );

    return {'message': 'success'};
}



static Future<bool> addquantity(
  dynamic itemId,
  double getquantity, 
  double get_unitprice, 
  double get_totalprice, 

  
  ) async {
  final db = await AndroidDatabase.getDatabase();

    dynamic userId = globalUserData['id'].toString();
    final now = DateTime.now();
    final formattedDate = DateFormat('yyyy-MM-dd HH:mm:ss').format(now);
    final uuid = Uuid();

    final raw =  await db.query('raw_materials', where: 'id = ?', whereArgs:[itemId]);
    final get_raw = raw.isNotEmpty ? raw.first : {};
    final get_raw_name = get_raw['name'].toString();
    double get_current_quantity = get_raw['quantity'] ?? 0.0 ;
    double quantity_after = getquantity + get_current_quantity; 


  final result = await db.rawUpdate(
    'UPDATE raw_materials SET  current_quantity = current_quantity + ?, quantity = quantity + ?, is_sync = ? WHERE id = ?',
    [getquantity, getquantity, 0, itemId],
  );


    await db.insert('expenses',{
    'name': 'RW - ${get_raw_name}',
    'inv_id': itemId,
    'type': 1,
    'category_id': 1 ,
    'quantity_before': get_current_quantity,
    'quantity': getquantity,
    'quantity_after': quantity_after ,
    'amount': get_unitprice,
    'total_amount': get_totalprice,
    'remarks': 'N/A' ,
    'user_id': userId,
    'is_paid': 1,
    'created_at': formattedDate,
    'updated_at': formattedDate,
    'is_deleted': 0,
    'is_uuid': uuid.v4(),
    'is_sync': 0,
    },);

  return result > 0;
}


static Future<Map<String,dynamic>>wasteQuantity(
  dynamic itemId,
  double getquantity, 
  ) async {
  final db = await AndroidDatabase.getDatabase();
  final check_quantity = (await db.query('raw_materials', where: 'id = ?', whereArgs:[itemId])).firstOrNull ?? {};
  
  final current_quantity = double.tryParse(check_quantity['current_quantity']?.toString() ?? '') ?? 0.0;

  if (getquantity > current_quantity){
  return {'message' : 'error'};
  }
  else{
     final result = await db.rawUpdate(
    'UPDATE raw_materials SET current_quantity = current_quantity - ?, quantity = quantity - ?, is_sync = ? WHERE id = ?',
    [getquantity, getquantity, 0, itemId],);

     // status for update combo
     final check_ing = await db.query('ingredients', where: 'inventory_id = ?', whereArgs:[itemId]);
      for (final row in check_ing){
        final menuId = row['menu_id'];
        await db.update('raw_materials', {'gift_type': '0'},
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
    'raw_materials',
    {'is_deleted': 1,
    'is_sync': 0}, 
    where: 'id = ?',
    whereArgs: [menusId],
  );

   // status for update combo
  final check_ing = await db.query('ingredients', where: 'inventory_id = ?', whereArgs:[menusId]);
  for (final row in check_ing){
    final menuId = row['menu_id'];
    await db.update('raw_materials', {'gift_type': '0'},
    where: 'id = ?',
    whereArgs:[menuId]);
  }

   // status for update end



  return result > 0;
}



    static Future<Map<String, dynamic>> portionQty(
      int itemId,
      int? menu_id,
      double num_rawQt,
      double num_portionQty,
      double current_qty
      ) async {
      final db = await AndroidDatabase.getDatabase();
      try{
        final now = DateTime.now();
        final formattedDate = DateFormat('yyyy-MM-dd HH:mm:ss').format(now);      
        final userId = globalUserData['id'];

        final uuid = Uuid();
           double remaining = current_qty - num_rawQt;
            await db.rawUpdate(
              'UPDATE menus SET  current_quantity = current_quantity + ?, quantity = quantity + ?, is_sync = ? WHERE id = ?',
              [num_portionQty, num_portionQty, 0, menu_id],
            );


            await db.update('raw_materials', {
                    'current_quantity': remaining,
                    'quantity': remaining,
            }, where: 'id = ?',
            whereArgs: [itemId],
            );

            await db.insert('portions',{
              'menu_id' : menu_id,
              'raw_id' : itemId,
              'raw_quantity' : num_rawQt,
              'por_quantity' : num_portionQty,
              'remarks' : '',
              'user_id' : userId,
              'is_uuid' : uuid.v4(),
              'created_at' : formattedDate,
              'is_deleted' : 0,
              'is_sync' : 0,   
            });

          return {'message': 'success'};
      }catch(e){
        print('Error: $e');
        return {'message': 'failed'};
      }


    }
  
}
