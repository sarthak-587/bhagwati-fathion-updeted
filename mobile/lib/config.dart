import 'dart:io';
import 'package:flutter/foundation.dart';

class Config {
  // Configurable base URL for connecting to the FastAPI backend.
  // Using 10.0.2.2 for Android emulators to access the host loopback,
  // and localhost for iOS simulator, desktop, or web builds.
  static String get baseUrl {
    if (kIsWeb) {
      return 'http://localhost:8000';
    }
    try {
      if (Platform.isAndroid) {
        return 'http://10.0.2.2:8000';
      }
    } catch (_) {
      // Fallback if Platform queries fail (e.g. on web/other targets)
    }
    return 'http://localhost:8000';
  }
}
