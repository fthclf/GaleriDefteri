class AppConstants {
  static const String appName = 'GaleriDefteri';
  static const String appVersion = '1.0.0';
  
  // Firebase Collections
  static const String galleriesCollection = 'galleries';
  static const String vehiclesCollection = 'vehicles';
  static const String customersCollection = 'customers';
  static const String meetingsCollection = 'meetings';
  static const String expensesCollection = 'expenses';
  
  // Authentication
  static const int otpLength = 6;
  static const int maxOtpAttempts = 3;
  static const int otpBlockDurationMinutes = 15;
  
  // Business Rules
  static const int stockAgeWarningDays = 60;
  static const int stockAgeCriticalDays = 90;
  static const double maxImageSizeMB = 1.0;
  
  // Performance
  static const int dashboardLoadTimeoutSeconds = 2;
  static const int searchTimeoutSeconds = 1;
  static const int vehiclesPerPage = 20;
}