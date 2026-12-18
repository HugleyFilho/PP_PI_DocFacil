import 'package:flutter/foundation.dart';

/// Endereço da API Flask.
///
/// Pode ser trocado na execução:
///   flutter run --dart-define=API_URL=http://192.168.0.10:5000/api
String get apiBaseUrl {
  const personalizado = String.fromEnvironment('API_URL');
  if (personalizado.isNotEmpty) return personalizado;
  if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
    // No emulador Android, 10.0.2.2 aponta para o computador host.
    return 'http://10.0.2.2:5000/api';
  }
  return 'http://localhost:5000/api';
}
