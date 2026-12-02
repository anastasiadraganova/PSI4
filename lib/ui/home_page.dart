import 'package:flutter/material.dart';

import '../currencies.dart';
import '../rates_repository.dart';
import '../telemetry.dart';
import 'converter_tab.dart';
import 'theme.dart';
import 'trend_tab.dart';

class HomePage extends StatefulWidget {
  const HomePage({
    super.key,
    required this.repository,
    this.telemetry = const NoopTelemetry(),
  });

  final RatesRepository repository;
  final Telemetry telemetry;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  String _from = 'USD';
  String _to = 'EUR';
  int _tab = 0;

  static const _titles = ['Конвертер', 'Неделя', 'Месяц'];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    // Ключ с парой валют: при её смене вкладка создаётся заново и
    // перезагружает данные.
    final pair = '$_from-$_to';
    final body = switch (_tab) {
      0 => ConverterTab(
        key: ValueKey('c-$pair'),
        repository: widget.repository,
        telemetry: widget.telemetry,
        from: _from,
        to: _to,
      ),
      1 => TrendTab(
        key: ValueKey('w-$pair'),
        repository: widget.repository,
        from: _from,
        to: _to,
        days: 7,
      ),
      _ => TrendTab(
        key: ValueKey('m-$pair'),
        repository: widget.repository,
        from: _from,
        to: _to,
        days: 30,
      ),
    };

    return Scaffold(
      body: Stack(
        children: [
          const Positioned.fill(child: _Aurora()),
          SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 4),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Курсы валют',
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: theme.colorScheme.primary,
                        ),
                      ),
                      Text(
                        _titles[_tab],
                        style: theme.textTheme.headlineMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                  child: _PairSelector(
                    from: _from,
                    to: _to,
                    onFrom: (v) => setState(() => _from = v),
                    onTo: (v) => setState(() => _to = v),
                    onSwap: () => setState(() {
                      final from = _from;
                      _from = _to;
                      _to = from;
                    }),
                  ),
                ),
                Expanded(child: body),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (index) => setState(() => _tab = index),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.currency_exchange_outlined),
            selectedIcon: Icon(Icons.currency_exchange),
            label: 'Конвертер',
          ),
          NavigationDestination(
            icon: Icon(Icons.show_chart_outlined),
            selectedIcon: Icon(Icons.show_chart),
            label: 'Неделя',
          ),
          NavigationDestination(
            icon: Icon(Icons.calendar_month_outlined),
            selectedIcon: Icon(Icons.calendar_month),
            label: 'Месяц',
          ),
        ],
      ),
    );
  }
}

/// Выбор пары валют: два списка и круглая кнопка «поменять местами».
class _PairSelector extends StatelessWidget {
  const _PairSelector({
    required this.from,
    required this.to,
    required this.onFrom,
    required this.onTo,
    required this.onSwap,
  });

  final String from;
  final String to;
  final ValueChanged<String> onFrom;
  final ValueChanged<String> onTo;
  final VoidCallback onSwap;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Expanded(child: _box(context, 'Из', from, onFrom)),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: IconButton.filledTonal(
                tooltip: 'Поменять местами',
                icon: const Icon(Icons.swap_horiz),
                onPressed: onSwap,
              ),
            ),
            Expanded(child: _box(context, 'В', to, onTo)),
          ],
        ),
      ),
    );
  }

  Widget _box(
    BuildContext context,
    String label,
    String value,
    ValueChanged<String> onChanged,
  ) {
    return DropdownButtonFormField<String>(
      initialValue: value,
      key: ValueKey('$label-$value'),
      decoration: InputDecoration(labelText: label),
      borderRadius: BorderRadius.circular(14),
      items: [
        for (final code in currencies)
          DropdownMenuItem(
            value: code,
            child: Text(
              code,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
      ],
      onChanged: (code) {
        if (code != null) onChanged(code);
      },
    );
  }
}

/// «Аура» за шапкой: два размытых пятна — акцентное и зелёное (цвет роста).
class _Aurora extends StatelessWidget {
  const _Aurora();

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final dark = Theme.of(context).brightness == Brightness.dark;
    return IgnorePointer(
      child: Stack(
        children: [
          Positioned(
            top: -140,
            left: -100,
            child: _glow(palette.accent, dark ? 0.30 : 0.20, 380),
          ),
          Positioned(
            top: -120,
            right: -120,
            child: _glow(palette.up, dark ? 0.18 : 0.12, 320),
          ),
        ],
      ),
    );
  }

  static Widget _glow(Color color, double alpha, double size) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [
            color.withValues(alpha: alpha),
            color.withValues(alpha: 0),
          ],
        ),
      ),
    );
  }
}
