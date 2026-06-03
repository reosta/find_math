/// 4 sayı + hedef için tüm çözümleri bulan brute-force solver.
/// 4 sayı için 4 binary tree yapısı × 24 permütasyon × 4³ operatör kombosu
/// = 7,680 ifade — milisaniyede çözülür.
class PuzzleSolver {
  static const _ops = ['+', '-', '×', '÷'];

  /// 4 sayıdan +,−,×,÷ ve parantezlerle ulaşılabilen tüm pozitif tam sayı
  /// hedefleri. Generator çözülebilir hedef seçmek için kullanır.
  static Set<int> reachableIntTargets(List<int> numbers) {
    assert(numbers.length == 4);
    final results = <int>{};
    for (final perm in _permutations(numbers)) {
      for (final ops in _opCombos) {
        for (var tree = 0; tree < 5; tree++) {
          final r = _evaluateTree(perm, ops, tree);
          if (r == null) continue;
          if (r > 0 && (r - r.roundToDouble()).abs() < 1e-9) {
            final asInt = r.round();
            if (asInt > 0 && asInt < 100000) results.add(asInt);
          }
        }
      }
    }
    return results;
  }

  /// Bu puzzle için (sayılar + hedef) tüm farklı çözüm ifadelerini string
  /// olarak döndürür. `maxResults` ile sınırlandırılabilir.
  static List<String> findSolutions(
    List<int> numbers,
    int target, {
    int maxResults = 50,
  }) {
    final results = <String>{};
    for (final perm in _permutations(numbers)) {
      for (final ops in _opCombos) {
        for (var tree = 0; tree < 5; tree++) {
          final r = _evaluateTree(perm, ops, tree);
          if (r != null && (r - target).abs() < 1e-9) {
            results.add(_treeToString(perm, ops, tree));
            if (results.length >= maxResults) return results.toList();
          }
        }
      }
    }
    return results.toList();
  }

  /// 4 operandlı 5 farklı parantezleme şekli (binary tree topology):
  /// 0: ((a ? b) ? c) ? d
  /// 1: (a ? (b ? c)) ? d
  /// 2: (a ? b) ? (c ? d)
  /// 3: a ? ((b ? c) ? d)
  /// 4: a ? (b ? (c ? d))
  static double? _evaluateTree(List<int> n, List<String> o, int tree) {
    final a = n[0].toDouble(),
        b = n[1].toDouble(),
        c = n[2].toDouble(),
        d = n[3].toDouble();
    switch (tree) {
      case 0:
        final r1 = _apply(a, b, o[0]);
        if (r1 == null) return null;
        final r2 = _apply(r1, c, o[1]);
        if (r2 == null) return null;
        return _apply(r2, d, o[2]);
      case 1:
        final r1 = _apply(b, c, o[1]);
        if (r1 == null) return null;
        final r2 = _apply(a, r1, o[0]);
        if (r2 == null) return null;
        return _apply(r2, d, o[2]);
      case 2:
        final r1 = _apply(a, b, o[0]);
        if (r1 == null) return null;
        final r2 = _apply(c, d, o[2]);
        if (r2 == null) return null;
        return _apply(r1, r2, o[1]);
      case 3:
        final r1 = _apply(b, c, o[1]);
        if (r1 == null) return null;
        final r2 = _apply(r1, d, o[2]);
        if (r2 == null) return null;
        return _apply(a, r2, o[0]);
      case 4:
        final r1 = _apply(c, d, o[2]);
        if (r1 == null) return null;
        final r2 = _apply(b, r1, o[1]);
        if (r2 == null) return null;
        return _apply(a, r2, o[0]);
    }
    return null;
  }

  static String _treeToString(List<int> n, List<String> o, int tree) {
    final a = n[0], b = n[1], c = n[2], d = n[3];
    switch (tree) {
      case 0:
        return '(($a ${o[0]} $b) ${o[1]} $c) ${o[2]} $d';
      case 1:
        return '($a ${o[0]} ($b ${o[1]} $c)) ${o[2]} $d';
      case 2:
        return '($a ${o[0]} $b) ${o[1]} ($c ${o[2]} $d)';
      case 3:
        return '$a ${o[0]} (($b ${o[1]} $c) ${o[2]} $d)';
      case 4:
        return '$a ${o[0]} ($b ${o[1]} ($c ${o[2]} $d))';
    }
    return '';
  }

  static double? _apply(double a, double b, String op) {
    switch (op) {
      case '+':
        return a + b;
      case '-':
        return a - b;
      case '×':
        return a * b;
      case '÷':
        if (b == 0) return null;
        return a / b;
    }
    return null;
  }

  static Iterable<List<int>> _permutations(List<int> items) sync* {
    if (items.length <= 1) {
      yield List.of(items);
      return;
    }
    for (int i = 0; i < items.length; i++) {
      final rest = [...items.sublist(0, i), ...items.sublist(i + 1)];
      for (final sub in _permutations(rest)) {
        yield [items[i], ...sub];
      }
    }
  }

  // 3 operatör slotu × 4 operatör seçimi = 64 kombo
  static final _opCombos = <List<String>>[
    for (final a in _ops)
      for (final b in _ops)
        for (final c in _ops) [a, b, c]
  ];
}
