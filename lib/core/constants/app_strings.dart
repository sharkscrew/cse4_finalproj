import 'package:flutter_dotenv/flutter_dotenv.dart';

class AppStrings {
  AppStrings._();

  static final String appName =
      dotenv.get('APP_NAME', fallback: 'Military Inventory System');
  static const String appTagline = 'Sign in to your account';

  static const String login = 'Sign in';
  static const String logout = 'Sign Out';
  static const String username = 'Username';
  static const String password = 'Password';
  static const String welcomeBack = 'Military Inventory System';
  static const String loginSubtitle = 'Sign in to your account';
  static const String loginSuccess = 'Login successful!';
  static const String logoutSuccess = 'Logged out successfully';

  static const String dashboard = 'Dashboard';
  static const String inventory = 'Inventory';
  static const String stock = 'Stock';

  static const String stockByCategory = 'Stock by category';
  static const String totalUnits = 'total units';
  static const String addItem = '+ Add item';
  static const String recordMovement = 'Record movement';
  static const String transactionHistory = 'Transaction history';

  static const String somethingWentWrong = 'Something went wrong';
  static const String noInternetConnection = 'No internet connection';
  static const String sessionExpired = 'Session expired. Please login again.';
  static const String accessDenied = 'Access denied. Admins only.';
}
