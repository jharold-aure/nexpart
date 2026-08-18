import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'dart:math';
import 'package:bcrypt/bcrypt.dart';
import 'package:my_app/helpers/database.dart';
import 'package:collection/collection.dart';
import 'package:intl/intl.dart';  // for date

class Zkey_Db {




    static Future<Map<String, dynamic>> getkeyduration() async {
    final db = await AndroidDatabase.getDatabase();
    final result = await db.query('verification_key');
    if (result.isNotEmpty) {
    return Map<String, dynamic>.from(result.first);
    } else {
    return <String, dynamic>{}; // empty map
    }
  }


  
  static Future<Map<String, dynamic>> updatetoken(tokendate) async {
    final db = await AndroidDatabase.getDatabase();
    try{
    await db.update('verification_key',
        {'expired_at': tokendate},);

    return {'message': 'SUCCESS'};
    }catch(e){  
      print('Error: $e');
      return {'message': 'FAILED'};
    }
  }



static Future<Map<String, dynamic>> getzkey() async {
  final db = await AndroidDatabase.getDatabase();


    final checkDate = (await db.query('verification_key')).firstOrNull;
 
      if (checkDate != null) {
        final checkID = checkDate['id'] ?? 0;
        final expiredAtStr = checkDate['expired_at'].toString();
        final expiredAt = DateTime.parse(expiredAtStr);
        final now = DateTime.now();

        if (expiredAt.isBefore(now)) {
          // mark expired if expired
          await db.update(
            'verification_key',
            {'status': 'Expired'},
            where: 'id = ?',
            whereArgs: [checkID],
          );
        }
      }

    final getdata = await db.query( 
        'verification_key',
        // where: "status != ?",
        // whereArgs:['Expired'],
      );


    if(getdata.isNotEmpty){
    return{'message': 'success',
        'getdata': getdata};
    } else{
     return{'message': 'failed'};
    }
}




static Future<bool> saveZKey(
  String token,
  String? companyname, 
  String? companyaddress, 
  String? contactnumber, 
  int? months,
  int? days,
  int? hrs,
  int? mins,
  ) async {
  try {
    final db = await AndroidDatabase.getDatabase();

      final now = DateTime.now();
      DateTime newDate = DateTime(
        now.year,
        now.month + (months ?? 0),
        now.day,
        now.hour,
        now.minute,
        now.second,
      );

     final duration = newDate.add(Duration(
      days: days ?? 0,
      hours: hrs ?? 0,
      minutes: mins ?? 0,
      ));

     final formattedDate = DateFormat('yyyy-MM-dd HH:mm:ss').format(duration);
     final formattedDate2 = DateFormat('yyyy-MM-dd HH:mm:ss').format(now);

    final checkkey = (await db.query('verification_key'));
    if (checkkey.isNotEmpty){
      await db.update('verification_key',
      {'name': token,
       'status': 'Approved',
       'created_at': formattedDate2, 
       'expired_at':formattedDate,});
    }
    else{
    await db.insert(
      'verification_key',
      {'name': token,
      'status':'Approved',
      'created_at':formattedDate2,
      'expired_at':formattedDate,},
      conflictAlgorithm: ConflictAlgorithm.replace, 
    );
    }


   
      String month   = now.month.toString().padLeft(2, '0');
      String day     = now.day.toString().padLeft(2, '0');
      String year    = now.year.toString();  // 4 digits
      String hour    = now.hour.toString().padLeft(2, '0');
      String minute  = now.minute.toString().padLeft(2, '0');
      String second  = now.second.toString().padLeft(2, '0');

      final code = '$month$day$year$hour$minute$second';

      await db.update('settings',
      {
        'name': companyname,
        'address': companyaddress,
        'number': contactnumber,
        'branch_code': code,
      },
      where: 'id = ?',
      whereArgs:[1]);

    return true; 
  } catch (e) {
    print('Error saving token: $e');
    return false; 
  }
}


}