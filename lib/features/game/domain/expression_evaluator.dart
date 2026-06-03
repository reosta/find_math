import 'package:find_math/features/game/model/expression_token.dart';

/// Kullanıcının kurduğu token listesini değerlendirir. Shunting-yard ile
/// infix → RPN çevirir, sonra RPN'i hesaplar. Operatör önceliği ve parantez
/// destekli. Ara hesap ondalık olabilir; final sonuç da `double` döner.
///
/// Dönüş: geçerli ve tam değerlendirilebilen ifade için sonuç (double),
/// aksi halde `null` (eksik ifade, bölme sıfır, parantez dengesizliği vb.).
///
/// **Önemli kural**: bir cevabın geçerli sayılması için 4 sayının HEPSİ
/// kullanılmış olmalı. Bu kural `allNumbersUsed` ile kontrol edilir.
class ExpressionEvaluator {
  static double? evaluate(List<ExpressionToken> tokens) {
    if (tokens.isEmpty) return null;

    final output = <ExpressionToken>[];
    final ops = <ExpressionToken>[];

    for (final token in tokens) {
      if (token is NumberToken) {
        output.add(token);
      } else if (token is OperatorToken) {
        while (ops.isNotEmpty &&
            ops.last is OperatorToken &&
            _precedence((ops.last as OperatorToken).op) >= _precedence(token.op)) {
          output.add(ops.removeLast());
        }
        ops.add(token);
      } else if (token is LeftParenToken) {
        ops.add(token);
      } else if (token is RightParenToken) {
        while (ops.isNotEmpty && ops.last is! LeftParenToken) {
          output.add(ops.removeLast());
        }
        if (ops.isEmpty) return null; // unmatched ')'
        ops.removeLast(); // discard '('
      }
    }
    while (ops.isNotEmpty) {
      if (ops.last is LeftParenToken) return null; // unmatched '('
      output.add(ops.removeLast());
    }

    // RPN değerlendirme
    final stack = <double>[];
    for (final token in output) {
      if (token is NumberToken) {
        stack.add(token.value.toDouble());
      } else if (token is OperatorToken) {
        if (stack.length < 2) return null;
        final b = stack.removeLast();
        final a = stack.removeLast();
        final r = _apply(a, b, token.op);
        if (r == null) return null;
        stack.add(r);
      }
    }
    return stack.length == 1 ? stack.first : null;
  }

  /// Sonuç tam sayıya yakın mı (epsilon toleransıyla)?
  static bool isInteger(double value) =>
      (value - value.roundToDouble()).abs() < 1e-9;

  /// Sonuç hedefe (tam sayı toleransıyla) eşit mi?
  static bool equalsTarget(double? value, int target) =>
      value != null &&
      isInteger(value) &&
      value.round() == target;

  /// Token listesinde kullanılmış sayı kaynak indekslerinin kümesi.
  static Set<int> usedNumberIndices(List<ExpressionToken> tokens) {
    final used = <int>{};
    for (final t in tokens) {
      if (t is NumberToken) used.add(t.sourceIndex);
    }
    return used;
  }

  /// Verilen toplam sayı sayısının (tipik 4) HEPSİ kullanıldı mı?
  static bool allNumbersUsed(List<ExpressionToken> tokens, int totalCount) =>
      usedNumberIndices(tokens).length == totalCount;

  /// Cevabın "kazanan" sayılması için TÜM koşullar:
  /// 1) İfade geçerli (parser hatası yok)
  /// 2) Sonuç hedefe eşit
  /// 3) 4 sayının hepsi kullanılmış
  static bool isWinningSubmission(
    List<ExpressionToken> tokens,
    int target,
    int totalNumbers,
  ) {
    if (!allNumbersUsed(tokens, totalNumbers)) return false;
    final result = evaluate(tokens);
    return equalsTarget(result, target);
  }

  static int _precedence(String op) {
    if (op == '+' || op == '-') return 1;
    if (op == '×' || op == '÷') return 2;
    return 0;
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
}
