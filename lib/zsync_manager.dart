import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:my_app/helpers/data_sync/sync_users_db.dart';

class SyncManager {
  final _userSync = UsersSync();

  SyncManager() {
    _init();
  }

  void _init() async {
    var status = await Connectivity().checkConnectivity();
    if (status != ConnectivityResult.none) {
      _runSync();
      print('network detected');
    }

    // 2️⃣ Listen for connectivity changes
    Connectivity().onConnectivityChanged.listen((status) {
      if (status != ConnectivityResult.none) {
        _runSync();
        print('network change detected');
      }
    });
  }

  Future<void> _runSync() async {
    await _userSync.sync();
  }
}
