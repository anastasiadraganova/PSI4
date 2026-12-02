<div align="center">

# 💱 Курсы валют

**Мобильный конвертер валют с графиками курса за неделю и месяц**

Лабораторная работа №4 · Flutter · Android и Windows

![Flutter](https://img.shields.io/badge/Flutter-3.47-02569B?logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-3.13-0175C2?logo=dart&logoColor=white)
![Android](https://img.shields.io/badge/Android-API%2036-3DDC84?logo=android&logoColor=white)
![Windows](https://img.shields.io/badge/Windows-desktop-0078D4?logo=windows&logoColor=white)
![Tests](https://img.shields.io/badge/tests-45%20passed-10B981)
![Langfuse](https://img.shields.io/badge/telemetry-Langfuse-111827)

<br>

<img src="docs/converter.png" width="250" alt="Конвертер">&nbsp;&nbsp;
<img src="docs/week.png" width="250" alt="Курс за неделю">&nbsp;&nbsp;
<img src="docs/month.png" width="250" alt="Курс за месяц">

<sub>Конвертер · Неделя · Месяц</sub>

</div>

---

## ✨ Возможности

| | |
|---|---|
| 💱 **Конвертер** | Сумма, пара из 14 валют, кнопка «поменять местами», крупный результат и курс за единицу |
| 📈 **Неделя и Месяц** | График курса, минимум, максимум, среднее, изменение в единицах и процентах, тенденция |
| 📴 **Без сети** | Показывается последний сохранённый ряд с датой получения; кэш переживает перезапуск |
| ⚠️ **Ошибки** | Понятное сообщение и кнопка «Повторить» при недоступном источнике или битом ответе |
| 🌗 **Светлая и тёмная тема** | Переключаются вместе с системной |
| 📊 **Телеметрия** | Конвертации и загрузки курсов отправляются в Langfuse (если заданы ключи) |

## 🎨 Дизайн

Палитра построена по правилу **60-30-10**: нейтральный фон, белые карточки и
один акцентный цвет только на главных элементах. Зелёный и красный — только
для смысла: рост и падение курса, ошибка ввода.

| Роль | Светлая | Тёмная |
|---|---|---|
| 60% фон | ![](https://img.shields.io/badge/%23F6F7F9-F6F7F9) | ![](https://img.shields.io/badge/%23121417-121417) |
| 30% карточки | ![](https://img.shields.io/badge/%23FFFFFF-FFFFFF) | ![](https://img.shields.io/badge/%231E2229-1E2229) |
| 10% акцент | ![](https://img.shields.io/badge/%232563EB-2563EB) | ![](https://img.shields.io/badge/%235E8BFF-5E8BFF) |
| Рост | ![](https://img.shields.io/badge/%23059669-059669) | ![](https://img.shields.io/badge/%2310B981-10B981) |
| Падение | ![](https://img.shields.io/badge/%23DC2626-DC2626) | ![](https://img.shields.io/badge/%23EF4444-EF4444) |

Мягкое свечение за шапкой, подсвеченная кнопка и плавное появление результата
делают интерфейс живым, не перегружая его. Вся палитра — в
[`lib/ui/theme.dart`](lib/ui/theme.dart).

## 🚀 Запуск

**Требования:** Flutter 3.47+, Android SDK (для эмулятора) или Visual Studio с
C++ (для Windows). Проверить окружение — `flutter doctor`.

```bash
flutter pub get
```

**На эмуляторе Android:**

```bash
flutter emulators                      # список эмуляторов
flutter emulators --launch <id>        # запустить
flutter run -d emulator-5554
```

**Как окно Windows:**

```bash
flutter run -d windows
```

**Собрать APK:**

```bash
flutter build apk --debug
```

> Первая сборка под Android идёт несколько минут — Gradle скачивает
> зависимости. Строка `Running Gradle task 'assembleDebug'...` долго не
> меняется, это нормально.

## 🧪 Тесты

```bash
flutter test                     # все тесты
flutter test --reporter expanded # по одному тесту в строке
flutter test --coverage          # с покрытием → coverage/lcov.info
flutter analyze                  # статический анализ
```

Тесты не ходят в сеть и не требуют устройства: сеть, хранилище и часы
подменяются через конструктор.

## 📊 Langfuse

Без ключей телеметрия выключена. Чтобы события уходили в Langfuse:

```bash
flutter run --dart-define=LANGFUSE_PUBLIC_KEY=pk-... --dart-define=LANGFUSE_SECRET_KEY=sk-...
# свой сервер: --dart-define=LANGFUSE_HOST=https://...
```

Трассы: `convert` (сумма, пара, результат или ошибка) и `load-series`
(источник: сеть / кэш / ошибка).

## 🏗 Архитектура

```mermaid
flowchart LR
    UI["UI<br/>HomePage · ConverterTab · TrendTab"] --> Repo[RatesRepository]
    UI --> Conv[Conversion]
    UI --> Stats[computeStats]
    Repo -->|Fetcher| Net[(Frankfurter API)]
    Repo --> Cache[SeriesCache]
    Cache -->|KeyValueStore| Prefs[(SharedPreferences)]
    Repo -.-> Tel[Telemetry]
    UI -.-> Tel
    Tel -.->|LangfuseTelemetry| LF[(Langfuse)]
```

Зависимости приходят через конструкторы и интерфейсы (`Fetcher`,
`KeyValueStore`, `Telemetry`), поэтому каждую часть можно подменить в тестах.

```text
lib/
  main.dart              запуск и MaterialApp
  currencies.dart        список валют
  models.dart            типы данных
  conversion.dart        расчёт конвертации
  amount.dart            проверка введённой суммы
  rates_parser.dart      разбор ответа источника
  rates_repository.dart  сеть + откат на сохранённые данные
  series_cache.dart      кэш рядов курсов
  stats.dart             статистика за период
  telemetry.dart         Langfuse и пустая реализация
  platform_io.dart       настоящие HTTP и хранилище
  ui/                    тема, экраны, график, общие виджеты
test/                    unit-тесты
```

## 🌐 Источник данных

[Frankfurter](https://frankfurter.dev) — бесплатный API с курсами
Европейского центрального банка, ключ не нужен. Один запрос возвращает ряд за
весь период:

```text
https://api.frankfurter.dev/v1/2026-08-31..2026-09-30?base=USD&symbols=EUR
```

Ограничения описаны в [REPORT.md](REPORT.md).

## 🌿 Ветки

| Ветка | Содержимое |
|-------|------------|
| `01-logic` | модели, разбор, статистика, валидация, репозиторий |
| `02-ui` | экраны и график |
| `03-tests` | unit-тесты и настройка сборки под Android |
| `04-design` | тема Material 3, карточки, график с заливкой |
| `05-report` | README и отчёт |
| `06-polish` | палитра 60-30-10, свечение, Langfuse, разделение по классам |

Каждая ветка основана на предыдущей; `main` содержит итоговую версию.
