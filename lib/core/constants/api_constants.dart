import 'package:flutter_dotenv/flutter_dotenv.dart';

class ApiConstants {
  ApiConstants._();

  static final String domain = dotenv.get('API_URL');
  static final String baseUrl = '$domain/api';

  static const String login = '/auth/login';
  static const String logout = '/auth/logout';
  static const String me = '/auth/me';
  static const String dashboard = '/dashboard';

  static const String categories = '/categories';
  static const String inventoryItems = '/inventory-items';
  static String inventoryItem(int id) => '/inventory-items/$id';
  static const String stockTransactions = '/stock-transactions';
  static String stockTransaction(int id) => '/stock-transactions/$id';

  static const Duration connectTimeout = Duration(seconds: 30);
  static const Duration receiveTimeout = Duration(seconds: 30);
}
