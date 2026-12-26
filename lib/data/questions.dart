import 'dart:math';

import 'models.dart';

enum QKind { count, compare, bond, add, sub, mult, div, fraction, decimal, placeValue, measure, wordAdd, wordSub, pattern, mixed }

/// Builds three practice questions for a lesson from its topic and age band.
/// The pack ships one authored question per lesson; this generates the full
/// set of three so every lesson can be practised end to end.
class QuestionBuilder {
  static List<Question> forLesson(Lesson lesson, {int count = 3}) {
    final rnd = Random(_seed(lesson.id));
    final kind = kindFor(lesson.topic);
    final out = <Question>[];
    for (var i = 0; i < count; i++) {
      out.add(_make(kind, lesson.age, rnd));
    }
    return out;
  }

  static QKind kindFor(String topic) {
    final t = topic.toLowerCase();
    if (t.contains('number bonds')) return QKind.bond;
    if (t.contains('multiplication') || t.contains('times tables')) return QKind.mult;
    if (t.contains('division')) return QKind.div;
    if (t.contains('fraction')) return QKind.fraction;
    if (t.contains('decimal')) return QKind.decimal;
    if (t.contains('place value')) return QKind.placeValue;
    if (t.contains('measurement')) return QKind.measure;
    if (t.contains('word problem') || t.contains('problem solving') || t.contains('multi-step')) return QKind.wordAdd;
    if (t.contains('sequence') || t.contains('pattern')) return QKind.pattern;
    if (t.contains('compar')) return QKind.compare;
    if (t.contains('subtra') || t.contains('take away')) return QKind.sub;
    if (t.contains('add') || t.contains('sum')) return QKind.add;
    if (t.contains('count') || t.contains('recognition') || t.contains('matching')) return QKind.count;
    if (t.contains('review') || t.contains('mixed') || t.contains('operations')) return QKind.mixed;
    return QKind.add;
  }

  static int _seed(String s) {
    var h = 7;
    for (final unit in s.codeUnits) {
      h = (h * 31 + unit) & 0x7fffffff;
    }
    return h;
  }

  static int _maxFor(int age) {
    if (age <= 3) return 5;
    if (age == 4) return 10;
    if (age == 5) return 10;
    if (age == 6) return 20;
    if (age == 7) return 100;
    return 100;
  }

  static List<String> _choices(Random rnd, int answer, {int spread = 3}) {
    final values = <int>{answer};
    var guard = 0;
    while (values.length < 3 && guard < 60) {
      guard++;
      final delta = rnd.nextInt(spread * 2 + 1) - spread;
      if (delta == 0) continue;
      final candidate = answer + delta;
      if (candidate < 0) continue;
      values.add(candidate);
    }
    var guard2 = 0;
    while (values.length < 3 && guard2 < 40) {
      guard2++;
      values.add(answer + values.length + 1);
    }
    final list = values.toList()..shuffle(rnd);
    return list.map((v) => v.toString()).toList();
  }

  static Question _make(QKind kind, int age, Random rnd) {
    final maxN = _maxFor(age);
    switch (kind) {
      case QKind.count:
        return _count(rnd, maxN);
      case QKind.compare:
        return _compare(rnd, maxN);
      case QKind.bond:
        return _bond(rnd, age);
      case QKind.add:
        return _add(rnd, maxN);
      case QKind.sub:
        return _sub(rnd, maxN);
      case QKind.mult:
        return _mult(rnd, age);
      case QKind.div:
        return _div(rnd, age);
      case QKind.fraction:
        return _fraction(rnd);
      case QKind.decimal:
        return _decimal(rnd);
      case QKind.placeValue:
        return _placeValue(rnd);
      case QKind.measure:
        return _measure(rnd);
      case QKind.wordAdd:
        return _wordAdd(rnd, maxN);
      case QKind.wordSub:
        return _wordSub(rnd, maxN);
      case QKind.pattern:
        return _pattern(rnd, maxN);
      case QKind.mixed:
        final picks = <QKind>[QKind.add, QKind.sub, QKind.mult, QKind.count];
        return _make(picks[rnd.nextInt(picks.length)], age, rnd);
    }
  }

  static Question _count(Random rnd, int maxN) {
    final n = 2 + rnd.nextInt(maxN.clamp(2, 9) - 1);
    return Question(
      promptAr: 'كام نقطة في المربعات؟',
      promptEn: 'How many dots are in the frame?',
      choices: _choices(rnd, n, spread: 2),
      answer: n.toString(),
      explainAr: 'عدّ النقط واحدة واحدة، طلعوا $n.',
      explainEn: 'Count the dots one by one: there are $n.',
      frameFilled: n,
    );
  }

  static Question _compare(Random rnd, int maxN) {
    final a = 1 + rnd.nextInt(maxN);
    var b = 1 + rnd.nextInt(maxN);
    if (b == a) b = a + 1;
    final answer = max(a, b);
    final small = min(a, b);
    final third = (answer + 1 + rnd.nextInt(3));
    final choices = <String>[a.toString(), b.toString(), third.toString()];
    return Question(
      promptAr: 'مين أكبر: $a ولا $b؟',
      promptEn: 'Which is bigger: $a or $b?',
      choices: choices.toSet().toList()..shuffle(rnd),
      answer: answer.toString(),
      explainAr: '$answer أكبر من $small، عشان هو اللي بعده في العد.',
      explainEn: '$answer is bigger than $small because it comes later when we count.',
    );
  }

  static Question _bond(Random rnd, int age) {
    final total = age >= 6 ? 20 : 10;
    final known = 1 + rnd.nextInt(total - 2);
    final unknown = total - known;
    return Question(
      promptAr: 'عايزين نكوّن $total، معانا $known، نضيف كام؟',
      promptEn: 'We want to make $total. We have $known. How many more?',
      choices: _choices(rnd, unknown, spread: 2),
      answer: unknown.toString(),
      explainAr: '$known + $unknown = $total، يبقى محتاجين $unknown.',
      explainEn: '$known + $unknown = $total, so we need $unknown more.',
      frameFilled: known,
      frameTotal: total,
    );
  }

  static Question _add(Random rnd, int maxN) {
    final a = 1 + rnd.nextInt(maxN);
    final b = 1 + rnd.nextInt(maxN);
    final answer = a + b;
    return Question(
      promptAr: '$a + $b = ؟',
      promptEn: '$a + $b = ?',
      choices: _choices(rnd, answer, spread: 3),
      answer: answer.toString(),
      explainAr: 'لو بدأنا من $a وزوّدنا $b، نوصل لـ $answer.',
      explainEn: 'Start at $a and count on $b: we reach $answer.',
      frameFilled: answer <= 10 ? answer : null,
    );
  }

  static Question _sub(Random rnd, int maxN) {
    final a = 2 + rnd.nextInt(maxN);
    final b = 1 + rnd.nextInt(a);
    final answer = a - b;
    return Question(
      promptAr: '$a − $b = ؟',
      promptEn: '$a − $b = ?',
      choices: _choices(rnd, answer, spread: 3),
      answer: answer.toString(),
      explainAr: 'لو شلنا $b من $a، يفضل $answer.',
      explainEn: 'Take $b away from $a and $answer is left.',
      frameFilled: a <= 10 ? a : null,
    );
  }

  static Question _mult(Random rnd, int age) {
    final a = 2 + rnd.nextInt(age >= 8 ? 9 : 4);
    final b = 2 + rnd.nextInt(age >= 8 ? 9 : 4);
    final answer = a * b;
    return Question(
      promptAr: '$a × $b = ؟',
      promptEn: '$a × $b = ?',
      choices: _choices(rnd, answer, spread: 4),
      answer: answer.toString(),
      explainAr: '$a مجموعات، كل واحدة فيها $b، يبقى المجموع $answer.',
      explainEn: '$a groups of $b makes $answer.',
    );
  }

  static Question _div(Random rnd, int age) {
    final b = 2 + rnd.nextInt(age >= 9 ? 7 : 4);
    final answer = 2 + rnd.nextInt(8);
    final a = b * answer;
    return Question(
      promptAr: '$a ÷ $b = ؟',
      promptEn: '$a ÷ $b = ?',
      choices: _choices(rnd, answer, spread: 2),
      answer: answer.toString(),
      explainAr: 'لو قسمنا $a على $b مجموعات، كل مجموعة فيها $answer.',
      explainEn: 'Sharing $a into $b groups gives $answer in each group.',
    );
  }

  static Question _fraction(Random rnd) {
    final half = rnd.nextBool();
    final base = 2 + rnd.nextInt(9);
    final n = half ? base * 2 : base * 4;
    final answer = half ? n ~/ 2 : n ~/ 4;
    return Question(
      promptAr: half ? 'إيه نص $n؟' : 'إيه ربع $n؟',
      promptEn: half ? 'What is half of $n?' : 'What is a quarter of $n?',
      choices: _choices(rnd, answer, spread: 2),
      answer: answer.toString(),
      explainAr: half ? 'نقسم $n على 2، يطلع $answer.' : 'نقسم $n على 4، يطلع $answer.',
      explainEn: half ? 'Split $n into 2 equal parts: $answer.' : 'Split $n into 4 equal parts: $answer.',
    );
  }

  static Question _decimal(Random rnd) {
    final a = 5 + rnd.nextInt(45); // tenths
    final b = 5 + rnd.nextInt(45);
    final total = a + b; // hundredths
    final answer = total;
    final values = <int>{answer, answer + 5, answer - 10 < 0 ? answer + 10 : answer - 10};
    final choices = values.map((v) => (v / 100).toStringAsFixed(2)).toList()..shuffle(rnd);
    return Question(
      promptAr: '${(a / 10).toStringAsFixed(1)} + ${(b / 100).toStringAsFixed(2)} = ؟',
      promptEn: '${(a / 10).toStringAsFixed(1)} + ${(b / 100).toStringAsFixed(2)} = ?',
      choices: choices,
      answer: (answer / 100).toStringAsFixed(2),
      explainAr: 'نجمع العشرات مع بعض، يطلع ${(answer / 100).toStringAsFixed(2)}.',
      explainEn: 'Add the tenths and hundredths: ${(answer / 100).toStringAsFixed(2)}.',
    );
  }

  static Question _placeValue(Random rnd) {
    final n = 21 + rnd.nextInt(78);
    final tens = n ~/ 10;
    final ones = n % 10;
    final askTens = rnd.nextBool();
    final answer = askTens ? tens : ones;
    return Question(
      promptAr: askTens ? 'في العدد $n، رقم العشرات كام؟' : 'في العدد $n، رقم الآحاد كام؟',
      promptEn: askTens ? 'In $n, what is the tens digit?' : 'In $n, what is the ones digit?',
      choices: _choices(rnd, answer, spread: 2),
      answer: answer.toString(),
      explainAr: askTens ? '$n = $tens عشرات و$ones آحاد.' : '$n = $tens عشرات و$ones آحاد.',
      explainEn: askTens ? '$n = $tens tens and $ones ones.' : '$n = $tens tens and $ones ones.',
    );
  }

  static Question _measure(Random rnd) {
    const prompts = <List<String>>[
      ['كام دقيقة في نص ساعة؟', 'How many minutes are in half an hour?', '30'],
      ['كام دقيقة في ساعة إلا ربع؟', 'How many minutes in three quarters of an hour?', '45'],
      ['كام سنتيمتر في متر؟', 'How many centimetres are in a metre?', '100'],
      ['كام شهر في سنة؟', 'How many months are in a year?', '12'],
    ];
    final pick = prompts[rnd.nextInt(prompts.length)];
    final answer = int.parse(pick[2]);
    return Question(
      promptAr: pick[0],
      promptEn: pick[1],
      choices: _choices(rnd, answer, spread: 5),
      answer: answer.toString(),
      explainAr: 'الإجابة ${pick[2]}.',
      explainEn: 'The answer is ${pick[2]}.',
    );
  }

  static Question _wordAdd(Random rnd, int maxN) {
    final a = 2 + rnd.nextInt(maxN);
    final b = 1 + rnd.nextInt(maxN);
    final answer = a + b;
    return Question(
      promptAr: 'مع مايلو $a نجمة، وكسب $b كمان. بقى معاه كام؟',
      promptEn: 'Milo has $a stars and earns $b more. How many now?',
      choices: _choices(rnd, answer, spread: 3),
      answer: answer.toString(),
      explainAr: '$a + $b = $answer. شاطر!',
      explainEn: '$a + $b = $answer. Well done!',
    );
  }

  static Question _wordSub(Random rnd, int maxN) {
    final a = 3 + rnd.nextInt(maxN);
    final b = 1 + rnd.nextInt(a - 1);
    final answer = a - b;
    return Question(
      promptAr: 'كان مع مايلو $a بلونة، طار منهم $b. فاضل كام؟',
      promptEn: 'Milo had $a balloons and $b flew away. How many are left?',
      choices: _choices(rnd, answer, spread: 3),
      answer: answer.toString(),
      explainAr: '$a − $b = $answer.',
      explainEn: '$a − $b = $answer.',
    );
  }

  static Question _pattern(Random rnd, int maxN) {
    final step = 1 + rnd.nextInt(3);
    final start = 1 + rnd.nextInt(maxN ~/ 2);
    final answer = start + step * 3;
    return Question(
      promptAr: 'كمّل: $start، ${start + step}، ${start + step * 2}، ؟',
      promptEn: 'Continue: $start, ${start + step}, ${start + step * 2}, ?',
      choices: _choices(rnd, answer, spread: 2),
      answer: answer.toString(),
      explainAr: 'كل مرة بنزوّد $step، يبقى الرقم اللي بعده $answer.',
      explainEn: 'Each step adds $step, so the next number is $answer.',
    );
  }
}
