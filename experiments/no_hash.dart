// Експеримент: == без hashCode. Папка experiments виключена з аналізу.
class WithHash {
  WithHash(this.x);
  final int x;

  @override
  bool operator ==(Object other) => other is WithHash && x == other.x;

  @override
  int get hashCode => x.hashCode;
}

class WithoutHash {
  WithoutHash(this.x);
  final int x;

  @override
  bool operator ==(Object other) => other is WithoutHash && x == other.x;
}

void main() {
  final good = {WithHash(1), WithHash(1)};
  final bad = {WithoutHash(1), WithoutHash(1)};
  print('З hashCode:   розмір Set = ${good.length}');
  print('Без hashCode: розмір Set = ${bad.length}');
  print('WithoutHash(1) == WithoutHash(1): ${WithoutHash(1) == WithoutHash(1)}');
  print('Той самий об’єкт у Set знаходиться: '
      '${bad.contains(bad.first)}');
  print('Новий рівний об’єкт у Set знаходиться: '
      '${bad.contains(WithoutHash(1))}');
}
