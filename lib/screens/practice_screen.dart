import 'package:flutter/material.dart';

import '../data/models.dart';
import '../data/progress_store.dart';
import '../data/questions.dart';
import '../data/voice.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'result_screen.dart';

class PracticeScreen extends StatefulWidget {
  const PracticeScreen({
    super.key,
    required this.progress,
    required this.lesson,
    required this.watch,
  });

  final ProgressStore progress;
  final Lesson lesson;
  final Stopwatch watch;

  @override
  State<PracticeScreen> createState() => _PracticeScreenState();
}

class _PracticeScreenState extends State<PracticeScreen> {
  late final List<Question> _questions = QuestionBuilder.forLesson(widget.lesson);
  int _index = 0;
  String? _picked;
  bool _correct = false;
  int _firstTry = 0;
  bool _missedThis = false;

  Question get _current => _questions[_index];
  bool get _isArabic => widget.progress.isArabic;

  void _pick(String choice) {
    if (_correct) return;
    final right = choice == _current.answer;
    setState(() {
      _picked = choice;
      _correct = right;
      if (right) {
        if (!_missedThis) _firstTry++;
      } else {
        _missedThis = true;
      }
    });
    Voice.play(right ? 'D02' : 'D03');
  }

  void _next() {
    if (_index + 1 >= _questions.length) {
      _finish();
      return;
    }
    setState(() {
      _index++;
      _picked = null;
      _correct = false;
      _missedThis = false;
    });
  }

  Future<void> _finish() async {
    final stars = _firstTry >= 3 ? 3 : (_firstTry == 2 ? 2 : 1);
    await widget.progress.recordLesson(widget.lesson.id, stars);
    await widget.progress.addSeconds(widget.watch.elapsed.inSeconds);
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (context) => ResultScreen(
          progress: widget.progress,
          lesson: widget.lesson,
          stars: stars,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ar = _isArabic;
    final question = _current;
    return Scaffold(
      body: SkyBackground(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 6, 16, 12),
            child: Column(
              children: <Widget>[
                Row(
                  children: <Widget>[
                    RoundIconButton(
                      icon: Icons.close_rounded,
                      onPressed: () => Navigator.of(context).maybePop(),
                    ),
                    const Spacer(),
                    ProgressDots(count: _questions.length, current: _index),
                    const Spacer(),
                    Text(
                      ar ? 'سؤال ${_index + 1} من ${_questions.length}' : 'Question ${_index + 1} of ${_questions.length}',
                      style: ts(size: 14, weight: FontWeight.w800),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      children: <Widget>[
                        CreamCard(
                          child: Column(
                            children: <Widget>[
                              Text(
                                question.prompt(ar ? 'ar' : 'en'),
                                textAlign: TextAlign.center,
                                style: ts(size: 21, weight: FontWeight.w900, height: 1.5),
                              ),
                              if (question.frameFilled != null) ...<Widget>[
                                const SizedBox(height: 12),
                                TenFrame(filled: question.frameFilled!, total: question.frameTotal, cell: 42),
                              ],
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: question.choices.map((choice) {
                            final selected = _picked == choice;
                            final isAnswer = choice == question.answer;
                            final showRight = _correct && isAnswer;
                            final showWrong = selected && !_correct;
                            return Expanded(
                              child: Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 5),
                                child: GestureDetector(
                                  onTap: () => _pick(choice),
                                  child: AnimatedContainer(
                                    duration: const Duration(milliseconds: 180),
                                    height: 92,
                                    alignment: Alignment.center,
                                    decoration: BoxDecoration(
                                      color: showRight
                                          ? const Color(0xFFE3F8F1)
                                          : (showWrong ? const Color(0xFFFFEDE9) : Colors.white),
                                      borderRadius: BorderRadius.circular(20),
                                      border: Border.all(
                                        color: showRight
                                            ? Palette.mint
                                            : (showWrong ? Palette.coral : const Color(0xFFE3E9EF)),
                                        width: showRight || showWrong ? 3 : 1.6,
                                      ),
                                      boxShadow: <BoxShadow>[
                                        BoxShadow(color: Colors.black.withValues(alpha: 0.1), blurRadius: 10, offset: const Offset(0, 5)),
                                      ],
                                    ),
                                    child: Text(
                                      choice,
                                      style: ts(
                                        size: 30,
                                        weight: FontWeight.w900,
                                        color: showRight
                                            ? Palette.mintDeep
                                            : (showWrong ? Palette.coralDeep : Palette.navy),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 16),
                        _feedback(ar, question),
                      ],
                    ),
                  ),
                ),
                Row(
                  children: <Widget>[
                    Expanded(
                      flex: 4,
                      child: GlossyButton(
                        label: ar ? 'شوف الشرح' : 'See explanation',
                        color: Palette.cream,
                        deep: Palette.creamDeep,
                        height: 56,
                        fontSize: 15,
                        onPressed: () => Navigator.of(context).maybePop(),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      flex: 6,
                      child: GlossyButton(
                        label: _correct
                            ? (ar ? 'السؤال اللي بعده' : 'Next question')
                            : (ar ? 'جرّب تاني' : 'Try again'),
                        color: _correct ? Palette.mint : Palette.sky,
                        deep: _correct ? Palette.mintDeep : Palette.skyDeep,
                        height: 56,
                        fontSize: 16,
                        onPressed: _correct ? _next : () => setState(() {
                          _picked = null;
                          _correct = false;
                        }),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _feedback(bool ar, Question question) {
    if (_picked == null) {
      return Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.75),
          borderRadius: BorderRadius.circular(18),
        ),
        child: Row(
          children: <Widget>[
            const OwlImage(asset: 'assets/images/owl_read.png', size: 58),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                ar ? 'اختار إجابة، ومفيش استعجال.' : 'Pick an answer. There is no rush.',
                style: ts(size: 14, weight: FontWeight.w700),
              ),
            ),
          ],
        ),
      );
    }
    final good = _correct;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: good ? Palette.mint : Palette.coral, width: 2),
        boxShadow: <BoxShadow>[
          BoxShadow(color: Colors.black.withValues(alpha: 0.08), blurRadius: 10, offset: const Offset(0, 4)),
        ],
      ),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  good
                      ? (ar ? 'برافو يا بطل!' : 'Well done, hero!')
                      : (ar ? 'محاولة جميلة، يلا نجرب تاني!' : "Nice try, let's try again!"),
                  style: ts(
                    size: 17,
                    weight: FontWeight.w900,
                    color: good ? Palette.mintDeep : Palette.coralDeep,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  question.explain(ar ? 'ar' : 'en'),
                  style: ts(size: 14, weight: FontWeight.w600, height: 1.45),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          OwlImage(asset: 'assets/images/owl_read.png', size: 62),
        ],
      ),
    );
  }
}
