import 'package:flutter/material.dart';

import '../data/models.dart';
import '../data/progress_store.dart';
import '../data/voice.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'practice_screen.dart';

class _Scene {
  const _Scene(this.kind, this.a, this.b);
  final String kind;
  final int a;
  final int b;
}

class LessonScreen extends StatefulWidget {
  const LessonScreen({super.key, required this.progress, required this.lesson});

  final ProgressStore progress;
  final Lesson lesson;

  @override
  State<LessonScreen> createState() => _LessonScreenState();
}

class _LessonScreenState extends State<LessonScreen> with SingleTickerProviderStateMixin {
  static const int _seconds = 18;

  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(seconds: _seconds),
  );
  final Stopwatch _watch = Stopwatch()..start();

  @override
  void initState() {
    super.initState();
    _controller.forward();
    if (_isAddition) {
      Voice.play('C00');
    } else {
      Voice.play('C01');
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  bool get _isAddition {
    final topic = widget.lesson.topic.toLowerCase();
    return topic.contains('add') || topic.contains('sum') || topic.contains('bond');
  }

  _Scene get _scene {
    final topic = widget.lesson.topic.toLowerCase();
    if (topic.contains('subtra') || topic.contains('take away')) {
      return const _Scene('sub', 8, 3);
    }
    if (topic.contains('count') || topic.contains('recognition') || topic.contains('match')) {
      return const _Scene('count', 6, 0);
    }
    if (topic.contains('compare')) return const _Scene('count', 7, 0);
    return const _Scene('bond', 6, 4);
  }

  int _frameFor(int step) {
    final scene = _scene;
    if (scene.kind == 'sub') {
      return step == 0 ? scene.a : scene.a - scene.b;
    }
    if (scene.kind == 'count') return scene.a;
    return step == 0 ? scene.a : scene.a + scene.b;
  }

  String _caption(int step, bool ar) {
    final scene = _scene;
    if (step == 0) {
      return ar ? 'تعالى نشوف الفكرة بالصور.' : "Let's see the idea with pictures.";
    }
    if (step == 1) return widget.lesson.explanation(ar ? 'ar' : 'en');
    if (scene.kind == 'bond') {
      return ar
          ? 'فاضل ${scene.b} عشان نوصل لـ ${scene.a + scene.b}. فهمت؟ يلا نجرّب مع بعض.'
          : '${scene.b} more makes ${scene.a + scene.b}. Got it? Let us try together.';
    }
    if (scene.kind == 'sub') {
      return ar
          ? 'شيلنا ${scene.b} من ${scene.a}، فضل ${scene.a - scene.b}. يلا نجرّب مع بعض.'
          : 'Take ${scene.b} from ${scene.a} and ${scene.a - scene.b} is left. Let us try together.';
    }
    return ar
        ? 'عددنا ${scene.a}. يلا نجرّب مع بعض.'
        : 'We counted ${scene.a}. Let us try together.';
  }

  void _togglePlay() {
    setState(() {
      if (_controller.isAnimating) {
        _controller.stop();
      } else {
        if (_controller.isCompleted) {
          _controller.value = 0;
        }
        _controller.forward();
      }
    });
  }

  void _replay() {
    setState(() {
      _controller.value = 0;
      _controller.forward();
    });
    Voice.play(_isAddition ? 'C00' : 'C01');
  }

  void _startPractice(bool ar) {
    Voice.stop();
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (context) => PracticeScreen(
          progress: widget.progress,
          lesson: widget.lesson,
          watch: _watch,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ar = widget.progress.isArabic;
    return Scaffold(
      body: SkyBackground(
        child: SafeArea(
          child: AnimatedBuilder(
            animation: _controller,
            builder: (context, _) {
              final value = _controller.value;
              final step = (value * 3).floor().clamp(0, 2);
              final scene = _scene;
              final elapsed = (value * _seconds).round();
              return Padding(
                padding: const EdgeInsets.fromLTRB(16, 6, 16, 12),
                child: Column(
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        RoundIconButton(
                          icon: backIconFor(context),
                          onPressed: () => Navigator.of(context).maybePop(),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: WoodenSign(
                            text: widget.lesson.title(ar ? 'ar' : 'en'),
                            fontSize: 18,
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.9),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Text(
                            ar ? 'سنة ${widget.lesson.age}' : 'Age ${widget.lesson.age}',
                            style: ts(size: 13, weight: FontWeight.w800, color: Palette.sky),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: <Widget>[
                        Text(
                          ar ? 'خطوة ${step + 1} من 3' : 'Step ${step + 1} of 3',
                          style: ts(size: 13, weight: FontWeight.w700, color: const Color(0xFF2B4A63)),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(6),
                            child: LinearProgressIndicator(
                              value: value,
                              minHeight: 8,
                              backgroundColor: Colors.white.withValues(alpha: 0.7),
                              valueColor: const AlwaysStoppedAnimation<Color>(Palette.sky),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Expanded(
                      child: CreamCard(
                        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
                        child: Center(
                          child: SingleChildScrollView(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: <Widget>[
                                TenFrame(filled: _frameFor(step), animate: true, cell: 44),
                                const SizedBox(height: 12),
                                if (scene.kind == 'bond')
                                  NumberBond(
                                    total: scene.a + scene.b,
                                    known: scene.b,
                                    revealUnknown: step >= 2,
                                    width: 260,
                                  ),
                                if (scene.kind == 'sub')
                                  Text(
                                    '${scene.a} − ${scene.b}',
                                    style: ts(size: 34, weight: FontWeight.w900, color: Palette.sky),
                                  ),
                                if (scene.kind == 'count')
                                  Text(
                                    '${scene.a}',
                                    style: ts(size: 40, weight: FontWeight.w900, color: Palette.sky),
                                  ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: <Widget>[
                        Expanded(
                          child: Container(
                            padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(18),
                              boxShadow: <BoxShadow>[
                                BoxShadow(color: Colors.black.withValues(alpha: 0.1), blurRadius: 10, offset: const Offset(0, 4)),
                              ],
                            ),
                            child: Text(
                              _caption(step, ar),
                              textAlign: TextAlign.start,
                              style: ts(size: 15, weight: FontWeight.w700, height: 1.5),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        const OwlImage(asset: 'assets/images/owl_think.png', size: 74),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.92),
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Row(
                        children: <Widget>[
                          Text(
                            '0:${elapsed.toString().padLeft(2, '0')} / 0:$_seconds',
                            style: ts(size: 12, weight: FontWeight.w700, color: const Color(0xFF5B7186)),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(6),
                              child: LinearProgressIndicator(
                                value: value,
                                minHeight: 8,
                                backgroundColor: const Color(0xFFE7EEF4),
                                valueColor: const AlwaysStoppedAnimation<Color>(Palette.sky),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          GestureDetector(
                            onTap: _togglePlay,
                            child: Container(
                              width: 38,
                              height: 38,
                              decoration: const BoxDecoration(color: Color(0xFFEAF4FF), shape: BoxShape.circle),
                              child: Icon(
                                _controller.isAnimating ? Icons.pause_rounded : Icons.play_arrow_rounded,
                                color: Palette.sky,
                                size: 24,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: <Widget>[
                        Expanded(
                          flex: 4,
                          child: GlossyButton(
                            label: ar ? 'أعد تاني' : 'Replay',
                            color: Palette.yellow,
                            deep: Palette.yellowDeep,
                            height: 56,
                            fontSize: 17,
                            onPressed: _replay,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          flex: 6,
                          child: GlossyButton(
                            label: ar ? 'فهمت، يلا نجرّب' : "Got it, let's try",
                            height: 56,
                            fontSize: 17,
                            onPressed: () => _startPractice(ar),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
