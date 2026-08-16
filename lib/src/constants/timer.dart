/// Application timeout and time-related constants
class AppTimer {
  /// Connection timeout duration for API calls
  static const Duration connectTimeout = Duration(seconds: 20);

  /// Receive timeout duration for API calls
  static const Duration receiveTimeout = Duration(seconds: 10);

  /// Days of the week abbreviations
  static const List<String> days = ['MON', 'TUE', 'WED', 'THU', 'FRI', 'SAT', 'SUN', 'OFF'];

  /// Time interval list
  static const List<String> timeList = ['0', '5', '10', '15', '20', '25', '30'];

  /// Minute options (0, 10, 20, 30, 40, 50)
  static List<String> minutes = List.generate(6, (index) => '${index}0');

  /// Hour options (00-23)
  static List<String> hours = List.generate(24, (index) => '${index <= 9 ? '0' : ''}$index');
}
