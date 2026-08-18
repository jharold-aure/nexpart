import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:uuid/uuid.dart';
import 'dart:math';
import 'package:bcrypt/bcrypt.dart';
import 'package:intl/intl.dart';
import 'dart:math';
import 'package:uuid/uuid.dart';


class AndroidDatabase {



static Future<Database> _db() async {
    final path = join(await getDatabasesPath(), 'pos.db');
    final db = await openDatabase(
    path,
    version: 1,
  );
    //menus
    String generateRandomSlug(int length) {
        const chars = 'abcdefghijklmnopqrstuvwxyz0123456789';
        final rand = Random();
        return List.generate(length, (_) => chars[rand.nextInt(chars.length)]).join();
      }

  final hashedPassword = BCrypt.hashpw('admin123', BCrypt.gensalt());
    final now = DateTime.now();
    final formattedDate = DateFormat('yyyy-MM-dd HH:mm:ss').format(now);
    final slug = generateRandomSlug(60);



  //________________________________________________________//


  // ingredients not sync
        await db.execute('''
        CREATE TABLE IF NOT EXISTS ingredients (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          menu_id INTEGER,
          inventory_id INTEGER,
          quantity REAL,
          unit TEXT,
          created_at TEXT,
          updated_at TEXT,
          computed_quantity	REAL,
          is_menu INTEGER,
          is_deleted INTEGER,
          is_uuid TEXT UNIQUE,
          is_sync INTEGER NOT NULL DEFAULT 0
        )
      ''');
  // ingredients end

    
     await db.execute('''
    CREATE TABLE IF NOT EXISTS menus (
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
      is_sync INTEGER NOT NULL DEFAULT 0
      
    )
    ''');
 
    final cmenus_uuid = Uuid();
    final cmenuexist = await db.query('menus', where: 'is_combo = 1');
    if (cmenuexist.isEmpty) {
    final menu_id =  await db.insert('menus', {
        'name': 'coke',
        'category_id': '1',
        'department_id': '1',
        'current_quantity': 0.0,
        'quantity': 0.0,
        'price': 120.00,
        'image': null,
        'slug': slug,
        'created_at': formattedDate,
        'updated_at': formattedDate,
        'servings': 1,
        'is_combo': 1,
        'is_gift': 0,
        'gift_amount': 0.0,
        'gift_type': '',
        'food_cost': 0.00,
        'unit': 'pcs',
        'is_hidden': 0,
        'reorder_point': 1,
        'is_deleted': 0,
        'is_uuid': cmenus_uuid.v4(),
        'is_sync': 0,
      },
      conflictAlgorithm: ConflictAlgorithm.ignore,
      );
   

    final i_slug = generateRandomSlug(60);
    final menus_uuid = Uuid();
    final menuexist = await db.query('menus', where: 'is_combo != 1');
    if (menuexist.isEmpty) {
     final inv_id = await db.insert('menus', {
        'name': 'coke',
        'category_id': '1',
        'department_id': '1',
        'current_quantity': 50.0,
        'quantity': 50.0,
        'price': 0.00,
        'image': null,
        'slug': i_slug,
        'created_at': formattedDate,
        'updated_at': formattedDate,
        'servings': 1,
        'is_combo': 0,
        'is_gift': 0,
        'gift_amount': 0.0,
        'gift_type': '',
        'food_cost': 0.00,
        'unit': 'pcs',
        'is_hidden': 0,
        'reorder_point': 1,
        'is_deleted': 0,
        'is_uuid': menus_uuid.v4(),
        'is_sync': 0,
      },
      conflictAlgorithm: ConflictAlgorithm.ignore,
      );
  

    final i_uuid = Uuid();
    final ing_exist = await db.query('ingredients');
    if (ing_exist.isEmpty) {
     await db.insert('ingredients', {
            'menu_id': menu_id,
            'inventory_id': inv_id,
            'quantity': 1,
            'is_deleted': 0,
            'created_at': formattedDate,
            'updated_at': formattedDate,
            'is_uuid': i_uuid.v4(),
            'is_sync': 0,
          });   
    }
  }
}
  //________________________________________________________//
       // orders
      await db.execute('''
          CREATE TABLE IF NOT EXISTS orders (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            menu_id TEXT NOT NULL,
            name TEXT NOT NULL,
            quantity TEXT NOT NULL,
            price TEXT NOT NULL,
            total_price TEXT NOT NULL,
            current_stock TEXT NOT NULL,
            food_cost REAL NOT NULL,
            is_gift INTEGER NOT NULL,
            gift_amount REAL DEFAULT 0.00,
            gift_type TEXT,
            cashier TEXT NOT NULL,
            slug TEXT NOT NULL,
            type INTEGER NOT NULL,
            is_pwd INTEGER NOT NULL DEFAULT 0,
            created_at TEXT,
            updated_at TEXT,
            is_sync INTEGER NOT NULL DEFAULT 0
          )
        ''');
      //________________________________________________________//
        // table
        await db.execute('''
        CREATE TABLE IF NOT EXISTS tables (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          name TEXT NOT NULL,
          status TEXT NOT NULL DEFAULT '0',
          slug TEXT NOT NULL,
          created_at TEXT,
          updated_at TEXT,
          is_deleted INTEGER,
          is_uuid TEXT UNIQUE,
          is_sync INTEGER NOT NULL DEFAULT 0
        )
      ''');
        final table_uuid = Uuid();
        final tableexist = await db.query('tables');
         if (tableexist.isEmpty) {
        await db.insert('tables', {
          'name': 'Take-Out',
          'status': '0',
          'slug': slug,
          'created_at': formattedDate,
          'updated_at': formattedDate,
          'is_deleted': 0,
          'is_uuid': table_uuid.v4(),
          'is_sync': 0,
           },
        );
      }
  //________________________________________________________//

  //________________________________________________________//

      // category
        await db.execute('''
        CREATE TABLE IF NOT EXISTS menu_categories (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          name TEXT UNIQUE,
          slug TEXT,
          created_at TEXT,
          updated_at TEXT,
          is_hidden INTEGER,
          is_deleted INTEGER,
          is_uuid TEXT UNIQUE,
          is_sync INTEGER NOT NULL DEFAULT 0
        )
      ''');

        final menu_category_uuid = Uuid();
        final categoryexist = await db.query('menu_categories');
         if (categoryexist.isEmpty) {
        await db.insert('menu_categories',{
          'name': 'drinks',
          'slug': slug,
          'created_at': formattedDate,
          'updated_at': formattedDate,
          'is_hidden': 0,
          'is_deleted': 0,
          'is_uuid': menu_category_uuid.v4(),
          'is_sync': 0,
           },
             conflictAlgorithm: ConflictAlgorithm.ignore,
        );
      }
       // category end

  //________________________________________________________//

       await db.execute('''
        CREATE TABLE IF NOT EXISTS service_charge (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          percent INTEGER
        )
      ''');

      await db.execute('''
        CREATE TABLE IF NOT EXISTS owner_discount (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          percent INTEGER
        )
      ''');

       await db.execute('''
        CREATE TABLE IF NOT EXISTS owner_discount (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          percent INTEGER
        )
      ''');

      await db.execute('''
        CREATE TABLE IF NOT EXISTS discount (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          customer_with_discount TEXT,
          total_customer TEXT,
          created_at TEXT,
          updated_at TEXT
        )
      ''');

     
 //________________________________________________________//
      await db.execute('''
      CREATE TABLE IF NOT EXISTS staff (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      fname TEXT NOT NULL,
      mname TEXT NOT NULL,
      lname TEXT NOT NULL,
      sec_id TEXT NOT NULL,
      position_id INTEGER NOT NULL,
      salary REAL NOT NULL DEFAULT 0.00,
      slug TEXT NOT NULL,
      created_at TEXT DEFAULT NULL,
      updated_at TEXT DEFAULT NULL,
      is_deleted INTEGER NOT NULL DEFAULT 0,
      is_uuid TEXT UNIQUE,
      is_sync INTEGER NOT NULL DEFAULT 0
        )
      ''');

    final staff_uuid = Uuid();
    final staffexist = await db.query('staff');
            if (staffexist.isEmpty) {
            await db.insert('staff', {
              'fname': 'Name', 
              'mname': 'Middle Name',
              'lname': 'Last Name',
              'sec_id': '1234',
              'position_id': 1,
              'salary': 650.00,
              'slug': slug,
              'created_at': formattedDate,
              'updated_at': formattedDate,
              'is_deleted': 0,
              'is_uuid': staff_uuid.v4(),
              'is_sync': 0,
              },
            );
          }
 //________________________________________________________//


 //________________________________________________________//
         await db.execute('''
        CREATE TABLE IF NOT EXISTS position (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          name TEXT NOT NULL,
          slug TEXT NOT NULL,
          created_at TEXT,
          updated_at TEXT,
          is_deleted INTEGER,
          is_uuid TEXT UNIQUE,
          is_sync INTEGER NOT NULL DEFAULT 0
        )
      ''');


       final position_uuid = Uuid();
       final positionexist = await db.query('position');
         if (positionexist.isEmpty) {
        await db.insert('position', {
          'name': 'Staff', 
          'slug': slug,
          'created_at': formattedDate,
          'updated_at': formattedDate,
          'is_deleted': 0,
          'is_uuid': position_uuid.v4(),
          'is_sync': 0,
           },
        );
      }
 //________________________________________________________//

         await db.execute('''
        CREATE TABLE IF NOT EXISTS transactions (
         id INTEGER PRIMARY KEY AUTOINCREMENT,
            number TEXT NOT NULL,
            total TEXT NOT NULL,
            mode_of_payment TEXT,
            amount TEXT,
            sc_amount REAL DEFAULT 0.00,
            sc_percent INTEGER DEFAULT 0,
            pwd_amount TEXT,
            customer_with_discount TEXT,
            total_customer TEXT,
            owner_discount_percent INTEGER DEFAULT 0,
            owner_discount_value REAL DEFAULT 0.00,
            payor_name TEXT,
            payor_number TEXT,
            lessVatDeduction REAL DEFAULT 0.00,
            vat REAL DEFAULT 0.00,
            vatSales REAL DEFAULT 0.00,
            vatExemptSales REAL DEFAULT 0.00,
            type TEXT NOT NULL,
            is_vat INTEGER NOT NULL,
            table_id TEXT NOT NULL,
            status TEXT NOT NULL,
            order_status TEXT NOT NULL,
            order_remarks TEXT,
            cashier TEXT NOT NULL,
            staff_id INTEGER NOT NULL,
            slug TEXT NOT NULL,
            created_at TEXT,
            updated_at TEXT,
            is_uuid TEXT UNIQUE,
            is_sync INTEGER NOT NULL DEFAULT 0
        )
      ''');


 await db.execute('''
        CREATE TABLE IF NOT EXISTS ordered (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        tran_id TEXT NOT NULL,
        menu_id TEXT NOT NULL,
        quantity TEXT NOT NULL,
        price REAL DEFAULT 0.00,
        amount TEXT NOT NULL,
        discount_amount TEXT NOT NULL,
        service_charge TEXT NOT NULL,
        status TEXT NOT NULL,
        food_cost REAL NOT NULL,
        is_gift INTEGER NOT NULL,
        gift_amount REAL DEFAULT 0.00,
        gift_type TEXT,
        type INTEGER NOT NULL,
        is_pwd INTEGER NOT NULL DEFAULT 0,
        slug TEXT NOT NULL,
        created_at TEXT,
        updated_at TEXT,
        is_uuid TEXT UNIQUE,
        is_sync INTEGER NOT NULL DEFAULT 0
        )
      ''');

 //________________________________________________________//
       await db.execute('''
        CREATE TABLE IF NOT EXISTS users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        username TEXT NOT NULL UNIQUE,
        password TEXT NOT NULL,
        role INTEGER NOT NULL,
        slug TEXT NOT NULL,
        remember_token TEXT,
        created_at TEXT,
        updated_at TEXT,
        is_deleted INTEGER NOT NULL,
        is_uuid TEXT UNIQUE,
        is_sync_status TEXT,
        is_sync INTEGER NOT NULL DEFAULT 0
        )
      ''');

     
       final uuid = Uuid();
       final existingAdmin = await db.query('users', where: 'username = ?', whereArgs: ['admin']);
        if (existingAdmin.isEmpty) {
          await db.insert(
            'users',
            {
              'name': 'Admin',
              'username': 'admin',
              'password': hashedPassword,
              'role': 1,
              'slug': slug,
              'created_at': formattedDate,
              'updated_at': formattedDate,
              'is_deleted': 0,
              'is_uuid': uuid.v4(),
              'is_sync_status': '',
              'is_sync': 0,
            },
            conflictAlgorithm: ConflictAlgorithm.ignore,
          );
        }
 //________________________________________________________//

       await db.execute('''
        CREATE TABLE IF NOT EXISTS settings (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          name TEXT NOT NULL,
          address TEXT NOT NULL,
          number TEXT NOT NULL,
          logo TEXT NOT NULL,
          footer TEXT NOT NULL,
          email TEXT NOT NULL,
          created_at TEXT,         
          updated_at TEXT,
          buffer_margin TEXT NOT NULL DEFAULT '0',
          markup TEXT NOT NULL DEFAULT '0',
          price_adjustment TEXT NOT NULL DEFAULT '0',
          staff_incentives TEXT NOT NULL DEFAULT '0',
          manager_incentives TEXT NOT NULL DEFAULT '0',
          tax TEXT DEFAULT '0',
          discount TEXT DEFAULT '0',
          sc TEXT DEFAULT '0',
          staff INTEGER NOT NULL,
          apilik TEXT,
          code TEXT NOT NULL DEFAULT '',
          is_inv INTEGER NOT NULL DEFAULT 0,
          is_uuid TEXT UNIQUE,
          is_sync INTEGER NOT NULL DEFAULT 0
        )
      ''');

      final settings_uuid = Uuid();
      final existing = await db.query('settings', where: 'id = ?', whereArgs: [1]);
      if (existing.isEmpty) {
        await db.insert('settings', {
          'name': 'My Business',
          'address': 'Default Address',
          'number': '0000000000',
          'logo': '',
          'footer': 'This is not official Receipt!',
          'email': 'default@email.com',
          'created_at':formattedDate,
          'updated_at': formattedDate,
          'buffer_margin': '0',
          'markup': '0',
          'price_adjustment': '0',
          'staff_incentives': '0',
          'manager_incentives': '0',
          'tax': '0',
          'discount': '0',
          'sc': '0',
          'staff': 0,
          'apilik': '',    
          'code': 1234,
          'is_inv': 1,
          'is_uuid': settings_uuid.v4(),
          'is_sync': 0,
        },
        );
      }



   await db.execute('''
        CREATE TABLE IF NOT EXISTS  verification_key (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        status TEXT NOT NULL,
        created_at TEXT,
        expired_at TEXT
        )
      ''');

      






    // not sync
      // expenses category
      //   await db.execute('''
      //   CREATE TABLE IF NOT EXISTS expenses_categories (
      //     id INTEGER PRIMARY KEY AUTOINCREMENT,
      //     name TEXT UNIQUE,
      //     slug TEXT,
      //     created_at TEXT,
      //     updated_at TEXT,
      //     is_hidden INTEGER,
      //     is_deleted INTEGER,
      //     is_uuid TEXT UNIQUE,
      //     is_sync INTEGER NOT NULL DEFAULT 0
      //   )
      // ''');

      //   final expenses_category_uuid = Uuid();
      //   final expensescategoryexist = await db.query('expenses_categories');
      //    if (expensescategoryexist.isEmpty) {
      //   await db.insert('expenses_categories',{
      //     'name': 'Sample',
      //     'slug': slug,
      //     'created_at': formattedDate,
      //     'updated_at': formattedDate,
      //     'is_hidden': 0,
      //     'is_deleted': 0,
      //     'is_uuid': expenses_category_uuid.v4(),
      //     'is_sync': 0,
      //      },
      //        conflictAlgorithm: ConflictAlgorithm.ignore,
      //   );
      // }
       // expenses category end



     await db.execute('''
        CREATE TABLE IF NOT EXISTS expenses (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          name TEXT UNIQUE,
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
       





      return db;
  }





 static Future<Database> getDatabase() async {
    return await _db();
  }









}