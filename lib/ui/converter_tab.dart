import 'package:flutter/material.dart';

import '../amount.dart';
import '../conversion.dart';
import '../models.dart';
import '../rates_repository.dart';
import '../telemetry.dart';
import 'common.dart';
import 'theme.dart';

/// Экран конвертации: сумма, результат, дата курса и источник.
class ConverterTab extends StatefulWidget {
  const ConverterTab({
    super.key,
    required this.repository,
    required this.from,
    required this.to,
    this.telemetry = const NoopTelemetry(),
  });

  final RatesRepository repository;
  final Telemetry telemetry;
  final String from;
  final String to;

  @override
  State<ConverterTab> createState() => _ConverterTabState();
}

class _ConverterTabState extends State<ConverterTab> {
  final _amount = TextEditingController();
  late Future<SeriesResult> _rates;
  String? _error;
  Conversion? _conversion;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  // Последняя точка недельного ряда — актуальный курс.
  void _load() {
    _rates = widget.repository.loadSeries(widget.from, widget.to, 7);
  }

  void _convert(RatePoint latest) {
    final amount = validateAmount(_amount.text);
    setState(() {
      if (amount.isValid) {
        _error = null;
        _conversion = Conversion(
          amount: amount.value!,
          from: widget.from,
          to: widget.to,
          rate: latest.rate,
        );
      } else {
        _error = amount.error;
        _conversion = null;
      }
    });
    widget.telemetry.track(
      'convert',
      input: {
        'amount': _amount.text.trim(),
        'from': widget.from,
        'to': widget.to,
      },
      output: _conversion != null
          ? {'result': _conversion!.formattedResult, 'rate': latest.rate}
          : {'error': _error},
    );
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<SeriesResult>(
      future: _rates,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return ErrorView(
            message: '${snapshot.error}',
            onRetry: () => setState(_load),
          );
        }

        final data = snapshot.data!;
        final latest = data.points.last;
        final theme = Theme.of(context);
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            CacheBanner(result: data),
            TextField(
              controller: _amount,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              style: theme.textTheme.headlineSmall,
              decoration: InputDecoration(
                labelText: 'Сумма',
                hintText: '0',
                suffixText: widget.from,
                errorText: _error,
              ),
              // Изменение ввода скрывает старый результат и ошибку.
              onChanged: (_) => setState(() {
                _error = null;
                _conversion = null;
              }),
            ),
            const SizedBox(height: 12),
            // Активная кнопка «светится» акцентным цветом.
            AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                boxShadow: [
                  if (_amount.text.trim().isNotEmpty)
                    BoxShadow(
                      color: theme.colorScheme.primary.withValues(alpha: 0.40),
                      blurRadius: 22,
                      spreadRadius: -4,
                      offset: const Offset(0, 8),
                    ),
                ],
              ),
              child: FilledButton.icon(
                // Кнопка неактивна, пока сумма не введена.
                onPressed: _amount.text.trim().isEmpty
                    ? null
                    : () => _convert(latest),
                icon: const Icon(Icons.currency_exchange),
                label: const Text('Конвертировать'),
              ),
            ),
            const SizedBox(height: 16),
            _ResultCard(
              amount: _conversion == null ? null : _amount.text.trim(),
              result: _conversion?.formattedResult,
              from: widget.from,
              to: widget.to,
              rate: latest.rate,
            ),
            const SizedBox(height: 12),
            InfoLine(
              icon: Icons.event,
              text: 'Курс на ${formatDate(latest.date)}',
            ),
            const InfoLine(
              icon: Icons.account_balance,
              text: 'Источник: $sourceName',
            ),
          ],
        );
      },
    );
  }
}

/// Крупная карточка с результатом и курсом за единицу.
class _ResultCard extends StatelessWidget {
  const _ResultCard({
    required this.amount,
    required this.result,
    required this.from,
    required this.to,
    required this.rate,
  });

  final String? amount;
  final String? result;
  final String from;
  final String to;
  final double rate;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    // Нейтральная карточка: крупная цифра — контрастная, подписи и курс — приглушённые.
    final palette = AppPalette.of(context);
    final active = result != null;
    // Пока результата нет — обычная карточка; с результатом — акцентная рамка и свечение.
    return AnimatedContainer(
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeOutCubic,
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: active
              ? palette.accent.withValues(alpha: 0.6)
              : palette.border,
          width: active ? 1.5 : 1,
        ),
        boxShadow: [
          if (active)
            BoxShadow(
              color: palette.accent.withValues(alpha: 0.28),
              blurRadius: 32,
              spreadRadius: -6,
              offset: const Offset(0, 12),
            ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              result == null ? 'Введите сумму' : '$amount $from =',
              style: TextStyle(color: scheme.onSurfaceVariant),
            ),
            const SizedBox(height: 4),
            // Новая сумма плавно «всплывает».
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              transitionBuilder: (child, animation) => FadeTransition(
                opacity: animation,
                child: SlideTransition(
                  position: Tween(
                    begin: const Offset(0, 0.25),
                    end: Offset.zero,
                  ).animate(animation),
                  child: child,
                ),
              ),
              child: Text(
                result == null ? '—' : '$result $to',
                key: ValueKey(result),
                style: theme.textTheme.displaySmall?.copyWith(
                  color: scheme.onSurface,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: scheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                '1 $from = ${rate.toStringAsFixed(4)} $to',
                style: TextStyle(
                  color: scheme.onSurfaceVariant,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
