import 'package:core/utils/logger.dart';
import 'package:firebase_analytics/firebase_analytics.dart' as fb_analytics;

/// Firebase analytics service
///
/// Provides event tracking and user properties management
class FirebaseAnalyticsService {
  FirebaseAnalyticsService({fb_analytics.FirebaseAnalytics? analytics})
      : _analytics = analytics ?? fb_analytics.FirebaseAnalytics.instance;
  final fb_analytics.FirebaseAnalytics _analytics;

  /// Get analytics observer for navigation tracking
  fb_analytics.FirebaseAnalyticsObserver getAnalyticsObserver() =>
      fb_analytics.FirebaseAnalyticsObserver(analytics: _analytics);

  /// Log custom event
  Future<void> logEvent({
    required String name,
    Map<String, Object?>? parameters,
  }) async {
    try {
      await _analytics.logEvent(
        name: name,
        parameters: parameters as Map<String, Object>?,
      );
      logger.debug('Event logged: $name with params: $parameters');
    } on Exception catch (e) {
      logger.error('Failed to log event: $name', e);
    }
  }

  /// Log screen view
  Future<void> logScreenView({
    required String screenName,
    String? screenClass,
  }) async {
    try {
      await _analytics.logScreenView(
        screenName: screenName,
        screenClass: screenClass,
      );
      logger.debug('Screen view logged: $screenName');
    } on Exception catch (e) {
      logger.error('Failed to log screen view: $screenName', e);
    }
  }

  /// Log login event
  Future<void> logLogin({String? loginMethod}) async {
    await logEvent(
      name: 'login',
      parameters: loginMethod != null ? {'method': loginMethod} : null,
    );
  }

  /// Log sign up event
  Future<void> logSignUp({String? signUpMethod}) async {
    await logEvent(
      name: 'sign_up',
      parameters: signUpMethod != null ? {'method': signUpMethod} : null,
    );
  }

  /// Log purchase event
  Future<void> logPurchase({
    required String currency,
    required double value,
    String? transactionId,
    Map<String, Object?>? additionalParams,
  }) async {
    final params = <String, Object?>{
      'currency': currency,
      'value': value,
      if (transactionId != null) 'transaction_id': transactionId,
      ...?additionalParams,
    };

    await logEvent(name: 'purchase', parameters: params);
  }

  /// Log add to cart event
  Future<void> logAddToCart({
    required String itemId,
    required String itemName,
    required double price,
    String? currency,
    int? quantity,
  }) async {
    await logEvent(
      name: 'add_to_cart',
      parameters: {
        'item_id': itemId,
        'item_name': itemName,
        'price': price,
        if (currency != null) 'currency': currency,
        if (quantity != null) 'quantity': quantity,
      },
    );
  }

  /// Log search event
  Future<void> logSearch(String searchTerm) async {
    await logEvent(
      name: 'search',
      parameters: {'search_term': searchTerm},
    );
  }

  /// Log share event
  Future<void> logShare({
    required String contentType,
    required String itemId,
    String? method,
  }) async {
    await logEvent(
      name: 'share',
      parameters: {
        'content_type': contentType,
        'item_id': itemId,
        if (method != null) 'method': method,
      },
    );
  }

  /// Set user ID
  Future<void> setUserId(String? userId) async {
    try {
      await _analytics.setUserId(id: userId);
      logger.debug('User ID set: $userId');
    } on Exception catch (e) {
      logger.error('Failed to set user ID', e);
    }
  }

  /// Set user property
  Future<void> setUserProperty({
    required String name,
    required String? value,
  }) async {
    try {
      await _analytics.setUserProperty(name: name, value: value);
      logger.debug('User property set: $name = $value');
    } on Exception catch (e) {
      logger.error('Failed to set user property: $name', e);
    }
  }

  /// Set current screen
  Future<void> setCurrentScreen({
    required String screenName,
    String? screenClassOverride,
  }) async {
    try {
      await _analytics.logScreenView(
        screenName: screenName,
        screenClass: screenClassOverride ?? 'Flutter',
      );
      logger.debug('Current screen set: $screenName');
    } on Exception catch (e) {
      logger.error('Failed to set current screen', e);
    }
  }

  /// Reset analytics data
  Future<void> resetAnalyticsData() async {
    try {
      await _analytics.resetAnalyticsData();
      logger.debug('Analytics data reset');
    } on Exception catch (e) {
      logger.error('Failed to reset analytics data', e);
    }
  }

  /// Set analytics collection enabled
  Future<void> setAnalyticsCollectionEnabled({required bool enabled}) async {
    try {
      await _analytics.setAnalyticsCollectionEnabled(enabled);
      logger.debug('Analytics collection enabled: $enabled');
    } on Exception catch (e) {
      logger.error('Failed to set analytics collection', e);
    }
  }

  /// Set session timeout duration
  Future<void> setSessionTimeoutDuration(Duration duration) async {
    try {
      await _analytics.setSessionTimeoutDuration(duration);
      logger.debug('Session timeout set: ${duration.inMinutes} minutes');
    } on Exception catch (e) {
      logger.error('Failed to set session timeout', e);
    }
  }
}
