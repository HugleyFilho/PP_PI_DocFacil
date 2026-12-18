import 'package:flutter/foundation.dart';

String get apiBaseUrl {
  const personalizado = String.fromEnvironment('API_URL');
  if (personalizado.isNotEmpty) return personalizado;
  if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {

    return 'http://10.0.2.2:5000/api';
  }
  return 'http://localhost:5000/api';
}
