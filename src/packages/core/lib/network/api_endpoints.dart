/// API endpoints constants
/// Define all API endpoints here to be used across features
class ApiEndpoints {
  const ApiEndpoints._();

  // Base paths
  static const String auth = '/auth';
  static const String users = '/users';

  // Auth endpoints
  static const String login = '$auth/login';
  static const String register = '$auth/register';
  static const String logout = '$auth/logout';
  static const String refreshToken = '$auth/refresh';
  static const String forgotPassword = '$auth/forgot-password';
  static const String resetPassword = '$auth/reset-password';
  static const String verifyEmail = '$auth/verify-email';
  static const String me = '$auth/me';

  // User endpoints
  static const String userProfile = '$users/profile';
  static const String updateProfile = '$users/profile';
  static const String updatePassword = '$users/password';
  static const String deleteAccount = '$users/account';
}
