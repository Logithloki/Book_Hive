// ignore_for_file: avoid_print

import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';

class ConnectivityService {
  static final ConnectivityService _instance = ConnectivityService._internal();
  factory ConnectivityService() => _instance;
  ConnectivityService._internal();

  final Connectivity _connectivity = Connectivity();
  StreamSubscription<ConnectivityResult>? _connectivitySubscription;

  // Stream controller for connectivity status changes
  final StreamController<bool> _connectivityController =
      StreamController<bool>.broadcast();
  Stream<bool> get connectivityStream => _connectivityController.stream;

  bool _isConnected = true;
  bool get isConnected => _isConnected;

  // Initialize connectivity monitoring
  Future<void> initialize() async {
    // Check initial connectivity
    await _updateConnectivityStatus();

    // Listen for connectivity changes
    _connectivitySubscription = _connectivity.onConnectivityChanged.listen(
      (ConnectivityResult result) {
        _handleConnectivityChange(result);
      },
    );
  }

  // Handle connectivity changes
  void _handleConnectivityChange(ConnectivityResult result) async {
    print('Connectivity changed: $result');
    await _updateConnectivityStatus();
  }

  // Let the API requests report reachability without probing other websites.
  Future<void> _updateConnectivityStatus() async {
    try {
      final result = await _connectivity.checkConnectivity();
      _setConnectivityStatus(result != ConnectivityResult.none);
    } on Exception {
      // Some devices may not provide a network signal.
    }
  }

  // Set connectivity status and notify listeners
  void _setConnectivityStatus(bool isConnected) {
    if (_isConnected != isConnected) {
      _isConnected = isConnected;
      print(
          'Connectivity status changed: ${isConnected ? "Connected" : "Disconnected"}');
      _connectivityController.add(isConnected);
    }
  }

  // Manual connectivity check
  Future<bool> checkConnectivity() async {
    await _updateConnectivityStatus();
    return _isConnected;
  }

  // Get current connectivity type details
  Future<Map<String, dynamic>> getConnectivityDetails() async {
    try {
      final connectivityResult = await _connectivity.checkConnectivity();

      return {
        'hasConnection': _isConnected,
        'connectionTypes': [connectivityResult.name],
        'isWifi': connectivityResult == ConnectivityResult.wifi,
        'isMobile': connectivityResult == ConnectivityResult.mobile,
        'isEthernet': connectivityResult == ConnectivityResult.ethernet,
      };
    } catch (e) {
      print('Error getting connectivity details: $e');
      return {
        'hasConnection': false,
        'connectionTypes': [],
        'isWifi': false,
        'isMobile': false,
        'isEthernet': false,
      };
    }
  }

  // Check if we should show offline message
  bool shouldShowOfflineMessage() {
    return !_isConnected;
  }

  // Get appropriate error message for no connectivity
  String getNoConnectivityMessage() {
    return 'No internet connection. Please check your network settings and try again.';
  }

  // Wait for connectivity before proceeding
  Future<bool> waitForConnectivity(
      {Duration timeout = const Duration(seconds: 30)}) async {
    if (_isConnected) return true;

    final completer = Completer<bool>();
    late StreamSubscription subscription;

    // Set up timeout
    final timer = Timer(timeout, () {
      if (!completer.isCompleted) {
        subscription.cancel();
        completer.complete(false);
      }
    });

    // Listen for connectivity
    subscription = connectivityStream.listen((isConnected) {
      if (isConnected && !completer.isCompleted) {
        timer.cancel();
        subscription.cancel();
        completer.complete(true);
      }
    });

    return completer.future;
  }

  // Dispose resources
  void dispose() {
    _connectivitySubscription?.cancel();
    _connectivityController.close();
  }
}

// Mixin for widgets that need connectivity monitoring
mixin ConnectivityMixin {
  StreamSubscription<bool>? _connectivitySubscription;
  bool _isConnected = true;

  bool get isConnected => _isConnected;

  void initializeConnectivity() {
    final connectivityService = ConnectivityService();
    _isConnected = connectivityService.isConnected;

    _connectivitySubscription = connectivityService.connectivityStream.listen(
      (isConnected) {
        _isConnected = isConnected;
        onConnectivityChanged(isConnected);
      },
    );
  }

  void disposeConnectivity() {
    _connectivitySubscription?.cancel();
  }

  // Override this method to handle connectivity changes
  void onConnectivityChanged(bool isConnected) {
    print('Connectivity changed: $isConnected');
  }

  // Show connectivity error message
  void showConnectivityError() {
    // This should be overridden by the implementing widget
    print('No internet connection available');
  }

  // Check connectivity before network operations
  Future<bool> ensureConnectivity() async {
    final connectivityService = ConnectivityService();
    final isConnected = await connectivityService.checkConnectivity();

    if (!isConnected) {
      showConnectivityError();
      return false;
    }

    return true;
  }
}
