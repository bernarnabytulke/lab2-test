# Лабораторна робота 2. Об'єктно-орієнтована модель (Dart)

Варіант 11: показання лічильників. Програма лабораторної роботи 1 переписана на
класи; функції розбору й агрегації збережені, але працюють з об'єктами.

## Запуск

```
dart pub get
dart run bin/lab2.dart
dart analyze
dart format .
dart fix --dry-run
```

## Структура

| Файл | Зміст |
|------|-------|
| `lib/entity.dart` | абстрактний клас `Entity`, домішка `Auditable on Entity` |
| `lib/service_type.dart` | перелічення `ServiceType` з полями, конструктором, методами |
| `lib/reading.dart` | незмінний клас `Reading`: `fromCsv`, `cached`, `tryParse`, `==`, `hashCode` |
| `lib/meter.dart` | клас `Meter` (константний конструктор) |
| `lib/status.dart` | запечатана ієрархія `ReadingStatus` (`Idle`, `Normal`, `High`), `penaltyRate` |
| `lib/repository.dart` | узагальнене сховище `Repository<T extends Entity>` |
| `lib/date_extension.dart`, `lib/reading_stats.dart` | методи розширення |
| `bin/lab2.dart` | демонстрація |
| `experiments/` | експерименти з методички (виключені з `dart analyze`) |

## Ключові рішення

- **Незмінність.** Усі поля `final`. Конструктор `Reading` не константний,
  бо `DateTime` не має константних конструкторів; `Meter` — константний.
- **Розбір.** `Reading.fromCsv` — іменований конструктор, який кидає
  `FormatException`. Для очікуваних помилок залишено `Reading.tryParse`, що
  повертає запис `(reading, error)` без винятків, як у лабораторній 1.
- **Фабричний конструктор.** `Reading.cached` повертає наявний екземпляр
  для того самого рядка.
- **Домішка `Auditable on Entity`.** Підмішується до `Reading` і `Meter`.
  Спадкування не підходить: домішка потрібна лише частині нащадків `Entity`,
  а клас може мати лише один суперклас. `on` обмежує коло класів і відкриває
  доступ до `id` усередині домішки.
- **`Repository<T extends Entity>`.** Обмеження гарантує наявність `id`,
  тому сховище індексує елементи, нічого не знаючи про конкретний `T`.
  Без обмеження `item.id` не скомпілювалося б.
- **Запечатана ієрархія.** `switch` у `penaltyRate` не має `default`, тому
  додавання підтипу спричиняє помилку компіляції (див. експеримент у CI).

## Результати перевірок

(Вставити з GitHub Actions: `dart analyze`, `dart fix --dry-run`,
`dart format`, вивід програми та експериментів.)
