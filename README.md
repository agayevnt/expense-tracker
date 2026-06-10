# 💸 Expense Tracker — Учёт расходов

Flutter приложение для Android с учётом расходов, категориями и статистикой.

## Функции
- ➕ Добавление расходов (сумма, категория, дата, примечание)
- 📋 Список расходов по месяцам, удаление свайпом
- 📊 Статистика: круговая диаграмма по категориям, столбчатый график по дням
- 💾 Локальное хранение (SQLite, без интернета)
- 🌙 Поддержка тёмной темы

## Как собрать APK

### 1. Установить Flutter
```bash
# macOS / Linux
git clone https://github.com/flutter/flutter.git
export PATH="$PATH:`pwd`/flutter/bin"

# Windows — скачать с flutter.dev
```

### 2. Скопировать проект и установить зависимости
```bash
cd expense_tracker
flutter pub get
```

### 3. Добавить поддержку русского языка в pubspec.yaml
Уже включено. Но нужно добавить в `lib/main.dart`:
```dart
import 'package:intl/date_symbol_data_local.dart';
// В main():
await initializeDateFormatting('ru', null);
```

### 4. Собрать APK
```bash
# Обычный APK (universal)
flutter build apk --release

# Меньший размер — отдельно по архитектурам
flutter build apk --split-per-abi --release
```

APK будет в: `build/outputs/flutter-apk/app-release.apk`

### 5. Установить на телефон
```bash
adb install build/outputs/flutter-apk/app-release.apk
# или перекинуть файл вручную
```

## Структура проекта
```
lib/
  main.dart                  # точка входа
  models/
    expense.dart             # модель + категории
    database_helper.dart     # SQLite CRUD
  screens/
    home_screen.dart         # навигация
    expenses_screen.dart     # список расходов
    add_expense_screen.dart  # форма добавления
    stats_screen.dart        # графики
```

## Зависимости
- `sqflite` — локальная база данных
- `fl_chart` — графики
- `intl` — форматирование дат на русском
- `uuid` — уникальные ID записей
