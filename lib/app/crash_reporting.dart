import 'dart:async';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';

/// Sends uncaught errors to Firebase Crashlytics. Debug builds only print
/// them. Reports name no user: nothing that identifies one is attached.
Future<void> startCrashReporting() async {
  final crashlytics = FirebaseCrashlytics.instance;
  await crashlytics.setCrashlyticsCollectionEnabled(!kDebugMode);
  if (kDebugMode) return;
  FlutterError.onError = crashlytics.recordFlutterFatalError;
  // Errors outside Flutter's own callbacks, such as an unawaited future.
  PlatformDispatcher.instance.onError = (error, stack) {
    unawaited(crashlytics.recordError(error, stack, fatal: true));
    return true;
  };
}
