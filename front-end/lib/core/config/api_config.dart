import 'package:flutter/foundation.dart';

class ApiConfig {
  static String get baseUrl {
    if (kIsWeb) {
      return 'http://127.0.0.1:8000/api/v1';
    }
    // Android Emulator routes 10.0.2.2 to your laptop's 127.0.0.1
    return 'http://10.0.2.2:8000/api/v1';
  }
}