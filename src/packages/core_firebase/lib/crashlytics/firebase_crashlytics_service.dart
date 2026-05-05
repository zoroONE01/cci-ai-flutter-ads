import 'dart:async';

import 'package:core/utils/logger.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart'
    as fb_crashlytics;
import 'package:flutter/foundation.dart';

/// Firebase crashlytics service
///
/// Provides crash reporting and error tracking
class FirebaseCrashlyticsService {
  // Logger removed('FirebaseCrashlyticsService');

  FirebaseCrashlyticsService({
    fb_crashlytics.FirebaseCrashlytics? crashlytics,
  }) : _crashlytics =
            crashlytics ?? fb_crashlytics.FirebaseCrashlytics.instance;
  final fb_crashlytics.FirebaseCrashlytics _crashlytics;

  /// Initialize crashlytics
  Future<void> initialize() async {
    // Pass all uncaught errors from the framework to Crashlytics.
    FlutterError.onError = _crashlytics.recordFlutterFatalError;

    // Pass all uncaught asynchronous errors to Crashlytics
    PlatformDispatcher.instance.onError = (error, stack) {
      _crashlytics.recordError(error, stack, fatal: true);
      return true;
    };

    logger.info('Crashlytics initialized');
  }

  /// Record error
  Future<void> recordError(
    dynamic exception,
    StackTrace? stack, {
    dynamic reason,
    Iterable<Object> information = const [],
    bool? printDetails,
    bool fatal = false,
  }) async {
    try {
      await _crashlytics.recordError(
        exception,
        stack,
        reason: reason,
        information: information,
        printDetails: printDetails,
        fatal: fatal,
      );
      logger.error('Error recorded to Crashlytics', exception);
    } on Exception catch (e) {
      logger.error('Failed to record error to Crashlytics', e);
    }
  }

  /// Record Flutter error
  Future<void> recordFlutterError(FlutterErrorDetails errorDetails) async {
    try {
      await _crashlytics.recordFlutterError(errorDetails);
      logger.error('Flutter error recorded to Crashlytics');
    } on Exception catch (e) {
      logger.error('Failed to record Flutter error to Crashlytics', e);
    }
  }

  /// Log message
  Future<void> log(String message) async {
    try {
      await _crashlytics.log(message);
    } on Exception catch (e) {
      logger.error('Failed to log message to Crashlytics', e);
    }
  }

  /// Set user identifier
  Future<void> setUserIdentifier(String identifier) async {
    try {
      await _crashlytics.setUserIdentifier(identifier);
      logger.debug('User identifier set: $identifier');
    } on Exception catch (e) {
      logger.error('Failed to set user identifier', e);
    }
  }

  /// Set custom key
  Future<void> setCustomKey(String key, Object value) async {
    try {
      await _crashlytics.setCustomKey(key, value);
      logger.debug('Custom key set: $key = $value');
    } on Exception catch (e) {
      logger.error('Failed to set custom key', e);
    }
  }

  /// Check if crashlytics collection is enabled
  bool isCrashlyticsCollectionEnabled() {
    try {
      return _crashlytics.isCrashlyticsCollectionEnabled;
    } on Exception catch (e) {
      logger.error('Failed to check crashlytics status', e);
      return false;
    }
  }

  /// Set crashlytics collection enabled
  Future<void> setCrashlyticsCollectionEnabled({required bool enabled}) async {
    try {
      await _crashlytics.setCrashlyticsCollectionEnabled(enabled);
      logger.debug('Crashlytics collection enabled: $enabled');
    } on Exception catch (e) {
      logger.error('Failed to set crashlytics collection', e);
    }
  }

  /// Check for unsent reports
  Future<bool> checkForUnsentReports() async {
    try {
      return await _crashlytics.checkForUnsentReports();
    } on Exception catch (e) {
      logger.error('Failed to check for unsent reports', e);
      return false;
    }
  }

  /// Send unsent reports
  Future<void> sendUnsentReports() async {
    try {
      await _crashlytics.sendUnsentReports();
      logger.debug('Unsent reports sent');
    } on Exception catch (e) {
      logger.error('Failed to send unsent reports', e);
    }
  }

  /// Delete unsent reports
  Future<void> deleteUnsentReports() async {
    try {
      await _crashlytics.deleteUnsentReports();
      logger.debug('Unsent reports deleted');
    } on Exception catch (e) {
      logger.error('Failed to delete unsent reports', e);
    }
  }

  /// Test crash (use only for testing)
  void crash() {
    _crashlytics.crash();
  }
}
