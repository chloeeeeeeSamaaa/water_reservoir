class AppConstants {
  static const String adminEmail = 'admin@gmail.com';

  static const String barangayName = 'Barangay Sinakayanan, Catigbian';
  static const String systemName = 'Reservoir Water Quality Detection System';
  static const String systemPurpose =
      'Monitors and evaluates the quality of water sourced from the '
      'Barangay Sinakayanan, Catigbian reservoir in real time, helping local officials '
      'and residents detect unsafe water conditions early.';

  // Water quality thresholds
  static const double phMin = 6.5;
  static const double phMax = 8.5;
  static const double turbidityMax = 4.0;
  static const double temperatureMax = 30.0;

  // pH scale max for progress bar
  static const double phScale = 14.0;
  static const double turbidityScale = 10.0;
  static const double temperatureScale = 40.0;
}