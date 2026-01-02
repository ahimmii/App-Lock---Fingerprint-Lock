class AppConstants {
  // Storage Keys
  static const String keyIsFirstLaunch = 'is_first_launch';
  static const String keyIsLocked = 'is_locked';
  static const String keyLockType = 'lock_type';
  static const String keyPin = 'pin';
  static const String keyPattern = 'pattern';
  static const String keyAutoLockTime = 'auto_lock_time';
  static const String keyIntruderEnabled = 'intruder_enabled';
  static const String keyTheme = 'theme';
  static const String keyIconDisguise = 'icon_disguise';
  static const String keyLockedApps = 'locked_apps';
  static const String keyHiddenApps = 'hidden_apps';
  static const String keyHiddenFiles = 'hidden_files';
  
  // Default Values
  static const int defaultAutoLockTime = 5; // minutes
  static const String defaultLockType = 'pin';
  
  // Lock Types
  static const String lockTypePin = 'pin';
  static const String lockTypePattern = 'pattern';
  static const String lockTypeFingerprint = 'fingerprint';
  
  // Themes
  static const String themeLight = 'light';
  static const String themeDark = 'dark';
  static const String themeCustom = 'custom';
  
  // Icon Disguise Types
  static const String disguiseCalculator = 'calculator';
  static const String disguiseWeather = 'weather';
  static const String disguiseNotes = 'notes';
}

