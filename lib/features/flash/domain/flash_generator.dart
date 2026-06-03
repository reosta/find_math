import 'dart:math';

import 'package:find_math/features/flash/model/flash_step.dart';

/// Flash Aritmetik rastgele dizi + sonuç + distractor üreticisi.
///
/// **Stage-tabanlı zorluk** — her 10 tur = 1 stage. Üç boyut beraber artar:
///   - Sayı adedi (2 → 6)
///   - Sayı boyutu (tek basamak → karışık küçük → karışık büyük)
///   - Operatör seti (+/- → +/-/× → +/-/×/÷)
///
/// | Stage | Tur     | Sayı | Boyut         | Op       |
/// |-------|---------|------|---------------|----------|
/// | 1     | 1-10    | 2    | tek bas (1-9) | +/-      |
/// | 2     | 11-20   | 2    | karışık (1-50)| +/-      |
/// | 3     | 21-30   | 3    | tek bas (1-9) | +/-      |
/// | 4     | 31-40   | 3    | karışık       | +/-/×    |
/// | 5     | 41-50   | 4    | tek bas       | +/-/×    |
/// | 6     | 51-60   | 4    | karışık       | +/-/×    |
/// | 7     | 61-70   | 5    | karışık       | +/-/×/÷  |
/// | 8     | 71+     | 6    | karışık büyük | +/-/×/÷  |
///
/// **Tasarım kuralları**:
///   - Tüm ara sonuçlar pozitif tam sayı (kullanıcı kafadan hesap yapacak;
///     negatif veya kesir kafa karıştırır).
///   - Bölme: sadece tam bölen seçilir (15 ÷ 3, ama 15 ÷ 4 değil).
class FlashRound {
  final List<FlashStep> sequence;
  final int answer;
  final List<int> choices;
  /// Bu turun adımları arası süre (ms) — zorlukla ters orantılı, hızlanır.
  final int stepDurationMs;
  /// Operatör adımları için süre (genelde sayıdan kısa).
  final int operatorDurationMs;
  /// "= ?" göründükten sonra kullanıcının cevap için sahip olduğu süre (ms).
  /// Süre 0 → otomatik yanlış cevap sayılır (FlashViewModel `_answerTimer`).
  final int answerTimeMs;

  const FlashRound({
    required this.sequence,
    required this.answer,
    required this.choices,
    required this.stepDurationMs,
    required this.operatorDurationMs,
    required this.answerTimeMs,
  });
}

class FlashGenerator {
  static final _rng = Random();

  /// Stage başına tur sayısı (10).
  static const roundsPerStage = 10;
  /// Maksimum stage — sonsuza kadar 8'de kalır.
  static const maxStage = 8;

  /// Tur numarasına karşılık gelen stage (1-8). Tur 1-10 → stage 1,
  /// 11-20 → stage 2, ..., 71+ → stage 8.
  static int stageFromRound(int round) {
    if (round < 1) return 1;
    final s = ((round - 1) ~/ roundsPerStage) + 1;
    return s > maxStage ? maxStage : s;
  }

  /// Stage geçişi: bir önceki tur yeni stage'in ilk turuysa true. View
  /// celebration banner göstermek için kullanır.
  static bool isStageStart(int round) {
    if (round == 1) return true;
    return (round - 1) % roundsPerStage == 0 &&
        stageFromRound(round) <= maxStage;
  }

  static FlashRound generate(int round) {
    final cfg = _configFor(round);
    // Birden fazla deneme — sayı çeşitliliği garantili olsun (en az 2 farklı
    // sayı; "3+3+3" gibi tekdüze işlemler engellenir).
    for (var attempt = 0; attempt < 6; attempt++) {
      final result = _tryGenerate(cfg, round);
      // Sayı çeşitliliği kontrolü: 2+ sayılı turlarda, sayıların hepsi aynı
      // olmamalı. 2 farklı değer olması yeterli (tekdüzelik kırılır).
      final uniqueValues = result.values.toSet().length;
      if (cfg.operatorCount < 2 || uniqueValues >= 2) {
        return _buildRound(cfg, result);
      }
    }
    // Tüm denemeler tekdüze çıktıysa son denemeyi yine kullan (extreme edge case).
    final fallback = _tryGenerate(cfg, round);
    return _buildRound(cfg, fallback);
  }

  /// Tek bir generate denemesi — sayılar, operatörler ve sonuç.
  /// Yan etkisiz; sayı çeşitliliği kontrolünü `generate` retry'lar.
  static _GenAttempt _tryGenerate(_Config cfg, int round) {
    final values = <int>[];
    final ops = <String>[];
    int current =
        _rng.nextInt(cfg.maxStart - cfg.minStart + 1) + cfg.minStart;
    values.add(current);

    for (var i = 0; i < cfg.operatorCount; i++) {
      final op = cfg.operators[_rng.nextInt(cfg.operators.length)];
      // Tekrar engelleme: son 2 sayıdan farklı olsun (varsa). Retry mantığı
      // pickNext içinde değil burada çünkü op-bağımlı seçim yapılıyor.
      int next;
      var pickAttempt = 0;
      do {
        next = _pickNext(op, current, cfg);
        pickAttempt++;
        // Son 2 sayıyla aynı değilse veya 4 deneme oldu (kabul et)
      } while (pickAttempt < 4 &&
          values.isNotEmpty &&
          (next == values.last ||
              (values.length >= 2 && next == values[values.length - 2])));
      ops.add(op);
      values.add(next);
      current = _apply(current, op, next);
    }
    return _GenAttempt(values: values, ops: ops, answer: current);
  }

  static FlashRound _buildRound(_Config cfg, _GenAttempt attempt) {
    final sequence = <FlashStep>[];
    for (var i = 0; i < attempt.values.length; i++) {
      sequence.add(NumberFlash(attempt.values[i]));
      if (i < attempt.ops.length) sequence.add(OperatorFlash(attempt.ops[i]));
    }
    return FlashRound(
      sequence: sequence,
      answer: attempt.answer,
      choices: _distractors(attempt.answer, cfg.stage),
      stepDurationMs: cfg.numberMs,
      operatorDurationMs: cfg.operatorMs,
      answerTimeMs: cfg.answerTimeMs,
    );
  }

  /// Bir sonraki sayıyı `op`'a göre güvenli seç — ara sonuç pozitif tam sayı.
  static int _pickNext(String op, int current, _Config cfg) {
    switch (op) {
      case '+':
        return _rng.nextInt(cfg.maxAdd - cfg.minAdd + 1) + cfg.minAdd;
      case '-':
        // Sonuç pozitif olmalı: 1 <= next <= current - 1
        final upper = (current - 1).clamp(1, cfg.maxAdd);
        if (upper < 1) return 1;
        return _rng.nextInt(upper) + 1;
      case '×':
        // Çarpan küçük tut ki ara sonuç patlamasın
        return _rng.nextInt(cfg.maxMul - 1) + 2; // 2..maxMul
      case '÷':
        // Tam bölen seç: current'in tam bölenleri arasından
        final divisors = <int>[];
        for (var d = 2; d <= 9 && d <= current; d++) {
          if (current % d == 0) divisors.add(d);
        }
        if (divisors.isEmpty) return 1;
        return divisors[_rng.nextInt(divisors.length)];
      default:
        return 1;
    }
  }

  static int _apply(int a, String op, int b) {
    switch (op) {
      case '+': return a + b;
      case '-': return a - b;
      case '×': return a * b;
      case '÷': return a ~/ b;
      default: return a;
    }
  }

  /// 4 şık üret — biri doğru, üçü **yakın yanlış**. Yakınlık `stage`'e ve
  /// `answer` büyüklüğüne orantılı: küçük cevaplarda (stage 1-2) ±1/±2/±3
  /// zorlu seçim; büyük cevaplarda (stage 5+, answer 100+) ±%5'lik bant
  /// sayı büyüklük sezgisini test eder. Tekrar etmez, doğru cevap karıştırılır.
  static List<int> _distractors(int answer, int stage) {
    final pool = <int>{answer};
    // Adım büyüklüğü: cevabın %5'i (en az 1), üst sınır stage'e bağlı.
    // Stage 1-3: max 3 (sıkı); stage 4-6: max 6; stage 7-8: max 12.
    final pctStep = (answer.abs() * 0.05).round();
    final maxStep = stage <= 3
        ? 3
        : stage <= 6
            ? 6
            : 12;
    final step = pctStep.clamp(1, maxStep);
    // Yakın → orta-yakın → biraz daha uzak adımlarla 6 aday üret.
    final candidates = <int>[
      answer + step, answer - step,
      answer + step * 2, answer - step * 2,
      answer + step * 3, answer - step * 3,
    ]..shuffle(_rng);
    for (final c in candidates) {
      if (c < 0) continue;
      if (pool.add(c) && pool.length >= 4) break;
    }
    // Sıkı havuz yetmediyse (örn. answer=1 → -2/-1/... negatif elenir)
    // genişle havuza dön.
    if (pool.length < 4) {
      final wider = <int>[
        answer + step * 4, answer - step * 4,
        answer + step * 5, answer - step * 5,
      ]..shuffle(_rng);
      for (final c in wider) {
        if (c < 0) continue;
        if (pool.add(c) && pool.length >= 4) break;
      }
    }
    while (pool.length < 4) {
      final r = answer + (_rng.nextInt(step * 2 + 1) - step);
      if (r >= 0 && r != answer) pool.add(r);
    }
    final list = pool.take(4).toList()..shuffle(_rng);
    return list;
  }

  /// Stage-tabanlı zorluk konfigürasyonu — her 10 tur = 1 stage.
  /// **v3 güncellemesi**: × stage 2'de, ÷ stage 6'da erken devreye girer.
  /// Stage 3'te sayı boyutu hafif büyütüldü (tek basamak monotonluğu kırıldı).
  /// Cevap süresi her stage için ayrı; zor seviyelerde daha cömert.
  ///
  /// **Adil cevap süresi formülü**: base 4sn + sayıAdedi×1 + (×varsa +1) + (÷varsa +1)
  static _Config _configFor(int round) {
    final stage = stageFromRound(round);
    switch (stage) {
      case 1:
        // Stage 1 (1-10): 2 sayı, tek basamak (3-9), +/-. Alıştırma.
        // Min 3 (eski 2) → çok küçük "1+2" gibi tatsız işlemler engellenir.
        return const _Config(
          stage: 1,
          operatorCount: 1,
          operators: ['+', '-'],
          minStart: 3, maxStart: 9,
          minAdd: 2, maxAdd: 9,
          maxMul: 4,
          numberMs: 1500,
          operatorMs: 1000,
          answerTimeMs: 6000,
        );
      case 2:
        // Stage 2 (11-20): 2 sayı, karışık (8-30), +/-/×. Min 8 → 1-7 basit
        // toplamalar engellenir.
        return const _Config(
          stage: 2,
          operatorCount: 1,
          operators: ['+', '-', '×'],
          minStart: 8, maxStart: 30,
          minAdd: 3, maxAdd: 20,
          maxMul: 5,
          numberMs: 1300,
          operatorMs: 900,
          answerTimeMs: 7000,
        );
      case 3:
        // Stage 3 (21-30): 3 sayı, hafif büyük (6-18), +/-. Min 6 → "3+3+3"
        // gibi tatsız kombinasyonlar engellenir.
        return const _Config(
          stage: 3,
          operatorCount: 2,
          operators: ['+', '-'],
          minStart: 6, maxStart: 18,
          minAdd: 3, maxAdd: 14,
          maxMul: 5,
          numberMs: 1200,
          operatorMs: 850,
          answerTimeMs: 7000,
        );
      case 4:
        // Stage 4 (31-40): 3 sayı, karışık (7-25), +/-/×.
        return const _Config(
          stage: 4,
          operatorCount: 2,
          operators: ['+', '-', '×'],
          minStart: 7, maxStart: 25,
          minAdd: 3, maxAdd: 15,
          maxMul: 6,
          numberMs: 1100,
          operatorMs: 800,
          answerTimeMs: 8000,
        );
      case 5:
        // Stage 5 (41-50): 4 sayı, tek basamak biraz büyük (4-9), +/-/×.
        return const _Config(
          stage: 5,
          operatorCount: 3,
          operators: ['+', '-', '×'],
          minStart: 4, maxStart: 9,
          minAdd: 3, maxAdd: 9,
          maxMul: 5,
          numberMs: 950,
          operatorMs: 700,
          answerTimeMs: 9000,
        );
      case 6:
        // Stage 6 (51-60): 4 sayı, karışık (8-30), +/-/×/÷.
        return const _Config(
          stage: 6,
          operatorCount: 3,
          operators: ['+', '-', '×', '÷'],
          minStart: 8, maxStart: 30,
          minAdd: 3, maxAdd: 18,
          maxMul: 6,
          numberMs: 850,
          operatorMs: 650,
          answerTimeMs: 10000,
        );
      case 7:
        // Stage 7 (61-70): 5 sayı, karışık (8-30), +/-/×/÷.
        return const _Config(
          stage: 7,
          operatorCount: 4,
          operators: ['+', '-', '×', '÷'],
          minStart: 8, maxStart: 30,
          minAdd: 3, maxAdd: 20,
          maxMul: 7,
          numberMs: 750,
          operatorMs: 550,
          answerTimeMs: 11000,
        );
      default:
        // Stage 8+ (71+): 6 sayı, karışık büyük (10-40), tüm operatörler.
        return const _Config(
          stage: 8,
          operatorCount: 5,
          operators: ['+', '-', '×', '÷'],
          minStart: 10, maxStart: 40,
          minAdd: 4, maxAdd: 25,
          maxMul: 8,
          numberMs: 650,
          operatorMs: 500,
          answerTimeMs: 12000,
        );
    }
  }

  /// Tur numarasına karşılık gelen cevap süresi (saniye). View countdown
  /// bar için kullanır; ViewModel `_answerTimer`'ı bu değerden başlatır.
  static int answerTimeSecondsForRound(int round) =>
      _configFor(round).answerTimeMs ~/ 1000;
}

/// Generate denemesi ara çıktısı — `generate` birden fazla deneme yaparak
/// sayı çeşitliliği garanti edebilsin diye.
class _GenAttempt {
  final List<int> values;
  final List<String> ops;
  final int answer;
  const _GenAttempt({
    required this.values,
    required this.ops,
    required this.answer,
  });
}

class _Config {
  final int stage;
  final int operatorCount;
  final List<String> operators;
  final int minStart, maxStart;
  final int minAdd, maxAdd;
  final int maxMul;
  final int numberMs;
  final int operatorMs;
  /// Cevap süresi (ms) — "= ?" göründükten sonra kullanıcının cevap için
  /// sahip olduğu süre. Adil formül: base 4sn + sayı adedi + (×varsa+1) +
  /// (÷varsa+1). Zor seviyede daha çok süre verilir (kafadan hesap daha
  /// büyük).
  final int answerTimeMs;
  const _Config({
    required this.stage,
    required this.operatorCount,
    required this.operators,
    required this.minStart,
    required this.maxStart,
    required this.minAdd,
    required this.maxAdd,
    required this.maxMul,
    required this.numberMs,
    required this.operatorMs,
    required this.answerTimeMs,
  });
}
