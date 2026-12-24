
import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';

/// Monitors internet connectivity.
class ConnectivityService {
  ConnectivityService._internal();

  static final ConnectivityService _instance = ConnectivityService._internal();

  factory ConnectivityService() => _instance;

  final Connectivity _connectivity = Connectivity();

  final StreamController<bool> _isConnectedController =
      StreamController<bool>.broadcast();

  bool _connected = true;

  /// Stream of connectivity status (true = online). Emits the current value
  /// first, then live updates.
  Stream<bool> get connectivityStream async* {
    yield _connected;
    yield* _isConnectedController.stream;
  }

  /// Current connectivity status.
  bool get isConnected => _connected;

  /// Start listening to connectivity changes.
  Future<void> init() async {
    _connected = await _check();
    _isConnectedController.add(_connected);

    _connectivity.onConnectivityChanged.listen((results) {
      _connected = _hasAnyConnection(results);
      _isConnectedController.add(_connected);
    });
  }

  Future<bool> _check() async {
    final results = await _connectivity.checkConnectivity();
    return _hasAnyConnection(results);
  }

  bool _hasAnyConnection(List<ConnectivityResult> results) {
    return results.any((r) => r != ConnectivityResult.none);
  }

  void dispose() {
    _isConnectedController.close();
  }
}

