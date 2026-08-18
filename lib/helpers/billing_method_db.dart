import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:uuid/uuid.dart';
import 'dart:math'; 
import 'package:my_app/helpers/database.dart'; 
import 'package:intl/intl.dart';


import 'package:my_app/helpers/pos_computation_db.dart';

class AndroidBillingMethod {

  static Future<Map<String, dynamic>> paylater(
  dynamic userId,
  String name, 
  String account, 
  String remarks, 
  dynamic selectedTableID,
  dynamic paxCount,

  dynamic selectedDiscount,
  dynamic selectedServiceCharge,
  dynamic selectedsenior,
  dynamic totalAmount,

  dynamic vat,
  dynamic vatExempt,
  dynamic lessVat,
  dynamic vatSales,

  dynamic selectedServerId


  ) async {
    
try{
    final db = await AndroidDatabase.getDatabase();


    // print('selectedTableID : $selectedTableID');
    // return {'message': 'failed'};
    
    String generateRandomSlug(int length) {
      const chars = 'abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
      final rand = Random.secure();
      return List.generate(length, (_) => chars[rand.nextInt(chars.length)]).join();
    }

    final now = DateTime.now();
    final formattedDate = DateFormat('yyyy-MM-dd HH:mm:ss').format(now);


    final setting = await db.query('settings');
    final settingstax = setting.isNotEmpty ? setting.first : {};
    final isVat = settingstax['tax'].toString() ?? '0';

    

    final discount = await db.query('discount');
    final discountRow = discount.isNotEmpty ? discount.first : {}; // senior discount
    final custumeriwthdiscount = int.tryParse(discountRow['customer_with_discount'].toString()) ?? 0;

    final sc = await db.query('service_charge');
    final scRow = sc.isNotEmpty ? sc.first : {};
    final scPercent = int.tryParse(scRow['percent'].toString()) ?? 0;
    
// percent value 


    final ownerdiscount = await db.query('owner_discount');
    final ownerdiscountRow = ownerdiscount.isNotEmpty ? ownerdiscount.first : {};
    final ownerPercent = int.tryParse(ownerdiscountRow['percent'].toString()) ?? 0;
    final getsettings = (await db.query('settings')).firstOrNull ?? {};


    final type = (selectedTableID == '1') ? 'TAKE OUT' : 'DINE-IN';
    final uuid = Uuid();
    String tr_uuid = uuid.v4(); // 5/31

    final gtable = await db.query('tables', where: 'id= ?', whereArgs:[selectedTableID]);
    final gat_table =  gtable.isNotEmpty ? gtable.first : {};
    final table_cloud_id = gat_table['cloud_id'];

     int? tran_id;

        
       final tran = (await db.query(
          'transactions',
          where: 'table_id = ? AND order_status NOT IN (?, ?)',
          whereArgs: [table_cloud_id.toString(), 'CANCELLED', 'COMPLETED'],
          orderBy: 'id DESC',
          limit: 1,
        )).firstOrNull ?? <String, dynamic>{};

          if (tran.isNotEmpty) {
            tran_id = int.tryParse(tran['id'].toString()) ?? 0;
          }

        else{
            final result = await db.query(
            'transactions',
            columns: ['id'],
            orderBy: 'id DESC',
            limit: 1,
            );
            int lastId = 0; 

            
            if (result.isNotEmpty) {
              lastId = int.tryParse(result.first['id'].toString()) ?? 0;
            }
            int id =  lastId + 1;
              final date = DateFormat('MMddyyyy').format(DateTime.now());
              final number = '$date-${id.toString().padLeft(7, '0')}';
            


          final tranSlug = await (() async {
            while (true) {
                final slug = generateRandomSlug(60);
                final check = await db.query('transactions', where: 'slug = ?', whereArgs: [slug]);
                if (check.isEmpty) return slug;
            }
            })();

        
           final newtranID = await db.insert('transactions',{
            'number': number, 
            'total': totalAmount,
            'payor_name': name,
            'payor_number': account,
            'type': type,

            'is_vat': isVat,
            'order_remarks': remarks,
            'table_id': table_cloud_id,
            'status': 'UNPAID',
            'order_status': 'PREPARING',
            'cashier': userId,
            'slug': tranSlug,

            'customer_with_discount': custumeriwthdiscount,
            'total_customer': paxCount,
            'pwd_amount': selectedsenior.toInt(),
            'sc_amount': selectedServiceCharge.toInt(),
            'sc_percent': scPercent,
            'owner_discount_percent': ownerPercent,
            'owner_discount_value': selectedDiscount.toInt(),

            'lessVatDeduction': lessVat,
            'vatExemptSales': vatExempt,
            'vatSales': vatSales,
            'vat': vat,
            'staff_id': selectedServerId,
             'created_at': formattedDate,
             'updated_at': formattedDate,
             'is_uuid': tr_uuid,
             'is_sync' : 0,
           });

              tran_id = int.tryParse(newtranID.toString()) ?? 0;
              print('trasaction: id: $tran_id');
        }



            final orders = await db.query('orders',
            where: 'cashier = ?',
            whereArgs: [userId.toString()],);
            print('Orders count: ${userId}');
            print('Orders count: ${orders.length}');



           for (final order in orders) {
            final orderSlug = await (() async {
              while (true) {
                final slug = generateRandomSlug(60);
                final check = await db.query('ordered', where: 'slug = ?', whereArgs: [slug]);
                if (check.isEmpty) return slug;
              }
            })();

              final subtotal = double.tryParse(order['price']?.toString() ?? '0') ?? 0.0;

              final pax = int.tryParse(paxCount?.toString() ?? '0') ?? 0;
               final customerDiscount = int.tryParse(discountRow['customer_with_discount']?.toString() ?? '0') ?? 0;
            double discount = 0;
            if (pax > 0) {
                final double x = subtotal / pax;
                final double y = 0.2 * customerDiscount;
                discount = x - y;
              }
            final scVal = ((scPercent / 100) * subtotal).toInt();
            final ordered_uuid = Uuid();

            await db.insert('ordered', {
              'tran_id': tran_id,
              'menu_id': order['menu_id'],
              'quantity': order['quantity'],
              'price': order['price'],
              'amount': order['total_price'],
              'discount_amount': discount.toInt(),
              'service_charge': scVal,
              'food_cost': order['food_cost'],
              'is_gift': order['is_gift'],
              'gift_amount': order['gift_amount'],
              'gift_type': order['gift_type'],
              'type': order['type'],
              'is_pwd': order['is_pwd'],
              'status': 'PREPARING',
              'slug': orderSlug,
              'created_at': order['created_at'],
              'updated_at': order['updated_at'],
              'is_uuid': ordered_uuid.v4(),
              'is_sync': 0,
              'cloud_id': order['cloud_id'], 
              'tran_uuid': tr_uuid,
            });

            

            // update stock
            final currentmenu = await db.query(
              'menus',
              where: 'id = ?',
              whereArgs: [order['menu_id']],
            );
            final thismenu = currentmenu.isNotEmpty ? currentmenu.first : {};

            if(thismenu['is_combo'] == 1){
                    final getIngredients = await db.query('ingredients', where: 'menu_id = ?', whereArgs: [thismenu['cloud_id']]);
                    for(var ingre in getIngredients){
                        final get_ing_menu = (await db.query('menus', where: 'cloud_id = ?', whereArgs:[ingre['inventory_id']])).firstOrNull ?? {};                     
                        final ing_currentQuantity = double.tryParse(get_ing_menu['quantity'].toString()) ?? 0;
                          final ing_currentQuantity_2 = double.tryParse(get_ing_menu['current_quantity'].toString()) ?? 0;
                        double ing_servings = 0.0;
                        if(getsettings['is_inv'].toString() == '1'){
                          ing_servings = double.parse(get_ing_menu['servings'].toString()) ?? 0.0;
                        }else{
                          ing_servings = 0.0;
                        }
                          final ing_orderQuantity = (double.tryParse(order['quantity'].toString()) ?? 0)  * (double.tryParse(ingre['quantity'].toString()) ?? 0);
                          final ing_lessquantity = ing_servings * ing_orderQuantity;
                          double result = ing_currentQuantity - ing_lessquantity;
                           double result2 = ing_currentQuantity_2 - ing_lessquantity;
                          print('combo -----$result');
                              await db.update(
                              'menus',
                              {'quantity': result,
                               'current_quantity': result2,
                              'is_sync': 0},
                              where: 'id = ?',
                              whereArgs: [get_ing_menu['id']],
                            );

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

                final currentmenu2 = await db.query(
                  'menus',
                  where: 'id = ?',
                  whereArgs: [order['menu_id']],
                );
                final thismenu2 = currentmenu2.isNotEmpty ? currentmenu2.first : {};

                  final currentQuantity = double.tryParse(thismenu2['quantity'].toString()) ?? 0;
                   print('not combo currentQuantity -----$currentQuantity ');
                  double servings = 0.0;
                  if(getsettings['is_inv'].toString() == '1'){
                    servings = double.parse(thismenu['servings'].toString()) ?? 0.0;
                  }else{
                    servings = 0.0;
                  }
                  

                  final orderQuantity = double.tryParse(order['quantity'].toString()) ?? 0;
                  final lessquantity = servings * orderQuantity;
                  double result2 = currentQuantity - lessquantity;

                    print('not combo -----$result2 ');
                    await db.update(
                      'menus',
                      {'quantity': result2,
                      'is_sync': 0},
                      where: 'id = ?',
                      whereArgs: [order['menu_id']],
                    );          
             }
                await db.delete('orders',
                where: 'id = ?',
                whereArgs: [order['id']],
                );
         
          }


      
        await db.update('tables', {'status': 1,'is_sync': 0},
        where: 'id = ?',
        whereArgs: [selectedTableID]);
        await db.update('discount', {
        'customer_with_discount': 0,
        'total_customer': 0,
        });
        await db.update('settings', {'tax': 0});

        await AndroidPOS_Computation.computation(tran_id);
        return {'message': 'success'};




} catch (e) {
  print('Caught error: $e');
  return {'message': 'failed'};
}
 }

      









static Future<Map<String, dynamic>> paynow(
  dynamic userId,
  dynamic selectedTableID,
  dynamic selectedDiscount,
  dynamic selectedServiceCharge,
  dynamic selectedsenior,
  dynamic totalAmount,
  dynamic paxCount,

  dynamic vat,
  dynamic vatExempt,
  dynamic lessVat,
  dynamic vatSales,

  dynamic selectedServerId,

  String name, 
  String account, 
  String remarks, 
  
  dynamic mop,
  dynamic paidAmount


  ) async {
    
try{
    final db = await AndroidDatabase.getDatabase();
    
    String generateRandomSlug(int length) {
      const chars = 'abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
      final rand = Random.secure();
      return List.generate(length, (_) => chars[rand.nextInt(chars.length)]).join();
    }

    final now = DateTime.now();
    final formattedDate = DateFormat('yyyy-MM-dd HH:mm:ss').format(now);


    final setting = await db.query('settings');
    final settingstax = setting.isNotEmpty ? setting.first : {};
    final isVat = settingstax['tax'].toString() ?? '0';
    

    final discount = await db.query('discount');
    final discountRow = discount.isNotEmpty ? discount.first : {}; // senior discount
    final custumeriwthdiscount = int.tryParse(discountRow['customer_with_discount'].toString()) ?? 0;

    final sc = await db.query('service_charge');
    final scRow = sc.isNotEmpty ? sc.first : {};
    final scPercent = int.tryParse(scRow['percent'].toString()) ?? 0;
    
// percent value 


    final ownerdiscount = await db.query('owner_discount');
    final ownerdiscountRow = ownerdiscount.isNotEmpty ? ownerdiscount.first : {};
    final ownerPercent = int.tryParse(ownerdiscountRow['percent'].toString()) ?? 0;


    final type = (selectedTableID == '1') ? 'TAKE OUT' : 'DINE-IN';
    final getsettings = (await db.query('settings')).firstOrNull ?? {};
    final pay_uuid = Uuid();  // 5/31

    final gtable = await db.query('tables', where: 'id= ?', whereArgs:[selectedTableID]);
    final gat_table =  gtable.isNotEmpty ? gtable.first : {};
    final table_cloud_id = gat_table['cloud_id'];

    String tr_uuid = pay_uuid.v4();
    int? tran_id;
       
            final result = await db.query(
            'transactions',
            columns: ['id'],
            orderBy: 'id DESC',
            limit: 1,
            );
            
            int id = result.isNotEmpty ? (result.first['id'] as int) + 1 : 1;
            final date = DateFormat('MMddyyyy').format(DateTime.now());
            final number = '$date-${id.toString().padLeft(7, '0')}';


          final tranSlug = await (() async {
            while (true) {
                final slug = generateRandomSlug(60);
                final check = await db.query('transactions', where: 'slug = ?', whereArgs: [slug]);
                if (check.isEmpty) return slug;
            }
            })();
            
            final newtranID = await db.insert('transactions',{
             'number': number, 
            'total': totalAmount,
            'payor_name': name,
            'payor_number': account,
            'type': type,

            'mode_of_payment': mop,
            'amount': paidAmount,

            'is_vat': isVat,
            'order_remarks': remarks,
            'table_id': table_cloud_id,
            'status': 'PAID',
            'order_status': 'COMPLETED',
            'cashier': userId,
            'slug': tranSlug,

            'customer_with_discount': custumeriwthdiscount,
            'total_customer': paxCount,
            'pwd_amount': selectedsenior.toInt(),
            'sc_amount': selectedServiceCharge.toInt(),
            'sc_percent': scPercent,
            'owner_discount_percent': ownerPercent,
            'owner_discount_value': selectedDiscount.toInt(),

            'lessVatDeduction': lessVat,
            'vatExemptSales': vatExempt,
            'vatSales': vatSales,
            'vat': vat,
            'staff_id': selectedServerId,
            'created_at': formattedDate,
            'updated_at': formattedDate,
            'is_uuid': tr_uuid,
            'is_sync': 0,
           });

              tran_id = newtranID;
               print('trasaction: id: $tran_id');
                 print('formattedDate: id: $formattedDate');
   



        final orders = await db.query('orders',
        where: 'cashier = ?',
        whereArgs: [userId],);

            orders.forEach((order) async {

            final orderSlug = await (() async {
            while (true) {
                final slug = generateRandomSlug(60);
                final check = await db.query('ordered', where: 'slug = ?', whereArgs: [slug]);
                if (check.isEmpty) return slug;
            }
            })();

        
            final subtotal = double.tryParse(order['price']?.toString() ?? '0') ?? 0.0;
            final pax = int.tryParse(paxCount?.toString() ?? '0') ?? 0;
            final customerDiscount = int.tryParse(discountRow['customer_with_discount']?.toString() ?? '0') ?? 0;


           double discount = 0;
              if (pax > 0) {
                final double x = subtotal / pax;
                final double y = 0.2 * customerDiscount;
                discount = x - y;
              }
            final scVal = ((scPercent / 100) * subtotal).toInt();
            final payordered_uuid = Uuid();


            await db.insert('ordered',{
            'tran_id': tran_id, // your transaction ID
            'menu_id': order['menu_id'],
            'quantity': order['quantity'],
            'price': order['price'],
            'amount': order['total_price'],
            'discount_amount': discount.toInt(),
            'service_charge': scVal,
            'food_cost': order['food_cost'],
            'is_gift': order['is_gift'],
            'gift_amount': order['gift_amount'],
            'gift_type': order['gift_type'],
            'type': order['type'],
            'is_pwd': order['is_pwd'],
            'status': 'COMPLETED',
            'slug': orderSlug,
            'created_at': formattedDate,
            'updated_at': formattedDate,
            'is_uuid': payordered_uuid.v4(),
            'is_sync': 0,
            'tran_uuid': tr_uuid,
            'cloud_id': order['cloud_id'], 
            });
            

            final currentmenu = await db.query(
              'menus',
              where: 'id = ?',
              whereArgs: [order['menu_id']],
            );
            final thismenu = currentmenu.isNotEmpty ? currentmenu.first : {};

            if(thismenu['is_combo'] == 1){
                    final getIngredients = await db.query('ingredients', where: 'menu_id = ?', whereArgs:[thismenu['cloud_id']]);
                    for(var ingre in getIngredients){
                        final get_ing_menu = (await db.query('menus', where: 'cloud_id = ?', whereArgs:[ingre['inventory_id']])).firstOrNull ?? {};                     
                        final ing_currentQuantity = double.tryParse(get_ing_menu['quantity'].toString()) ?? 0;
                        final ing_currentQuantity_2 = double.tryParse(get_ing_menu['current_quantity'].toString()) ?? 0;

                        double ing_servings = 0.0;
                        if(getsettings['is_inv'].toString() == '1'){
                          ing_servings = double.parse(get_ing_menu['servings'].toString()) ?? 0.0;
                        }else{
                          ing_servings = 0.0;
                        }
                          final ing_orderQuantity = (double.tryParse(order['quantity'].toString()) ?? 0)  * (double.tryParse(ingre['quantity'].toString()) ?? 0);
                          final ing_lessquantity = ing_servings * ing_orderQuantity;
                          double result = ing_currentQuantity - ing_lessquantity;
                           double result2 = ing_currentQuantity_2 - ing_lessquantity;

                              await db.update(
                              'menus',
                              {'quantity': result,
                              'current_quantity': result2,
                              'is_sync': 0},
                              where: 'id = ?',
                              whereArgs: [get_ing_menu['id']],
                            );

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
                final currentmenu2 = await db.query(
                  'menus',
                  where: 'id = ?',
                  whereArgs: [order['menu_id']],
                );
                final thismenu2 = currentmenu2.isNotEmpty ? currentmenu2.first : {};


                  final currentQuantity = double.tryParse(thismenu2['quantity'].toString()) ?? 0;
                  double servings = 0.0;
                  if(getsettings['is_inv'].toString() == '1'){
                    servings = double.parse(thismenu['servings'].toString()) ?? 0.0;
                  }else{
                    servings = 0.0;
                  }
                  

                  final orderQuantity = double.tryParse(order['quantity'].toString()) ?? 0;
                  final lessquantity = servings * orderQuantity;
                  double result2 = currentQuantity - lessquantity;

                  await db.update(
                    'menus',
                    {'quantity': result2,
                    'is_sync': 0},
                    where: 'id = ?',
                    whereArgs: [order['menu_id']],
                  );          
             }
                await db.delete('orders',
                where: 'id = ?',
                whereArgs: [order['id']],
                );


        });

        await db.update('tables', {'status': 1,'is_sync': 0},
        where: 'id = ?',
        whereArgs: [selectedTableID]);
      
        await db.update('discount', {
        'customer_with_discount': 0,
        'total_customer': 0,
        });
        await db.update('settings', {'tax': 0});
        
        return {'message': 'success'};

}catch (e) {
  print('Caught error: $e');
  return {'message': 'failed'};
}
        }

      






    static Future<Map<String, dynamic>?> savepayments(
      dynamic userid,
      dynamic selectedTableID,
      dynamic totalAmount,
      dynamic transactionId,
      dynamic paidAmount,
      dynamic mopLabel,
    ) async {
    try{

       final db = await AndroidDatabase.getDatabase();

        await db.update('transactions',
                      {'mode_of_payment': mopLabel,
                      'amount': paidAmount,
                      'status': 'PAID',
                      'order_status': 'COMPLETED',
                      'is_sync': 0},
                      where: 'id = ?',
                      whereArgs: [transactionId],);

          await db.update('tables',
                  {'status': 0,
                  'is_sync': 0},
                  where: 'id = ?',
                  whereArgs: [selectedTableID],);          

          await db.update('ordered',
                      {'status': 'COMPLETED',
                      'is_sync': 0},
                  where: 'tran_id = ? AND status != ?',
                  whereArgs: [transactionId, 'CANCELLED']);          

          return {'message': 'message'};

    } catch (e){
      print('Error: $e');
      return {'message': 'failed'};
    }
    }

}