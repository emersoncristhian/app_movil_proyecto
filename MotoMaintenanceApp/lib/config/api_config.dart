import 'package:flutter/foundation.dart';

class ApiConfig {
  static String get baseUrl {
    const overrideUrl = String.fromEnvironment('API_URL');
    if (overrideUrl.isNotEmpty) return overrideUrl;
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:3000';
    }
    return 'http://localhost:3000';
  }
}
