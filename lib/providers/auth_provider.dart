import 'package:flutter/material.dart';
import 'package:local_auth/local_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../utils/app_constants.dart';

class AuthProvider extends ChangeNotifier {
  final LocalAuthentication _localAuth = LocalAuthentication();
  String _lockType = AppConstants.defaultLockType;
  String? _pin;
  String? _pattern;
  bool _isAuthenticated = false;
  bool _isBiometricAvailable = false;

  AuthProvider() {
    _initialize();
  }

  String get lockType => _lockType;
  bool get isAuthenticated => _isAuthenticated;
  bool get isBiometricAvailable => _isBiometricAvailable;
  bool get hasPin => _pin != null && _pin!.isNotEmpty;
  bool get hasPattern => _pattern != null && _pattern!.isNotEmpty;

  Future<void> _initialize() async {
    await _loadSettings();
    await _checkBiometricAvailability();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    _lockType = prefs.getString(AppConstants.keyLockType) ?? AppConstants.defaultLockType;
    _pin = prefs.getString(AppConstants.keyPin);
    _pattern = prefs.getString(AppConstants.keyPattern);
    notifyListeners();
  }

  Future<void> _checkBiometricAvailability() async {
    try {
      _isBiometricAvailable = await _localAuth.canCheckBiometrics ||
          await _localAuth.isDeviceSupported();
    } catch (e) {
      _isBiometricAvailable = false;
    }
    notifyListeners();
  }

  Future<bool> authenticateWithBiometric() async {
    try {
      final bool didAuthenticate = await _localAuth.authenticate(
        localizedReason: 'Please authenticate to unlock App Lock',
        options: const AuthenticationOptions(
          biometricOnly: true,
          stickyAuth: true,
        ),
      );
      if (didAuthenticate) {
        _isAuthenticated = true;
        notifyListeners();
      }
      return didAuthenticate;
    } catch (e) {
      return false;
    }
  }

  Future<bool> authenticateWithPin(String enteredPin) async {
    if (_pin == enteredPin) {
      _isAuthenticated = true;
      notifyListeners();
      return true;
    }
    return false;
  }

  Future<bool> authenticateWithPattern(List<int> enteredPattern) async {
    if (_pattern != null) {
      final patternString = enteredPattern.join(',');
      if (_pattern == patternString) {
        _isAuthenticated = true;
        notifyListeners();
        return true;
      }
    }
    return false;
  }

  Future<void> setPin(String pin) async {
    _pin = pin;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(AppConstants.keyPin, pin);
    notifyListeners();
  }

  Future<void> setPattern(List<int> pattern) async {
    _pattern = pattern.join(',');
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(AppConstants.keyPattern, _pattern!);
    notifyListeners();
  }

  Future<void> setLockType(String lockType) async {
    _lockType = lockType;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(AppConstants.keyLockType, lockType);
    notifyListeners();
  }

  void logout() {
    _isAuthenticated = false;
    notifyListeners();
  }

  Future<bool> hasSetup() async {
    await _loadSettings();
    return hasPin || hasPattern || _isBiometricAvailable;
  }
}

