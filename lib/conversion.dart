/// Результат конвертации: сумма в исходной валюте, курс и итог.
class Conversion {
  const Conversion({required this.amount, required this.from, required this.to, required this.rate});

  final double amount;
  final String from;
  final String to;

  /// Сколько единиц [to] стоит одна единица [from].
  final double rate;

  double get result => amount * rate;

  String get formattedResult => result.toStringAsFixed(2);

  String get formattedRate => rate.toStringAsFixed(4);
}
