import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:uuid/uuid.dart';
import 'dart:math';
import 'package:my_app/helpers/database.dart';
import 'package:intl/intl.dart';  // for date

import 'package:my_app/helpers/pos_computation_db.dart';
import 'package:my_app/helpers/combo_computation_db.dart';
import '/globals.dart';
class AndroidPOStDb {
  

  static Future<Map<String, dynamic>> getPOS(String userId) async {
    final db = await AndroidDatabase.getDatabase();
    await Combo.quantity_update();
 
    final today = DateTime.now().toIso8601String().substring(0, 10); // yyyy-mm-dd
     // Menus (same as Laravel)

    final getsettings = (await db.query('settings')).firstOrNull ?? {};



    List<Map<String, Object?>> menus = [];


    final cat = await db.query('menu_categories', where: 'is_deleted != 1');
    final cat_data = cat.isNotEmpty ? cat.first : {};
    final cat_id = cat_data['cloud_id'];

    if(getsettings['is_inv'].toString() == '1'){
    menus = await db.query('menus',where: 'current_quantity > 0 AND is_deleted = 0 AND is_combo = 0 AND category_id = ?',whereArgs:[cat_id],orderBy: 'name ASC', limit: 50,);
    //  menus = await db.query('menus',where: 'current_quantity > 0 AND is_deleted = 0',orderBy: 'name ASC',);
    }else{
  //  menus = await db.rawQuery('''
  //           SELECT *, 0.0 AS servings
  //           FROM menus
  //           WHERE is_deleted = 0 AND is_combo = 1
  //           ORDER BY name ASC
  //         ''');

      menus = await db.rawQuery('''
      SELECT *, 0.0 AS servings
      FROM menus
      WHERE is_deleted = 0
        AND is_combo = 0
        AND category_id = ?
        ORDER BY name ASC
        LIMIT 50
      ''', [cat_id]);
      }



    print('menus $menus');

    final orders = await db.query('orders',where: 'cashier = ?',whereArgs: [userId],orderBy: 'name ASC',);
    final tables = await db.query( 'tables',where: 'is_deleted = 0',);
    final category = await db.query('menu_categories',where: 'is_deleted = 0',);

    double paid = 0;
    double unpaid = 0;


    return {
      'menus': menus,
      'orders': orders,
      'tables': tables,
      'category': category,
      'paid': paid.toStringAsFixed(2),
      'unpaid': unpaid.toStringAsFixed(2),
    };
  }



static Future<Map<String, dynamic>> getPOSother(int? catID) async {
 final db = await AndroidDatabase.getDatabase();

  List<Map<String, Object?>> menus = [];
 final getsettings = (await db.query('settings')).firstOrNull ?? {};



  if(getsettings['is_inv'].toString() == '1'){
    
            if(catID == null){
              menus = await db.query('menus',where: 'current_quantity > 0 AND is_deleted = 0 AND is_combo = 0',
              orderBy: 'name ASC', limit: 50,);
            }else{
               menus = await db.query('menus',where: 'current_quantity > 0 AND is_deleted = 0 AND is_combo = 0 AND category_id = ?',
              whereArgs:[catID],orderBy: 'name ASC', limit: 50,);
            }
      
      //  menus = await db.query('menus',where: 'current_quantity > 0 AND is_deleted = 0',orderBy: 'name ASC',);
      }else{

            // menus = await db.rawQuery('''
            //   SELECT *, 0.0 AS servings
            //   FROM menus
            //   WHERE is_deleted = 0 AND is_combo = 1
            //   ORDER BY name ASC
            // ''');

            if (catID == null) {
              menus = await db.rawQuery('''
                SELECT *, 0.0 AS servings
                FROM menus
                WHERE is_deleted = 0
                  AND is_combo = 0
                ORDER BY name ASC
                LIMIT 50
              ''');
            } else {
              menus = await db.rawQuery('''
                SELECT *, 0.0 AS servings
                FROM menus
                WHERE is_deleted = 0
                  AND is_combo = 0
                  AND category_id = ?
                ORDER BY name ASC
                LIMIT 50
              ''', [catID.toString()]);
            }

        }

      return {
      'menus': menus,
    };

}


static Future<Map<String, dynamic>> getPOSotherSearch(String? query) async {
 final db = await AndroidDatabase.getDatabase();

    List<Map<String, Object?>> menus = [];

 final getsettings = (await db.query('settings')).firstOrNull ?? {};
  if(getsettings['is_inv'].toString() == '1'){
    menus = await db.query(
      'menus',
      where: 'current_quantity > 0 AND is_deleted = 0 AND is_combo = 0 AND name LIKE ?',
      whereArgs: ['%$query%'], 
      orderBy: 'name ASC',
    );
    //  menus = await db.query('menus',where: 'current_quantity > 0 AND is_deleted = 0',orderBy: 'name ASC',);
    }else{
  //  menus = await db.rawQuery('''
  //           SELECT *, 0.0 AS servings
  //           FROM menus
  //           WHERE is_deleted = 0 AND is_combo = 1
  //           ORDER BY name ASC
  //         ''');

  
      menus = await db.rawQuery('''
        SELECT *, 0.0 AS servings
        FROM menus
        WHERE is_deleted = 0
          AND is_combo = 0
          AND name LIKE ?
        ORDER BY name ASC
        LIMIT 50
      ''', ['%$query%']);

      }

      return {
      'menus': menus,
    };

}




  

    static Future<Map<String, dynamic>?> orderitem(dynamic menuId, dynamic userId) async {
    final db = await AndroidDatabase.getDatabase();
    
      String generateRandomSlug(int length) {
      const chars = 'abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
      final rand = Random.secure();
      return List.generate(length, (_) => chars[rand.nextInt(chars.length)]).join();
    }
      final menuList  = await db.query('menus',where: 'id = ?', whereArgs: [menuId],);

      if (menuList.isEmpty) return {};
      final menu = Map<String, dynamic>.from(menuList.first);


      final ord = await db.query('orders', where: 'menu_id = ? AND cashier = ?',
        whereArgs: [menuId, userId],
      );

      
        final now = DateTime.now();
        final formattedDate = DateFormat('yyyy-MM-dd HH:mm:ss').format(now);

        double servings = 0.0;
        final getsettings = (await db.query('settings')).firstOrNull ?? {};
         if(getsettings['is_inv'].toString() == '1'){
            servings = (menu['servings'] as num?)?.toDouble() ?? 0.0;
         }else{
            servings =  0.0;
         }
        


        
       

      String orderSlug = generateRandomSlug(60);
          double quantity = 1;
          double price = (menu['price'] as num).toDouble();

         if  (ord.isNotEmpty) {
        
          await db.rawUpdate(
          'UPDATE orders SET quantity = quantity + ?, total_price = total_price + ? WHERE menu_id = ? AND cashier = ?',
          [quantity,price, menuId, userId],
        ); 

          await db.rawUpdate(
          'UPDATE menus SET current_quantity = current_quantity - ? WHERE id = ?',
          [servings, menuId],
        ); 
        }
        else{
         
          double currentStock = ((menu['quantity'] ?? 0) as num).toDouble() - servings;
           await db.insert('orders', {
          'menu_id': menu['id'],
          'name': menu['name'],
          'quantity': quantity,
          'price': menu['price'],
          'food_cost': menu['food_cost'],
          'type': '0',
          'is_pwd': '0',
          'is_gift': menu['is_gift'],
          'gift_amount': menu['gift_amount'],
          'gift_type': menu['gift_type'],
          'total_price': price,
          'current_stock': currentStock,
          'cashier': userId,
          'slug': orderSlug,
          'created_at': formattedDate,
          'updated_at': formattedDate,
          'cloud_id': menu['cloud_id'],
          });

          await db.rawUpdate(
          'UPDATE menus SET current_quantity = current_quantity - ? WHERE id = ?',
          [servings, menuId],
        ); 
        }
     

      return{
        'message': 'success',   
      };
      
    }



  static Future<Map<String, dynamic>?> cart(dynamic userId) async {
  final db = await AndroidDatabase.getDatabase();
  final order = await db.query('orders', where: 'cashier = ?', whereArgs: [userId]);
  final sc = (await db.query('service_charge')).firstOrNull;
  final discount = (await db.query('owner_discount')).firstOrNull;
  final seniordiscount = (await db.query('discount')).firstOrNull;
  final settings = (await db.query('settings')).firstOrNull;

  return {
    'message': 'success',
    'cart': order,
    'sc': sc,
    'discount': discount,
    'seniordiscount': seniordiscount,
    'settings': settings,
  };

  }



  static Future<Map<String, dynamic>?> complementary(dynamic itemId, bool isChecked, String source, dynamic transactionId) async {
  final db = await AndroidDatabase.getDatabase();
  dynamic value = '0';
    try { 
          if(isChecked == true){
            value = '1';
          }
          else{
            value = '0';
          }

    if(source ==  'pos'){
        await db.update( 'orders',{'type': value}, 
        where: 'id = ?',
        whereArgs: [itemId],
      );
      return { 'message': 'success'};
    }

    else {
          final update = await db.update('ordered', {'type': value},
          where: 'id = ?',
          whereArgs:[itemId],);
           await AndroidPOS_Computation.computation(transactionId);
          return { 'message': 'success'};
        }

    }catch (e){
    print('Something went wrong: $e');
    return {'message': 'failed'};
    } 

  }



  static Future<Map<String, dynamic>?> pwdDiscount(dynamic itemId, bool isChecked, String source, dynamic transactionId) async {
  final db = await AndroidDatabase.getDatabase();
  dynamic value = '0';
    try { 
          if(isChecked == true){
            value = '1';
          }
          else{
            value = '0';
          }

    if(source ==  'pos'){
        await db.update( 'orders',{'is_pwd': value}, 
        where: 'id = ?',
        whereArgs: [itemId],
      );
      return { 'message': 'success'};
    }

    else {
          final update = await db.update('ordered', {'is_pwd': value},
          where: 'id = ?',
          whereArgs:[itemId],);
           await AndroidPOS_Computation.computation(transactionId);
          return { 'message': 'success'};
        }

    }catch (e){
    print('Something went wrong: $e');
    return {'message': 'failed'};
    } 

  }




  static Future<Map<String, dynamic>?> updateQuantity(int id, String action, String new_quantity) async {
  final db = await AndroidDatabase.getDatabase();
  final  userId = globalUserData['cloud_id'].toString();
  double quantity = 1;

  
        final orders = await db.query('orders', where: 'id = ?', whereArgs: [id]);
        final getsettings = (await db.query('settings')).firstOrNull ?? {};
  
        if (orders.isEmpty) return {'message': 'order not found'};
        final order = orders.first;
        quantity = double.parse(order['quantity'].toString());

          //----------------------increase------------------
        if (action == 'increase') {
          final check = await db.query('menus', where: 'id = ?', whereArgs: [order['menu_id']]);
          if (check.isEmpty) return {'message': 'menu not found'};
          final menu = check.first;
          double menu_price =  double.parse(menu['price'].toString());


          double  servings =  0.0;
          if(getsettings['is_inv'].toString() == '1'){
           servings =  double.parse(menu['servings'].toString());
          }else{
           servings =  0.0;
          }
          quantity += 1;

        
          if ((menu['current_quantity'] as double) >= servings) {
       
            await db.rawUpdate('UPDATE menus SET current_quantity = current_quantity - ? WHERE id = ?', [servings, menu['id']]);
            double totalprice = quantity * menu_price;
            await db.rawUpdate(
              'UPDATE orders SET quantity = ?, total_price = ? WHERE id = ?',
              [quantity, totalprice, id],
            );
              final orders = await db.query('orders',where: 'cashier = ?',whereArgs: [userId],orderBy: 'name ASC',);
            return {'message': 'success',
            'orders': orders,
            };
          } 
          else {
            return {'message': 'failed'};
          }
        }

   //----------------------decrease------------------
      else if (action == 'decrease') {
        final check = await db.query('menus', where: 'id = ?', whereArgs: [order['menu_id']]);   
        if (check.isEmpty) return {'message': 'menu not found'};
        final menu = check.first;
        double menu_price =  double.parse(menu['price'].toString());



        double  servings =  0.0;
          if(getsettings['is_inv'].toString() == '1'){
           servings =  double.parse(menu['servings'].toString());
          }else{
           servings =  0.0;
          }

        quantity -= 1;
        await db.rawUpdate('UPDATE menus SET current_quantity = current_quantity + ? WHERE id = ?', [servings, menu['id']]);
        double totalprice = quantity * menu_price;

       
        await db.rawUpdate(
          'UPDATE orders SET quantity = ?, total_price = ? WHERE id = ?',
          [quantity, totalprice, id],
        );

          final orders = await db.query('orders',where: 'cashier = ?',whereArgs: [userId],orderBy: 'name ASC',);
        return {'message': 'decrease',
        'orders': orders,};
      }

         else if (action == 'update') {
        try{

                   print('changeQuantity DB | $action  | $new_quantity');
                    double quantity = double.tryParse(new_quantity.toString()) ?? 0.0;
                    final check_orders = await db.query('orders', where: 'id = ?', whereArgs: [id]); 
                    final get_orders =   check_orders.isNotEmpty ? check_orders.first : {};
                    final menu_id = get_orders['menu_id'];
                    double c_quantity =  double.parse(get_orders['quantity'].toString());

                    final check = await db.query('menus', where: 'id = ?', whereArgs: [get_orders['menu_id']]);
                    if (check.isEmpty) return {'message': 'menu not found'};
                    final menu = check.first;
                    double last_quantity =  double.parse(menu['quantity'].toString());

                  
                    double menu_price =  double.parse(get_orders['price'].toString());
                     double totalprice = quantity * menu_price;

     

                    await db.rawUpdate(
                      'UPDATE menus SET current_quantity = current_quantity + ? WHERE id = ?',
                        [c_quantity, menu_id],
                    );

                
                    await db.rawUpdate(
                      'UPDATE menus SET current_quantity = current_quantity - ? WHERE id = ?',
                        [quantity, menu_id],
                    );
          
                    await db.update('orders', {
                              'quantity': quantity,
                              'total_price' : totalprice
                    }, where: 'id = ?', whereArgs: [id]);

                     final orders = await db.query('orders',where: 'cashier = ?',whereArgs: [userId],orderBy: 'name ASC',);
                      return {'message': 'update',
                              'orders': orders,};

            }catch(e){
              return {'message': 'failed'};
              print('Error Updating Quantity: $e');
            }          

       }


  else {
    return {'message': 'failed'};
  }
}



  static Future<Map<String, dynamic>?> deleteItem(String id) async {
    try{
    final db = await AndroidDatabase.getDatabase();
    double quantity = 0.0;

    final getcheck = await db.query('orders', where: 'id = ?', whereArgs:[id]);
     if (getcheck.isEmpty) return {'message': 'menu not found'};
    final check = getcheck.first;

    final getcurrent = await db.query('menus', where: 'id =? ', whereArgs:[check['menu_id']]);
     if (getcurrent.isEmpty) return {'message': 'menu not found'};
    final current = getcurrent.first;


    double servings = 0.0;
    final getsettings = (await db.query('settings')).firstOrNull ?? {};
    if(getsettings['is_inv'].toString() == '1'){
      servings = double.parse(current['servings'].toString()) ?? 0.0;
    }else{
      double servings = 0.0;
    }
   


    double check_quantity = double.parse(check['quantity'].toString()) ?? 0.0;
    double current_quantity = double.parse(current['current_quantity'].toString()) ?? 0.0;

    quantity = (check_quantity*servings) + current_quantity;

    await db.rawUpdate('UPDATE menus SET current_quantity = ? WHERE id = ?',
    [quantity, check['menu_id']]);


    final result = await db.delete('orders', where: 'id = ?', whereArgs:[id]);
     return {'message': 'success'};
    }
      catch (e, stacktrace) {
    print("❗ Exception in deleteItem: $e");
    return {'message': 'delete_failed'}; 
    }

  }

}
