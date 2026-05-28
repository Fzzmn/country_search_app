class AppConstants {
  AppConstants._();

  static const String baseUrlV3 = 'https://restcountries.com/v3.1';
  static const String baseUrlV2 = 'https://restcountries.com/v2';

  static const int connectTimeoutMs = 15000;
  static const int receiveTimeoutMs = 15000;

  static const int debounceMs = 300;
  static const int maxSuggestions = 5;
}
