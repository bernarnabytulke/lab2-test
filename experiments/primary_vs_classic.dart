// Експеримент: той самий клас класичним записом і первинним конструктором
// (Dart 3.13).
class ReadingClassic {
  ReadingClassic(this.previous, this.current, this.tariff, this.meter);

  final double previous;
  final double current;
  final double tariff;
  final String meter;

  double get cost => (current - previous) * tariff;

  @override
  String toString() => 'Reading($previous -> $current, x$tariff, $meter)';
}

class ReadingPrimary(
  final double previous,
  final double current,
  final double tariff,
  final String meter,
) {
  double get cost => (current - previous) * tariff;

  @override
  String toString() => 'Reading($previous -> $current, x$tariff, $meter)';
}

void main() {
  final a = ReadingClassic(12000, 12150.5, 4.32, 'EL-100231');
  final b = ReadingPrimary(12000, 12150.5, 4.32, 'EL-100231');
  print(a);
  print(b);
  print('Однакова поведінка: ${a.toString() == b.toString() && a.cost == b.cost}');
}
