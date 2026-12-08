import 'dart:developer' as developer;

import 'package:flutter/foundation.dart';

/// Typed failures surfaced to the UI. Messages shown to users come from
/// localizations, not from [detail].
sealed class AppFailure implements Exception {
  const AppFailure(this.detail);
  final String detail;

  @override
  String toString() => '$runtimeType: $detail';
}

class StorageFailure extends AppFailure {
  const StorageFailure(super.detail);
}

class ContentFailure extends AppFailure {
  const ContentFailure(super.detail);
}

/// Central error sink. Logs locally only; no crash-reporting service is
/// connected (see COST_ESTIMATES.md before adding one).
abstract final class ErrorReporter {
  static void install() {
    FlutterError.onError = (details) {
      FlutterError.presentError(details);
      report(details.exception, details.stack);
    };
    PlatformDispatcher.instance.onError = (error, stack) {
      report(error, stack);
      return true;
    };
  }

  static void report(Object error, StackTrace? stack) {
    developer.log(
      'Unhandled error',
      name: 'mvp',
      error: error,
      stackTrace: stack,
    );
  }
}
