/// Flash Aritmetik'te ekranda sırasıyla flash'lanan tek bir adım.
/// Dizi yapısı: `[NumberStep, OperatorStep, NumberStep, OperatorStep, ...]`
/// — her zaman tek sayıyla başlar ve tek sayıyla biter; aralara operatör
/// girer. Toplam adım sayısı `2N-1` (N sayı + N-1 operatör).
sealed class FlashStep {
  const FlashStep();
}

class NumberFlash extends FlashStep {
  final int value;
  const NumberFlash(this.value);
}

class OperatorFlash extends FlashStep {
  /// '+', '-', '×', '÷'
  final String op;
  const OperatorFlash(this.op);
}
