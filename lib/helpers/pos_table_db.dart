import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:my_app/helpers/database.dart';
import 'package:intl/intl.dart';
import 'package:collection/collection.dart';


import 'package:my_app/helpers/pos_computation_db.dart';


class POSTables_DB {
  static Future<List<Map<String, dynamic>>> get_table() async {
    final db = await AndroidDatabase.getDatabase();
    return db.query('tables', where: 'is_deleted = ?',whereArgs: [0],);
  }





 

 static Future<Map<String, dynamic>?>  ordereditem(dynamic tableID) async {
  
      try{
        final db = await AndroidDatabase.getDatabase();
        final transcheck = await db.query('transactions',
                      where: 'table_id = ? AND status = ? AND order_status != ?',
                      whereArgs: [tableID.toString(), 'UNPAID', 'CANCELLED']);
        final trans = transcheck.isNotEmpty ? transcheck.first : {};
      
            final tranId = trans['id'];
           final ordered = await db.rawQuery('''
              SELECT ordered.*, menus.name AS menu_name
              FROM ordered
              LEFT JOIN menus
                ON menus.id = ordered.menu_id
              WHERE ordered.tran_id = ?
              AND ordered.status != 'CANCELLED'
              ORDER BY ordered.created_at ASC
            ''', [tranId]);
        
      return {'message': 'success',
                'trans': trans,
                'ordered': ordered,
                };
      } catch(e){
        print('error $e');
      return {'message': 'failed',
                'trans': [],
                'ordered': {},};
              }
}




static Future<int?> checkcode(String code) async {
 final db = await AndroidDatabase.getDatabase();

 final check = (await db.query('settings', where: 'code = ?', whereArgs:[code])).firstOrNull;
  if (check != null){
    return 1;
  }
  else {
    return 2;
  }
}





static Future<Map<String, dynamic>?>  updateTableQuantity(int id, String action, dynamic transactionId) async {
try{
      final db = await AndroidDatabase.getDatabase();
      final getsettings = (await db.query('settings')).firstOrNull ?? {};
        if (action == 'remove')
                {
                double r_quantity;
                final getquantity = (await db.query('ordered',
                    where: 'id = ?',
                    whereArgs: [id],)).firstOrNull;     
                       
                  if(getquantity != null){
                  r_quantity = double.tryParse(getquantity['quantity'].toString()) ?? 0.0;
                  final menu_id = int.tryParse(getquantity['cloud_id'].toString()) ?? 0;

                  
                  final checkmunes = (await db.query('menus', where: 'cloud_id = ?', whereArgs:[menu_id])).firstOrNull ?? {};
                    if(checkmunes['is_combo'] == 1){
                    final getIngredients = await db.query('ingredients', where: 'menu_id = ?', whereArgs:[checkmunes['cloud_id']]);
                       for(var ingre in getIngredients){
                            final ingre_quantity = double.tryParse(ingre['quantity'].toString()) ?? 0;

                             final get_ing_menu = (await db.query('menus', where: 'cloud_id = ?', whereArgs:[ingre['inventory_id']])).firstOrNull ?? {};  
                  
                            double ing_servings = 0.0;
                            if(getsettings['is_inv'].toString() == '1'){
                              ing_servings = double.tryParse(checkmunes['servings'].toString()) ?? 0;
                            }else{
                              ing_servings = 0.0;
                            }
                            final ing_orderQuantity = r_quantity  * ingre_quantity;
                            final ing_total_quantity = ing_servings * ing_orderQuantity;

                             await db.rawUpdate('''UPDATE menus
                            SET current_quantity = current_quantity + ?, 
                            quantity = quantity + ?, is_sync = 0 WHERE id = ?''',[ing_total_quantity, ing_total_quantity, get_ing_menu['id']]);

                            // status for update combo
                              final check_ing = await db.query('ingredients', where: 'inventory_id = ?', whereArgs:[ingre['inventory_id']]);
                              for (final row in check_ing){
                                final menuId = row['menu_id'];
                                await db.update('menus', {'gift_type': '0'},
                                where: 'cloud_id = ?',
                                whereArgs:[menuId]);
                              }
                            // status for update end



                            }                          
                    } else{
                            double servings = 0.0;
                            if(getsettings['is_inv'].toString() == '1'){
                              servings = double.tryParse(checkmunes['servings'].toString()) ?? 0;
                            }else{
                              servings = 0.0;
                            }
                            final total_quantity = servings * r_quantity;
                            await db.rawUpdate('''UPDATE menus
                            SET current_quantity = current_quantity + ?, 
                            quantity = quantity + ?, is_sync = 0 WHERE cloud_id = ?''',[total_quantity, total_quantity, menu_id]);
                    }                           
                  }
                    await db.update('ordered',{'status': 'CANCELLED','is_sync': 0},
                    where: 'id = ?',
                    whereArgs: [id],);
                       
                    final orderedcount = (await db.query('ordered',
                          where: 'tran_id = ? AND status != ?',
                          whereArgs: [transactionId, 'CANCELLED'])).firstOrNull ?? {};

                  if (orderedcount.isEmpty){
                      await db.update('transactions',
                      {'order_status': 'CANCELLED','is_sync': 0},
                      where: 'id = ?',
                      whereArgs: [transactionId],);   
                      return {'message': 'sucess'};                          
                    }
                   await AndroidPOS_Computation.computation(transactionId);
                  return {'message': 'sucess'};
              }
             
      else {
              final order = (await db.query('ordered', 
                            where: 'id = ?', 
                            whereArgs: [id])).firstOrNull ?? {};

              final order_id = int.tryParse(order['cloud_id'].toString()) ?? 0;
              // print('oder: $order');
              // print('order_id: $order_id');
              final checkmunes = (await db.query('menus', where: 'cloud_id = ?', whereArgs:[order_id])).firstOrNull ?? {};                
                double servings = 0.0;
                if(getsettings['is_inv'].toString() == '1'){
                servings = double.tryParse(checkmunes['servings'].toString()) ?? 0;
                }else{
                servings = 0.0;
                }
                
              double currentQuantity = double.tryParse(order['quantity'].toString()) ?? 0;
              double result = currentQuantity - 1;
              double currentAmount = 
              (double.tryParse(order['amount'].toString()) ?? 0) -
              (double.tryParse(order['price'].toString()) ?? 0);
                await db.update(
                      'ordered',
                      {'quantity': result,
                      'amount': currentAmount,
                      'is_sync': 0}, 
                      where: 'id = ?',
                      whereArgs: [id],
                      );
              print('-----$checkmunes');
              if(checkmunes['is_combo'] == 1){
              final getIngredients = await db.query('ingredients', where: 'menu_id = ?', whereArgs:[checkmunes['cloud_id']]);
              for(var ingre in  getIngredients){
                  final ingre_quantity = double.tryParse(ingre['quantity'].toString()) ?? 0;

                  final get_ing_menu = (await db.query('menus', where: 'cloud_id = ?', whereArgs:[ingre['inventory_id']])).firstOrNull ?? {};  
                  double ing_servings = 0.0;
                    if(getsettings['is_inv'].toString() == '1'){
                      ing_servings = double.tryParse(checkmunes['servings'].toString()) ?? 0;
                    }else{
                      ing_servings = 0.0;
                    }
                final quantity_return = ingre_quantity * ing_servings;
                await db.rawUpdate('''UPDATE menus SET current_quantity = current_quantity + ?,
                quantity = quantity + ?, is_sync = 0 WHERE id = ?''',[quantity_return, quantity_return, get_ing_menu['id']]);

                  // status for update combo
                    final check_ing = await db.query('ingredients', where: 'inventory_id = ?', whereArgs:[ingre['inventory_id']]);
                    for (final row in check_ing){
                      final menuId = row['menu_id'];
                      await db.update('menus', {'gift_type': '0'},
                      where: 'cloud_id = ?',
                      whereArgs:[menuId]);
                    }

                    // status for update end       
                

              }
              }else{
                await db.rawUpdate('''UPDATE menus SET current_quantity = current_quantity + ?,
                quantity = quantity + ?, is_sync = 0 WHERE cloud_id = ?''',[servings,servings,order_id]);
              }


              await AndroidPOS_Computation.computation(transactionId);
              return {'message': 'sucess'};
        }
    } catch (e){
      print('Error: $e');
      return {'message': 'failed'};
    }


 }





static Future<Map<String, dynamic>?>  savenumberofpax(dynamic numpax, dynamic transactionId) async {
try{
      final db = await AndroidDatabase.getDatabase();
      final updatePax = await db.update('transactions',
                        {'total_customer': numpax,
                        'is_sync': 0 },
                        where: 'id = ?',
                        whereArgs: [transactionId],);
    await AndroidPOS_Computation.computation(transactionId);
    return {'message': 'success'};

  } catch (e){
    print('error: $e');
    return {'message': 'false'};
  }

 }



    static Future <Map<String, dynamic>?> opentable(dynamic tableID) async{ 
    try{
      final db = await AndroidDatabase.getDatabase();
      await db.update('tables',
                {'status': '0'},
                where: 'cloud_id = ?',
                whereArgs: [tableID],
                );
      // final transcheck = (await db.query('transactions',
      //                   where: 'table_id = ?',
      //                   whereArgs: [tableID],)).firstOrNull ?? {};

      // await db.update('transactions',
      //             {'order_status': 'COMPLETED'},
      //             where: 'id = ?',
      //             whereArgs: [transcheck['id']],);


      // await db.update('ordered',
      //                 {'status': 'COMPLETED'},
      //                 where: 'tran_id = ? AND status != ?',
      //                 whereArgs: [transcheck['id'],'CANCELLED'],);


        return {'message': 'success'};
      

      } catch (e){
        print('Error: $e');
        return {'message': 'failed'};
      }











    }



static Future<List<Map<String,dynamic>>> get_available_table()async{
 final db = await AndroidDatabase.getDatabase();
 return await db.query('tables', where: 'status != 1 AND is_deleted != 1');
}







static Future<Map<String,dynamic>> transfer_table_now(selectable, tranid)async{

try{
 final db = await AndroidDatabase.getDatabase();
    final gtable = await db.query('tables', where: 'id= ?', whereArgs:[selectable]);
    final gat_table =  gtable.isNotEmpty ? gtable.first : {};
    final table_cloud_id = gat_table['cloud_id'];

  await db.update('transactions', 
  {'table_id': table_cloud_id},
  where: 'id = ?',
  whereArgs:[tranid]);

  await db.update('tables',
  {'status': 1},
  where: 'cloud_id = ?',
  whereArgs:[table_cloud_id],
  );
  
 await AndroidPOS_Computation.computation(tranid);
 return {'message': 'success'};
}catch(e){
  print('Error: $e');
  return{'message': 'failed'};
}


}




}










