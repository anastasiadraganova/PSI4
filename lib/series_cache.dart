import 'dart:convert';

import 'models.dart';

/// Локальное хранилище строк, переживающее перезапуск приложения.
abstract class KeyValueStore {
  Future<String?> read(String key);
  Future<void> write(String key, String value);
}

/// Дата в формате ГГГГ-ММ-ДД (для адреса API и для кэша).
String isoDay(DateTime date) {
  String two(int n) => n.toString().padLeft(2, '0');
  return '${date.year}-${two(date.month)}-${two(date.day)}';
}

/// Кэш рядов курсов: превращает ряд в JSON и обратно поверх [KeyValueStore].
class SeriesCache {
  SeriesCache(this._store);

  final KeyValueStore _store;

  static String keyFor(String from, String to, int days) => 'series_${from}_${to}_$days';

  /// Сбой записи не бросает исключение: свежие данные всё равно покажутся.
  Future<void> save(String key, List<RatePoint> points, DateTime fetchedAt) async {
    try {
      await _store.write(
        key,
        jsonEncode({
          'fetchedAt': fetchedAt.toIso8601String(),
          'points': [
            for (final p in points) {'d': isoDay(p.date), 'r': p.rate},
          ],
        }),
      );
    } catch (_) {}
  }

  /// null — сохранённых данных нет или они повреждены.
  Future<SeriesResult?> read(String key) async {
    try {
      final raw = await _store.read(key);
      if (raw == null) {
        return null;
      }

      final json = jsonDecode(raw) as Map<String, dynamic>;
      final points = [
        for (final item in json['points'] as List<dynamic>)
          RatePoint(DateTime.parse(item['d'] as String), (item['r'] as num).toDouble()),
      ];
      if (points.isEmpty) {
        return null;
      }

      return SeriesResult(
        points: points,
        fromCache: true,
        fetchedAt: DateTime.parse(json['fetchedAt'] as String),
      );
    } catch (_) {
      return null;
    }
  }
}
