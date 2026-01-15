import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:async';

class WorkoutSessionProvider extends ChangeNotifier {
  bool _active = false;
  VoidCallback? _onResume;
  VoidCallback? _onDiscard;
  
  // Timer state management
  DateTime? _startedAt;
  Duration _accumulated = Duration.zero;
  bool _isRunning = false;
  Timer? _ticker;
  
  bool get isActive => _active;
  VoidCallback? get onResume => _onResume;
  VoidCallback? get onDiscard => _onDiscard;
  
  // Timer getters
  bool get isRunning => _isRunning;
  Duration get elapsed {
    if (!_isRunning || _startedAt == null) {
      return _accumulated;
    }
    return _accumulated + DateTime.now().difference(_startedAt!);
  }

  void startSession({VoidCallback? onResume, VoidCallback? onDiscard}) {
    _active = true;
    _onResume = onResume;
    _onDiscard = onDiscard;
    
    // Start timer if this is the first time
    if (_startedAt == null) {
      _startedAt = DateTime.now();
      _isRunning = true;
      _startTicker();
    }
    
    notifyListeners();
  }
  
  void pauseSession() {
    if (_isRunning && _startedAt != null) {
      _accumulated += DateTime.now().difference(_startedAt!);
      _isRunning = false;
      _stopTicker();
      notifyListeners();
    }
  }
  
  void resumeSession() {
    if (!_isRunning) {
      _startedAt = DateTime.now();
      _isRunning = true;
      _startTicker();
      notifyListeners();
    }
  }

  void endSession() async {
    _active = false;
    _onResume = null;
    _onDiscard = null;
    
    // Stop timer and reset state
    _stopTicker();
    _startedAt = null;
    _accumulated = Duration.zero;
    _isRunning = false;
    
    // Clear persistent session state if used
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('activeWorkout');
    notifyListeners();
  }
  
  void _startTicker() {
    _stopTicker(); // Ensure only one ticker is active
    _ticker = Timer.periodic(Duration(seconds: 1), (timer) {
      notifyListeners();
    });
  }
  
  void _stopTicker() {
    _ticker?.cancel();
    _ticker = null;
  }
  
  @override
  void dispose() {
    _stopTicker();
    super.dispose();
  }
} 