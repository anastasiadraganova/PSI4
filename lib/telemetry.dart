import 'dart:convert';
import 'dart:math';

import 'package:http/http.dart' as http;

/// Сбор событий приложения. Ошибки отправки не должны влиять на работу UI.
abstract class Telemetry {
  void track(String name, {Map<String, Object?> input, Map<String, Object?> output});
}

/// Ничего не отправляет: используется, когда ключи Langfuse не заданы, и в тестах.
class NoopTelemetry implements Telemetry {
  const NoopTelemetry();

  @override
  void track(String name, {Map<String, Object?> input = const {}, Map<String, Object?> output = const {}}) {}
}

/// Трассы в Langfuse через публичный Ingestion API.
///
/// Ключи передаются при сборке:
/// `flutter run --dart-define=LANGFUSE_PUBLIC_KEY=pk-... --dart-define=LANGFUSE_SECRET_KEY=sk-...`
class LangfuseTelemetry implements Telemetry {
  LangfuseTelemetry({
    required String publicKey,
    required String secretKey,
    String host = 'https://cloud.langfuse.com',
    http.Client? client,
  })  : _endpoint = Uri.parse('$host/api/public/ingestion'),
        _auth = 'Basic ${base64Encode(utf8.encode('$publicKey:$secretKey'))}',
        _client = client ?? http.Client();

  final Uri _endpoint;
  final String _auth;
  final http.Client _client;
  final Random _random = Random.secure();

  /// Langfuse, если ключи заданы через --dart-define, иначе [NoopTelemetry].
  static Telemetry fromEnvironment() {
    const publicKey = String.fromEnvironment('LANGFUSE_PUBLIC_KEY');
    const secretKey = String.fromEnvironment('LANGFUSE_SECRET_KEY');
    const host = String.fromEnvironment('LANGFUSE_HOST', defaultValue: 'https://cloud.langfuse.com');
    if (publicKey.isEmpty || secretKey.isEmpty) {
      return const NoopTelemetry();
    }
    return LangfuseTelemetry(publicKey: publicKey, secretKey: secretKey, host: host);
  }

  @override
  void track(String name, {Map<String, Object?> input = const {}, Map<String, Object?> output = const {}}) {
    final now = DateTime.now().toUtc().toIso8601String();
    final body = jsonEncode({
      'batch': [
        {
          'id': _id(),
          'timestamp': now,
          'type': 'trace-create',
          'body': {
            'id': _id(),
            'name': name,
            'timestamp': now,
            'input': input,
            'output': output,
            'tags': ['currency-converter'],
          },
        },
      ],
    });

    // Отправка «в фоне»: результат не ждём, сбой сети игнорируем.
    _client
        .post(_endpoint, headers: {'Authorization': _auth, 'Content-Type': 'application/json'}, body: body)
        .timeout(const Duration(seconds: 5))
        .then((_) {}, onError: (_) {});
  }

  String _id() => List.generate(16, (_) => _random.nextInt(256).toRadixString(16).padLeft(2, '0')).join();
}
