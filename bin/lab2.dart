import 'package:lab2/lab2.dart';

const rawData = <String>[
  '2024-01-31;Електроенергія;12000.0;12150.5;4.32;EL-100231',
  '2024-02-29;Електроенергія;12150.5;12290.0;4.32;EL-100231',
  '2024-03-31;Електроенергія;12290.0;12410.0;4.32;EL-100231',
  '2024-04-30;Електроенергія;12410.0;12500.0;4.32;EL-100231',
  '2024-01-31;Вода;350.2;358.7;42.50;WT-204518',
  '2024-02-29;Вода;358.7;366.1;42.50;WT-204518',
  '2024-03-31;Вода;366.1;373.9;42.50;WT-204518',
  '2024-04-30;Вода;373.9;380.2;42.50;WT-204518',
  '2024-01-31;Газ;800.0;880.0;7.96;GS-310774',
  '2024-02-29;Газ;880.0;950.0;7.96;GS-310774',
  '2024-03-31;Газ;950.0;1000.0;7.96;GS-310774',
  '2024-04-30;Газ;1000.0;1030.0;7.96;GS-310774',
  '2024-01-31;Опалення;45.0;52.0;1900.00;HT-408812',
  '2024-02-29;Опалення;52.0;61.5;1900.00;HT-408812',
  '2024-03-31;Опалення;61.5;68.0;1900.00;HT-408812',
  // Пошкоджені рядки:
  '2024-05-31;Вода;380.2;388.0',
  '2024-05-31;Газ;1030.0;багато;7.96;GS-310774',
  '31.05.2024;Електроенергія;12500.0;12600.0;4.32;EL-100231',
  '2024-05-31;Електроенергія;12600.0;12400.0;-4.32;el-1',
];

void main() {
  final readings = Repository<Reading>();
  final meters = Repository<Meter>();
  final errors = <String>[];

  for (final (i, line) in rawData.indexed) {
    final parsed = Reading.tryParse(line);
    final reading = parsed.reading;
    if (reading == null) {
      errors.add('Рядок ${i + 1}: ${parsed.error}');
      continue;
    }
    final violations = reading.validate();
    if (violations.isNotEmpty) {
      errors.add('Рядок ${i + 1}: ${violations.join('; ')}');
      continue;
    }
    readings.add(reading);
    meters.add(Meter(reading.meter, reading.service));
  }
  print('Показань: ${readings.length}, лічильників: ${meters.length}');
  errors.forEach(print);

  print('\n--- Конструктори ---');
  final a = Reading.cached(rawData.first);
  final b = Reading.cached(rawData.first);
  final c = Reading.fromCsv(rawData.first);
  print('cached: identical(a, b) = ${identical(a, b)}');
  print('fromCsv: identical(a, c) = ${identical(a, c)}, a == c: ${a == c}');
  print('Set із двох рівних об’єктів: ${{a, c}.length} елемент(ів)');
  try {
    Reading.fromCsv(rawData[17]);
  } on FormatException catch (e) {
    print('fromCsv(некоректний рядок): ${e.message}');
  }

  print('\n--- Статуси (sealed + switch + when) ---');
  for (final r in readings.where((r) => r.service == ServiceType.heating)) {
    final penalty = penaltyRate(r.status).toStringAsFixed(2);
    print('${r.id}: ${r.status.describe()}, штраф $penalty');
  }
  final high = readings.all.map((r) => r.status).whereType<High>().firstOrNull;
  if (high case High(:final excess) when excess > 1) {
    print('Перше значне перевищення: ${excess.toStringAsFixed(1)}');
  }

  print('\n--- Домішка Auditable (Reading і Meter) ---');
  print(readings.all.first.auditTag);
  print(meters.all.first.auditTag);

  print('\n--- Перелічення ---');
  for (final s in ServiceType.values) {
    print('${s.title}: норма ${s.format(s.monthlyNorm)}');
  }

  print('\n--- Розширення, запис, сховище ---');
  final (total: sum, average: mean, max: peak) = readings.all.summarize();
  print('Сума: ${sum.toStringAsFixed(2)}, середнє: ${mean.toStringAsFixed(2)}');
  print('Найдорожче: ${peak?.id}');
  readings.groupBy((r) => r.service).forEach((s, list) {
    print('${s.title}: ${list.totalCost.toStringAsFixed(2)} грн');
  });
  final found = readings.findById('HT-408812@2024-02-29');
  print('findById: ${found?.service.title}, ${found?.date.isoDate}');
  final span = readings.all.last.date.daysSince(readings.all.first.date);
  print('Період спостережень: $span дн.');
}
