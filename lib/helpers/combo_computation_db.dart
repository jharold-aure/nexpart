import 'package:sqflite/sqflite.dart';
import 'package:my_app/helpers/database.dart';

class Combo {
  static Future<void> quantity_update() async {
    final db = await AndroidDatabase.getDatabase();

    try {
      // 1️⃣ Check if inventory is ON
      final settings = (await db.query('settings', limit: 1)).firstOrNull ?? {};
      if (settings['is_inv'].toString() != '1') {
        print('Inventory OFF — skipping combo update.');
        return;
      }

      // 2️⃣ Compute min available quantity per combo (SQL-optimized)
      final comboQuantities = await db.rawQuery('''
       SELECT
        menus.cloud_id AS combo_id,
        IFNULL(MIN(CAST(inventory.quantity AS REAL) / NULLIF(ingredients.quantity, 0)), 0) AS min_quantity,
        IFNULL(cart_orders.cart_quantity, 0) AS cart_quantity
        FROM menus
        LEFT JOIN ingredients
            ON ingredients.menu_id = menus.cloud_id
            AND ingredients.is_deleted != 1
        LEFT JOIN menus AS inventory
            ON inventory.cloud_id = ingredients.inventory_id
            AND inventory.is_deleted != 1
        LEFT JOIN (
            SELECT menu_id, SUM(quantity) AS cart_quantity
            FROM orders
            GROUP BY menu_id
        ) AS cart_orders
            ON cart_orders.menu_id = menus.id
          WHERE menus.is_combo = 1
         
          AND menus.is_deleted = 0
           GROUP BY menus.cloud_id;
      ''');
  //  AND (menus.gift_type IS NULL OR menus.gift_type != '1')

      // 3️⃣ Update all combos in a single transaction

          if (comboQuantities.isEmpty) {
          print('✅ All combos already updated — no action needed.');
          return;
        }

        await db.transaction((txn) async {
        final batch = txn.batch();

        for (final row in comboQuantities) {
          // print('combo quantities: ${row['combo_id']}');
          final comboId = row['combo_id'];
          final minQty = (row['min_quantity'] as num?)?.floor() ?? 0;
          final cartQty = (row['cart_quantity'] as num?)?.floor() ?? 0;
          final actualQty = minQty - cartQty;

          if (actualQty < 0) {
            batch.delete('orders', where: 'menu_id = ?', whereArgs: [comboId]);
            continue;
          }

          batch.update(
            'menus',
            {
              'quantity': minQty,
              'current_quantity': actualQty,
              'gift_type': '1',
              'is_sync': '0',
            },
            where: 'cloud_id = ?',
            whereArgs: [comboId],
          );
        }

        await batch.commit(noResult: true);
      });

      print('✅ Combo quantities updated super fast!');
    } catch (e, st) {
      print('❌ Error updating combo quantities: $e');
      print(st);
    }
  }
}
