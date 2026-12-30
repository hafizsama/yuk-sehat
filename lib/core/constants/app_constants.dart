class AppConstants {
  AppConstants._();

  static const String appName = 'Yuk Sehat';
  static const String appVersion = '1.0.0';
  static const String appTagline = 'Langkah kecil, hidup lebih sehat.';

  // Database
  static const String databaseName = 'yuk_sehat.db';
  static const int databaseVersion = 1;

  // Target awal yang dapat disesuaikan pengguna
  static const int defaultWaterGoal = 2000;
  static const int defaultStepGoal = 8000;
  static const double defaultSleepGoal = 8.0;
  static const int defaultActivityGoal = 30;

  // Responsive layout
  static const double tabletBreakpoint = 600.0;

  // Disclaimer
  static const String healthDisclaimer =
      'Aplikasi ini membantu pencatatan kesehatan pribadi '
      'dan tidak menggantikan diagnosis atau konsultasi medis.';
}
