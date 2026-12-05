import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ConnectivityService {
  final Connectivity _connectivity;

  ConnectivityService({Connectivity? connectivity})
      : _connectivity = connectivity ?? Connectivity();

  Stream<bool> get isConnectedStream {
    return _connectivity.onConnectivityChanged.map((results) {
      if (results.isEmpty) return false;
      return results.any((r) => r != ConnectivityResult.none);
    });
  }

  Future<bool> checkConnection() async {
    final results = await _connectivity.checkConnectivity();
    if (results.isEmpty) return false;
    return results.any((r) => r != ConnectivityResult.none);
  }
}

final connectivityServiceProvider = Provider<ConnectivityService>((ref) {
  return ConnectivityService();
});

final networkStatusStreamProvider = StreamProvider<bool>((ref) {
  return ref.watch(connectivityServiceProvider).isConnectedStream;
});
