/// Kullanıcının kurduğu matematik ifadesinin bir parçası.
/// Sealed: NumberToken / OperatorToken / LeftParenToken / RightParenToken.
sealed class ExpressionToken {
  const ExpressionToken();
}

/// Bir sayı tokenı. `sourceIndex` puzzle'daki 4 sayıdan hangisi olduğunu söyler
/// (0..3). Bu sayede aynı değerli iki sayı olsaydı bile kullanım takip edilirdi
/// — şu an puzzle'da tekrar yok ama yapısal olarak doğru.
class NumberToken extends ExpressionToken {
  final int value;
  final int sourceIndex;
  const NumberToken(this.value, this.sourceIndex);

  @override
  bool operator ==(Object other) =>
      other is NumberToken &&
      other.value == value &&
      other.sourceIndex == sourceIndex;

  @override
  int get hashCode => Object.hash(value, sourceIndex);
}

class OperatorToken extends ExpressionToken {
  final String op; // '+', '-', '×', '÷'
  const OperatorToken(this.op);

  @override
  bool operator ==(Object other) => other is OperatorToken && other.op == op;

  @override
  int get hashCode => op.hashCode;
}

class LeftParenToken extends ExpressionToken {
  const LeftParenToken();

  @override
  bool operator ==(Object other) => other is LeftParenToken;

  @override
  int get hashCode => '('.hashCode;
}

class RightParenToken extends ExpressionToken {
  const RightParenToken();

  @override
  bool operator ==(Object other) => other is RightParenToken;

  @override
  int get hashCode => ')'.hashCode;
}

/// Token listesini insan-okur ifade stringine çevirir: "7 + (3 × 2)".
String formatTokens(List<ExpressionToken> tokens) {
  final buf = StringBuffer();
  for (var i = 0; i < tokens.length; i++) {
    final t = tokens[i];
    if (i > 0) {
      final prev = tokens[i - 1];
      // Boşluk kuralları: parantezlerin etrafına ve operatörlerin etrafına boşluk
      final needSpace = !(prev is LeftParenToken || t is RightParenToken);
      if (needSpace) buf.write(' ');
    }
    if (t is NumberToken) {
      buf.write(t.value);
    } else if (t is OperatorToken) {
      buf.write(t.op);
    } else if (t is LeftParenToken) {
      buf.write('(');
    } else if (t is RightParenToken) {
      buf.write(')');
    }
  }
  return buf.toString();
}
