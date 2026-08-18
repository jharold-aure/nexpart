import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:uuid/uuid.dart';
import 'dart:math';
import 'package:bcrypt/bcrypt.dart';
import 'package:intl/intl.dart';

class AndroidDatabasev2 {

  static Future<void> databasev2(Database db) async {
      await db.execute('''
      CREATE TABLE IF NOT EXISTS raw_materials (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT,
        category_id TEXT,
        department_id TEXT,
        current_quantity REAL,
        quantity REAL,
        price REAL,
        image TEXT,
        slug TEXT,
        created_at TEXT,
        updated_at TEXT,
        servings INTEGER,
        is_combo INTEGER,
        is_gift INTEGER,
        gift_amount REAL,
        gift_type TEXT,
        food_cost REAL,
        unit TEXT,
        is_hidden INTEGER,
        reorder_point INTEGER,
        is_deleted INTEGER,
        is_uuid TEXT UNIQUE,
        is_sync INTEGER NOT NULL DEFAULT 0,
        a_column TEXT,
        b_column TEXT,
        c_column TEXT,
        d_column TEXT,
        e_column TEXT
      )
    ''');

      await db.execute('''
      CREATE TABLE IF NOT EXISTS raw_ingredients (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        menu_id INTEGER,
        inventory_id INTEGER,
        quantity REAL,
        unit TEXT,
        created_at TEXT,
        updated_at TEXT,
        computed_quantity REAL,
        is_menu INTEGER,
        is_deleted INTEGER,
        is_uuid TEXT UNIQUE,
        is_sync INTEGER NOT NULL DEFAULT 0,
        a_column TEXT,
        b_column TEXT,
        c_column TEXT,
        d_column TEXT,
        e_column TEXT
      )
    ''');

       await db.execute('''
      CREATE TABLE IF NOT EXISTS raw_categories (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT UNIQUE,
        slug TEXT,
        created_at TEXT,
        updated_at TEXT,
        is_hidden INTEGER,
        is_deleted INTEGER,
        is_uuid TEXT UNIQUE,
        is_sync INTEGER NOT NULL DEFAULT 0,
        a_column TEXT,
        b_column TEXT,
        c_column TEXT,
        d_column TEXT,
        e_column TEXT
      )
    ''');


      await db.execute('''
      CREATE TABLE IF NOT EXISTS portions (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        menu_id INTEGER,
        raw_id INTEGER,
        raw_quantity REAL,
        por_quantity REAL,
        user_id INTEGER,
        is_uuid TEXT UNIQUE,
        remarks TEXT,
        created_at TEXT,
        is_deleted INTEGER,
        is_sync INTEGER NOT NULL DEFAULT 0,
        a_column TEXT,
        b_column TEXT,
        c_column TEXT,
        d_column TEXT,
        e_column TEXT
      )
    ''');

 



  //// expenses migration

      await db.execute(
      'ALTER TABLE expenses RENAME TO expenses_old'
    );

      await db.execute('''
    CREATE TABLE IF NOT EXISTS expenses (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      name TEXT,
      inv_id INTEGER,
      type INTEGER,
      category_id INTEGER,
      quantity_before REAL,
      quantity REAL,
      quantity_after REAL,
      amount REAL,
      total_amount REAL,
      remarks TEXT,
      user_id INTEGER,
      is_paid INTEGER,
      created_at TEXT,
      updated_at TEXT,
      is_deleted INTEGER,
      is_uuid TEXT UNIQUE,
      is_sync INTEGER NOT NULL DEFAULT 0
    )
    ''');

    await db.execute('''
        INSERT INTO expenses (
          id,
          name,
          inv_id,
          type,
          category_id,
          quantity_before,
          quantity,
          quantity_after,
          amount,
          total_amount,
          remarks,
          user_id,
          is_paid,
          created_at,
          updated_at,
          is_deleted,
          is_uuid,
          is_sync
        )
        SELECT
          id,
          name,
          inv_id,
          type,
          category_id,
          quantity_before,
          quantity,
          quantity_after,
          amount,
          total_amount,
          remarks,
          user_id,
          is_paid,
          created_at,
          updated_at,
          is_deleted,
          is_uuid,
          is_sync
        FROM expenses_old
        ''');

        // 4. delete old table
        await db.execute(
          'DROP TABLE expenses_old'
        );

  //// expenses migration end


   }



  //  static Future<void> databasev3(Database db) async {    
  //     // menus add column
  //     await db.execute('ALTER TABLE menus ADD COLUMN cloud_id INTEGER');
  //     await db.execute('ALTER TABLE menu_categories ADD COLUMN cloud_id INTEGER');
  //     await db.execute('ALTER TABLE tables ADD COLUMN cloud_id INTEGER');
  //     await db.execute('ALTER TABLE users ADD COLUMN cloud_id INTEGER');
  //     await db.execute('ALTER TABLE orders ADD COLUMN cloud_id INTEGER');
  //     // menus add column end



  //     // ordered add column
  //     await db.execute('ALTER TABLE ordered ADD COLUMN cloud_id INTEGER');
  //     await db.execute('ALTER TABLE ordered ADD COLUMN tran_uuid TEXT');
  //     // ordered add column end

  // }

  static Future<void> databasev3(Database db) async {
  // menus add column
  try {
    await db.execute('ALTER TABLE menus ADD COLUMN cloud_id INTEGER');
  } catch (e) {
    print('already created');
  }

  try {
    await db.execute('ALTER TABLE menu_categories ADD COLUMN cloud_id INTEGER');
  } catch (e) {
     print('already created');
  }

  try {
    await db.execute('ALTER TABLE tables ADD COLUMN cloud_id INTEGER');
  } catch (e) {
     print('already created');
  }

  try {
    await db.execute('ALTER TABLE users ADD COLUMN cloud_id INTEGER');
  } catch (e) {
     print('already created');
  }

  try {
    await db.execute('ALTER TABLE orders ADD COLUMN cloud_id INTEGER');
  } catch (e) {
     print('already created');
  }

  // ordered add column
  try {
    await db.execute('ALTER TABLE ordered ADD COLUMN cloud_id INTEGER');
  } catch (e) {
     print('already created');
  }

  try {
    await db.execute('ALTER TABLE ordered ADD COLUMN tran_uuid TEXT');
  } catch (e) {
     print('already created');
  }
}




  static Future<void> databasev4(Database db) async {
  // menus add column
  try {
      await db.execute('ALTER TABLE menus ADD COLUMN is_audit INTEGER DEFAULT 0');
    } catch (e) {
      print('menus is_audit created');
    }
    try {
      await db.execute('ALTER TABLE staff ADD COLUMN cloud_id INTEGER');
    } catch (e) {
      print('TABLE cloud_id created');
    }
    try {
      await db.execute('ALTER TABLE position ADD COLUMN cloud_id INTEGER');
    } catch (e) {
      print('position cloud_id created');
    }
}


static Future<void> databasev5(Database db) async{
  try{
    await db.execute('''
    CREATE TABLE IF NOT EXISTS menu_audit_transaction (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      number TEXT,
      status INTEGER NOT NULL DEFAULT 0,
      user_id INTEGER,
      created_at TEXT,
      updated_at TEXT,
      is_uuid TEXT UNIQUE,
      is_sync INTEGER NOT NULL DEFAULT 0,
      is_deleted INTEGER NOT NULL DEFAULT 0
    )
    ''');

      await db.execute('''
    CREATE TABLE IF NOT EXISTS menu_audit_item (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      tran_id INTEGER,
      tran_uuid INTEGER,
      menu_id TEXT,
      menu_name TEXT,
      status INTEGER NOT NULL DEFAULT 0,
      system_quantity REAL,
      actual_quantity REAL,
      next_shift_actual REAL,
      turnover_variance REAL,
      sys_vs_act REAL,
      user_id INTEGER,
      created_at TEXT,
      updated_at TEXT,
      is_uuid TEXT UNIQUE,
      is_sync INTEGER NOT NULL DEFAULT 0,
      is_deleted INTEGER NOT NULL DEFAULT 0
    )
    ''');

      await db.execute('''
    CREATE TABLE IF NOT EXISTS menu_audit_duty (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      tran_id INTEGER,
      tran_uuid INTEGER,
      staff_id INTEGER,
      staff_name TEXT,
      type INTEGER NOT NULL DEFAULT 0,
      created_at TEXT,
      updated_at TEXT,
      is_uuid TEXT UNIQUE,
      is_sync INTEGER NOT NULL DEFAULT 0,
      is_deleted INTEGER NOT NULL DEFAULT 0
    )
    ''');


  }catch(e){
    print('Error Creating database');
  }
}



}
