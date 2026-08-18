  import 'package:flutter/foundation.dart';
  import 'package:http/http.dart' as http; 


  //sync code 
  import 'package:my_app/helpers/data_sync/sync_users_db.dart';
  import 'package:my_app/helpers/data_sync/sync_menucategory_db.dart';
  import 'package:my_app/helpers/data_sync/sync_department_db.dart';
  import 'package:my_app/helpers/data_sync/sync_tables_db.dart';
  import 'package:my_app/helpers/data_sync/sync_position_db.dart';
  import 'package:my_app/helpers/data_sync/sync_staff_db.dart';
  import 'package:my_app/helpers/data_sync/sync_menus_db.dart';
  import 'package:my_app/helpers/data_sync/sync_transaction_db.dart';
  import 'package:my_app/helpers/data_sync/sync_ordered_db.dart';
  import 'package:my_app/helpers/data_sync/sync_ordered_db.dart';
  import 'package:my_app/helpers/data_sync/sync_settings_db.dart';
  
  import 'package:my_app/helpers/data_sync/sync_expenses_db.dart';

  import 'package:my_app/helpers/data_sync/sync_ingredients_db.dart'; // 5-17
    import 'package:my_app/helpers/data_sync/sync_portion_db.dart'; // 5-23
  //server 
  import 'package:my_app/helpers/system_settings_db.dart';



  import 'package:my_app/helpers/data_get/get_menus_db.dart';
  import 'package:my_app/helpers/data_get/get_category_db.dart'; // 5/31
  import 'package:my_app/helpers/data_get/get_table_db.dart'; // 5/31

  import 'package:connectivity_plus/connectivity_plus.dart';

  // Future<void> checkserver() async {
  // try{
  //   final data = await System_settings.get_settings();
  //   if (data.isNotEmpty){
  //     final server = data['apilink'].toString ?? ''; 
  //       if(server != '' || server != null){
  //         return true;
  //       }
  //       else{
  //         return false;
  //       }
  //   }
  // } catch (e){
  //   return false;
  // }
  // }





  // Future<bool> hasNetwork() async {
  //   try {
  //     final response = await http.get(Uri.parse('https://google.com'))
  //         .timeout(const Duration(seconds: 5));
  //     return response.statusCode == 200;
  //   } catch (_) {
  //     return false;
  //   }
  // }

      Future<bool> hasNetwork() async {
      final result = await Connectivity().checkConnectivity();
      return result != ConnectivityResult.none;
    }


  class GlobalSync {
    static final GlobalSync _instance = GlobalSync._internal();
    final UsersSync _userSync = UsersSync();
    final MenuCategorySync _menucategorySync = MenuCategorySync();
    final DepartmentSync _derpartmentSync = DepartmentSync();
    final TablesSync _tableSync = TablesSync();
    final PositionSync _positionSync = PositionSync();
    final StaffSync _staffSync = StaffSync();
    final MenuSync _menuSync = MenuSync();
    final ExpensesSync _expensesSync = ExpensesSync();
    final TransactionSync _transactionSync = TransactionSync();
    final OrderedSync _orderedSync = OrderedSync();
    final IngredientSync _ingredientSync = IngredientSync();

     final PortionSync _portionSync = PortionSync(); // 5 - 23
    // final SystemSettingSync _systemSettingSync = SystemSettingSync();
    final SettingsSync _settingsSync = SettingsSync();




     final MenuGet _menuGet = MenuGet();
     final CategoryGet _categoryGet = CategoryGet();  //5-31
     final TableGet _tableGet = TableGet();           //5-31

    factory GlobalSync() => _instance;

    GlobalSync._internal() {
      // _runLoop(); // start immediately
    }

    void _runLoop() {
      Future.delayed(const Duration(seconds: 10), () async {
        try {
          if (await hasNetwork()) {
            debugPrint('[Sync] Network detected. Syncing data...');
            await loadServerUrl();     
            // await _menuGet.get();
            await _categoryGet.get(); //5-31
            // await _tableGet.get(); //5-31

            
            // await _userSync.sync();
            await _menucategorySync.sync();
            await _tableSync.sync();
            await _positionSync.sync();
            await _staffSync.sync();
           
             
            await _transactionSync.sync();
            await _orderedSync.sync();
            await _expensesSync.sync();
            await _menuSync.sync();
            await _ingredientSync.sync();

            await _menuSync.rawsync(); // 5-17
            await _menucategorySync.raw(); // 5-17
            await _portionSync.sync(); // 5-17

            // await _systemSettingSync.sync();
              
            await _settingsSync.sync();
            await _derpartmentSync.sync();
            debugPrint('[Sync] Sync finished.');
          } else {
            debugPrint('[Sync] No network. Will retry...');
          }
        } catch (e) {
          debugPrint('[Sync] Error in sync: $e');
        }

        _runLoop(); // repeat
      });
    }
  }



