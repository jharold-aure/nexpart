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


class Audit {

  static Future<List<Map<String, dynamic>>> get_staff() async {
  final db = await AndroidDatabase.getDatabase();
  return db.query('staff', where: 'is_deleted = ?',whereArgs: [0], orderBy: 'fname ASC');
}


static Future<Map<String, dynamic>> getMenus() async {
  final db = await AndroidDatabase.getDatabase();

    final menus = await db.query(
      'menus',
      where: 'is_deleted != ? AND is_combo != ? AND is_audit = 1',
      whereArgs: [1, 1],
      orderBy: 'name ASC',
    );
  
    return {
      'message': 'success',
      'menus': menus,
    };
  }




static Future<Map<String, dynamic>> saveAudit(
     int? currentDuty,
     int? nextDuty,
     List<int?> currentOtherDuty,
     List<int?> nextOtherDuty,
     List<Map<String, dynamic>> items
) async {

  try {


  final db = await AndroidDatabase.getDatabase();
  // print('DB SAVE AUDIT');
  // print('currentDuty $currentDuty');
  // print('currentOtherDuty $currentOtherDuty');
  // print('nextDuty $nextOtherDuty');
  // print('nextOtherDuty $nextOtherDuty');
  // print('items $items');


  // return {'message': 'success'};


  final now = DateTime.now();
  final formattedDate = DateFormat('yyyy-MM-dd HH:mm:ss').format(now);
  final userId = globalUserData['cloud_id'].toString();

  final uuid = Uuid();
  String tr_uuid = uuid.v4();


  int lastId = 0; 
  final result = await db.query('transactions',columns: ['id'],
            orderBy: 'id DESC',
            limit: 1,);

        if (result.isNotEmpty) {
            lastId = int.tryParse(result.first['id'].toString()) ?? 0;
        }
  int id =  lastId + 1;
  final date = DateFormat('MMddyyyy').format(DateTime.now());
  final number = 'AIdate-${id.toString().padLeft(7, '0')}';



    final ai_uuid = Uuid();
    String ai_tran_uuid = ai_uuid.v4();
    final new_audit_tranID = await db.insert('menu_audit_transaction',{
    'number': number, 
    'number': 1, 
    'user_id': userId,
    'created_at': formattedDate,
    'updated_at': formattedDate,
    'is_uuid': ai_tran_uuid,
    'is_sync' : 0,
    });


    for (var item in items) {
    final menu_cloud_id = item["cloud_id"];
    double menu_quantity =   (item["quantity"] as num?)?.toDouble() ?? 0.0;
    String menu_name = item["name"];
    double get_quantity = (item["get_quantity"] as num?)?.toDouble() ?? 0.0;
    double act_vs_sys = menu_quantity - get_quantity;
   
    final audit_item_uuid = Uuid();
    String get_audit_item_uuid = audit_item_uuid.v4();

    await db.insert('menu_audit_item',{
    'tran_id': new_audit_tranID, 
    'tran_uuid': ai_tran_uuid, 
    'menu_id': menu_cloud_id, 
    'menu_name': menu_name, 
    'status': 1, 
    'system_quantity': menu_quantity, 
    'actual_quantity': get_quantity, 
    'next_shift_actual': 0.0, 
    'turnover_variance': 0.0, 
    'sys_vs_act': 0.0, 
    'user_id': userId,
    'created_at': formattedDate,
    'updated_at': formattedDate,
    'is_uuid': get_audit_item_uuid,
    'is_sync' : 0,
    });

  }

      Future<void> _savestaff(Map<dynamic,dynamic>staff, int value) async {
              final audit_staff_uuid = Uuid();
              String get_audit_staff_uuid = audit_staff_uuid.v4();
              String staff_name = '${staff['fname']} ${staff['mname']} ${staff['lname']}';
              await db.insert('menu_audit_duty',{
              'tran_id': new_audit_tranID, 
              'tran_uuid': ai_tran_uuid, 
              'staff_id': staff['cloud_id'], 
              'staff_name': staff_name, 
              'type': value, 
              'created_at': formattedDate,
              'updated_at': formattedDate,
              'is_uuid': get_audit_staff_uuid,
              'is_sync' : 0,
        });

        //value 1 = manager current shift
        //value 2 = manager next shift
        //value 3 = other current shift
        //value 4 = other next shift
      }

  

    final duty_1 = currentDuty;
    final staff1 = await db.query('staff', where: 'cloud_id = ?',whereArgs:[duty_1]);
    final get_staff = staff1.isNotEmpty ? staff1.first : {};
    await _savestaff(get_staff, 1);

    final duty_2 = nextDuty;
    final staff2 = await db.query('staff', where: 'cloud_id = ?',whereArgs:[duty_2]);
    final get_staff2 = staff2.isNotEmpty ? staff2.first : {};
    await _savestaff(get_staff2, 2);


    for (final other_duty in currentOtherDuty) {
         if (other_duty == null) { continue; }
        final staff_other = await db.query('staff', where: 'cloud_id = ?',whereArgs:[other_duty]);
        final get_staff_other = staff_other.isNotEmpty ? staff_other.first : {};
        await _savestaff(get_staff_other, 3);
    }

      for (final other_next_duty in nextOtherDuty) {
        if (other_next_duty == null) { continue; }
        final staff_next_other = await db.query('staff', where: 'cloud_id = ?',whereArgs:[other_next_duty]);
        final get_staff_next_other = staff_next_other.isNotEmpty ? staff_next_other.first : {};
        await _savestaff(get_staff_next_other, 4);
    }

      

    return {'message': 'success'};
  }catch(e, stackTrace){
    print('Error: $e');
    print('stackTrace: $stackTrace');
    return {'message': 'failed'};
  }
}


}