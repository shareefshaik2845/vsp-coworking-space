class ApiConstants {
  ApiConstants._();

  static const String baseUrl = 'https://api.vspcoworking.com/v1';
  static const String properties = '/properties';
  static const String bookings = '/bookings';
  static const String auth = '/auth';
  static const String users = '/users';
  static const String inquiries = '/inquiries';
  static const String notifications = '/notifications';
  static const String subscriptions = '/subscriptions';

  static const Duration connectTimeout = Duration(seconds: 30);
  static const Duration receiveTimeout = Duration(seconds: 30);
}
