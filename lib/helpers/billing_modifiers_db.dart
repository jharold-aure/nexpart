import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'dart:typed_data';
import 'dart:convert';
import 'package:my_app/helpers/database.dart';


import 'package:my_app/helpers/pos_computation_db.dart';

class Billing_modifier_DB{

static Future<Map<String, dynamic>> saveSC(value, transactionId) async {
   final db = await AndroidDatabase.getDatabase();
  try {
    if (transactionId != 0) {  
      await db.update( 'transactions',
         {'sc_percent': value,
          'is_sync': 0,},
        where: 'id = ?',
        whereArgs: [transactionId],
      );

    await AndroidPOS_Computation.computation(transactionId);
      return {'message': 'success'};
    } else {
     
      final check = await db.query('service_charge');
      if (check.isNotEmpty) {    
        await db.update('service_charge',
          {'percent': value},
        );
      } 
      else {   
        await db.insert(
          'service_charge',
          {'percent': value}, 
        );
      }
    }

    return {'message': 'success'};
  } catch (e) {
    print('Something went wrong: $e');
    return {'message': 'failed'};
  }
}





static Future<Map<String, dynamic>> savediscount(value, transactionId) async {
   final db = await AndroidDatabase.getDatabase();
  try {
    if (transactionId != 0) {  
      await db.update( 'transactions',
         {'owner_discount_percent': value,
         'is_sync': 0,},
        where: 'id = ?',
        whereArgs: [transactionId],
      );
      await AndroidPOS_Computation.computation(transactionId);
      return {'message': 'success'};
    } else {   
      final check = await db.query('owner_discount');
      if (check.isNotEmpty) {    
        await db.update('owner_discount',
          {'percent': value},
        );
      } 
      else {   
        await db.insert('owner_discount',
          {'percent': value}, 
        );
      }
    }
    

    return {'message': 'success'};
  } catch (e) {
    print('Something went wrong: $e');
    return {'message': 'failed'};
  }
}



    static Future<Map<String, dynamic>> saveseniordiscount(senior, transactionId) async {
    final db = await AndroidDatabase.getDatabase();
    try {
        if (transactionId != 0) {  
        await db.update( 'transactions',
            {'customer_with_discount': senior,
            'is_sync': 0,},
            where: 'id = ?',
            whereArgs: [transactionId],
        );
      await AndroidPOS_Computation.computation(transactionId);
      return {'message': 'success'};
        } else {   
        final check = await db.query('discount');
        if (check.isNotEmpty) {    
            await db.update('discount',
            {'customer_with_discount': senior},
            );
        } 
        else {   
            await db.insert('discount',
            {'customer_with_discount': senior}, 
            );
        }
        }

        return {'message': 'success'};
    } catch (e) {
        print('Something went wrong: $e');
        return {'message': 'failed'};
    }
    }



static Future<Map<String, dynamic>> settingstax(bool isChecked, String source, dynamic transactionId) async {
  final db = await AndroidDatabase.getDatabase();
  
  dynamic value = '0';
  try{ 
    if(isChecked == true){
       value = '1';
    }
    else{
       value = '0';
    }

  if (source == 'pos'){
      await db.rawUpdate('UPDATE settings SET tax = ?', [value]);
      return {'message': 'success'};
  }
  else {
    final update = await db.update('transactions',{'is_vat': value, 'is_sync': 0,},
      where: 'id = ?',
      whereArgs: [transactionId],
    );
     await AndroidPOS_Computation.computation(transactionId);
    return {'message': 'success'};
  }






  }catch (e){
    print('Something went wrong: $e');
    return {'message': 'failed'};
  }




  
}








}