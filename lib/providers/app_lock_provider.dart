import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../utils/app_constants.dart';

class AppLockProvider extends ChangeNotifier {
  List<String> _lockedApps = [];
  List<String> _hiddenApps = []; // Apps hidden from home screen
  List<String> _hiddenFiles = [];
  bool _intruderEnabled = false;
  int _autoLockTime = AppConstants.defaultAutoLockTime;
  String _iconDisguise = '';
  DateTime? _lastUnlockTime;

  List<String> get lockedApps => _lockedApps;
  List<String> get hiddenApps => _hiddenApps;
  List<String> get hiddenFiles => _hiddenFiles;
  bool get intruderEnabled => _intruderEnabled;
  int get autoLockTime => _autoLockTime;
  String get iconDisguise => _iconDisguise;
  bool get shouldAutoLock {
    if (_lastUnlockTime == null) return false;
    final difference = DateTime.now().difference(_lastUnlockTime!);
    return difference.inMinutes >= _autoLockTime;
  }

  AppLockProvider() {
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    
    // Load locked apps
    final lockedAppsJson = prefs.getString(AppConstants.keyLockedApps);
    if (lockedAppsJson != null) {
      _lockedApps = List<String>.from(jsonDecode(lockedAppsJson));
    }
    
    // Load hidden apps
    final hiddenAppsJson = prefs.getString(AppConstants.keyHiddenApps);
    if (hiddenAppsJson != null) {
      _hiddenApps = List<String>.from(jsonDecode(hiddenAppsJson));
    }
    
    // Load hidden files
    final hiddenFilesJson = prefs.getString(AppConstants.keyHiddenFiles);
    if (hiddenFilesJson != null) {
      _hiddenFiles = List<String>.from(jsonDecode(hiddenFilesJson));
    }
    
    _intruderEnabled = prefs.getBool(AppConstants.keyIntruderEnabled) ?? false;
    _autoLockTime = prefs.getInt(AppConstants.keyAutoLockTime) ?? AppConstants.defaultAutoLockTime;
    _iconDisguise = prefs.getString(AppConstants.keyIconDisguise) ?? '';
    
    notifyListeners();
  }

  Future<void> addLockedApp(String packageName) async {
    if (!_lockedApps.contains(packageName)) {
      _lockedApps.add(packageName);
      await _saveLockedApps();
      notifyListeners();
    }
  }

  Future<void> removeLockedApp(String packageName) async {
    _lockedApps.remove(packageName);
    await _saveLockedApps();
    notifyListeners();
  }

  Future<void> _saveLockedApps() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(AppConstants.keyLockedApps, jsonEncode(_lockedApps));
  }

  bool isAppLocked(String packageName) {
    return _lockedApps.contains(packageName);
  }

  Future<void> addHiddenApp(String packageName) async {
    if (!_hiddenApps.contains(packageName)) {
      _hiddenApps.add(packageName);
      await _saveHiddenApps();
      notifyListeners();
    }
  }

  Future<void> removeHiddenApp(String packageName) async {
    _hiddenApps.remove(packageName);
    await _saveHiddenApps();
    notifyListeners();
  }

  Future<void> _saveHiddenApps() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(AppConstants.keyHiddenApps, jsonEncode(_hiddenApps));
  }

  bool isAppHidden(String packageName) {
    return _hiddenApps.contains(packageName);
  }

  Future<void> addHiddenFile(String filePath) async {
    if (!_hiddenFiles.contains(filePath)) {
      _hiddenFiles.add(filePath);
      await _saveHiddenFiles();
      notifyListeners();
    }
  }

  Future<void> removeHiddenFile(String filePath) async {
    _hiddenFiles.remove(filePath);
    await _saveHiddenFiles();
    notifyListeners();
  }

  Future<void> _saveHiddenFiles() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(AppConstants.keyHiddenFiles, jsonEncode(_hiddenFiles));
  }

  bool isFileHidden(String filePath) {
    return _hiddenFiles.contains(filePath);
  }

  Future<void> setIntruderEnabled(bool enabled) async {
    _intruderEnabled = enabled;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(AppConstants.keyIntruderEnabled, enabled);
    notifyListeners();
  }

  Future<void> setAutoLockTime(int minutes) async {
    _autoLockTime = minutes;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(AppConstants.keyAutoLockTime, minutes);
    notifyListeners();
  }

  Future<void> setIconDisguise(String disguise) async {
    _iconDisguise = disguise;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(AppConstants.keyIconDisguise, disguise);
    notifyListeners();
  }

  void updateUnlockTime() {
    _lastUnlockTime = DateTime.now();
  }
}

