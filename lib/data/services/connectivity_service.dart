import 'package:connectivity_plus/connectivity_plus.dart';

/// Service wrapping `connectivity_plus` for online/offline awareness.
class ConnectivityService {
  ConnectivityService({Connectivity? connectivity})
      : _connectivity = connectivity ?? Connectivity();

  final Connectivity _connectivity;

  bool _hasConnection(List<ConnectivityResult> results) {
    return results.any((result) => result != ConnectivityResult.none);
  }

  Future<bool> isOnline() async {
    final results = await _connectivity.checkConnectivity();
    return _hasConnection(results);
  }

  Stream<bool> watchIsOnline() {
    return _connectivity.onConnectivityChanged.map(_hasConnection);
  }
}
