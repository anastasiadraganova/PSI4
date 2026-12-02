import 'models.dart';
import 'rates_parser.dart';
import 'series_cache.dart';
import 'telemetry.dart';

// Интерфейс хранилища нужен тем, кто создаёт репозиторий.
export 'series_cache.dart' show KeyValueStore;

/// Загружает тело ответа по адресу. Бросает исключение при любой неудаче.
typedef Fetcher = Future<String> Function(Uri uri);

const String sourceName = 'Frankfurter (курсы ЕЦБ)';

/// Ряды курсов: сначала сеть, при неудаче — последний сохранённый ответ.
class RatesRepository {
  RatesRepository({
    required Fetcher fetch,
    required KeyValueStore store,
    DateTime Function()? now,
    Telemetry telemetry = const NoopTelemetry(),
  })  : _fetch = fetch,
        _cache = SeriesCache(store),
        _now = now ?? DateTime.now,
        _telemetry = telemetry;

  final Fetcher _fetch;
  final SeriesCache _cache;
  final DateTime Function() _now;
  final Telemetry _telemetry;

  static Uri seriesUri(String from, String to, DateTime start, DateTime end) {
    return Uri.parse(
      'https://api.frankfurter.dev/v1/${isoDay(start)}..${isoDay(end)}?base=$from&symbols=$to',
    );
  }

  /// Курс пары за последние [days] дней.
  Future<SeriesResult> loadSeries(String from, String to, int days) async {
    final now = _now();
    final end = DateTime(now.year, now.month, now.day);
    final start = end.subtract(Duration(days: days));

    // Одинаковые валюты: курс всегда 1, сеть не нужна.
    if (from == to) {
      return SeriesResult(
        points: [for (var i = days; i >= 0; i--) RatePoint(end.subtract(Duration(days: i)), 1)],
        fromCache: false,
        fetchedAt: now,
      );
    }

    final key = SeriesCache.keyFor(from, to, days);
    final input = {'from': from, 'to': to, 'days': days};
    try {
      final body = await _fetch(seriesUri(from, to, start, end));
      // Источник может добавить предыдущий рабочий день — он вне периода.
      final points = parseSeries(body, to).where((p) => !p.date.isBefore(start)).toList();
      if (points.isEmpty) {
        throw const RatesException('Источник не вернул данных за период.');
      }

      await _cache.save(key, points, now);
      _telemetry.track('load-series', input: input, output: {'source': 'network', 'points': points.length});
      return SeriesResult(points: points, fromCache: false, fetchedAt: now);
    } catch (error) {
      final cached = await _cache.read(key);
      final message = _describe(error);
      _telemetry.track('load-series', input: input, output: {
        'source': cached != null ? 'cache' : 'none',
        'error': message,
      });
      if (cached != null) {
        return cached;
      }
      throw RatesException(message);
    }
  }

  static String _describe(Object error) {
    if (error is RatesException) {
      return error.message;
    }
    if (error is FormatException) {
      return 'Источник вернул некорректные данные.';
    }
    return 'Не удалось получить курсы. Проверьте подключение к интернету.';
  }
}
