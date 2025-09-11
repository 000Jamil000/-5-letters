class AppConstants {
  // Game Configuration
  static const int wordLength = 5;
  static const int maxAttempts = 6;
  static const int maxInfiniteGamesPerDay = 10;
  
  // Coins Configuration
  static const int baseDailyReward = 25;
  static const int baseInfiniteReward = 5;
  static const int hintCost = 10;
  static const int extraAttemptCost = 15;
  
  // Streak Multipliers
  static const double streak2Multiplier = 1.2;
  static const double streak7Multiplier = 1.5;
  static const double streak30Multiplier = 2.0;
  
  // Supported Locales
  static const List<String> supportedLocales = ['ru', 'uk', 'en'];
  static const String defaultLocale = 'ru';
  
  // API Configuration
  static const String baseUrl = 'https://api.moneybox.app';
  static const String apiVersion = 'v1';
  
  // Storage Keys
  static const String gameStatsKey = 'word5_game_stats';
  static const String dailyWordKey = 'word5_daily_word';
  static const String userSettingsKey = 'word5_user_settings';
  
  // Animation Durations
  static const Duration flipAnimationDuration = Duration(milliseconds: 600);
  static const Duration shakeAnimationDuration = Duration(milliseconds: 500);
  static const Duration popAnimationDuration = Duration(milliseconds: 200);
  
  // Push Notification
  static const String dailyWordNotificationId = 'daily_word_reminder';
  static const int defaultNotificationHour = 19; // 7 PM local time
  
  // Anti-cheat
  static const String secretKey = 'moneybox_word5_secret_2025';
  
  // Dictionary Configuration
  static const Map<String, String> dictionaryFiles = {
    'ru': 'dictionaries/russian_5_letters.json',
    'uk': 'dictionaries/ukrainian_5_letters.json',
    'en': 'dictionaries/english_5_letters.json',
  };
  
  // Color Blind Support
  static const bool enableColorBlindMode = true;
  
  // Feature Flags
  static const bool enableInfiniteMode = true;
  static const bool enableHints = true;
  static const bool enableHardMode = true;
  static const bool enableLeaderboard = false; // Will be enabled in v1.1
  static const bool enableThemes = false; // Will be enabled in v1.1
}
