import 'package:flutter/material.dart';

import '../data/lessons_repository.dart';
import '../data/models.dart';
import '../data/progress_store.dart';
import '../data/voice.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'lesson_screen.dart';
import 'parent_screen.dart';

class MapScreen extends StatelessWidget {
  const MapScreen({super.key, required this.progress});

  final ProgressStore progress;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: progress,
      builder: (context, _) {
        final lessons = LessonsRepository.instance.forAge(progress.age);
        final completed = lessons.where((l) => progress.isCompleted(l.id)).length;
        final next = _nextLesson(lessons);
        final ar = progress.isArabic;
        return Scaffold(
          body: SkyBackground(
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 6, 16, 0),
                child: Column(
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        WoodenSign(
                          text: ar ? 'خريطة الدروس' : 'Lesson map',
                          fontSize: 20,
                          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
                        ),
                        const Spacer(),
                        StarPill(stars: progress.totalStars),
                        const SizedBox(width: 8),
                        RoundIconButton(
                          icon: Icons.family_restroom_rounded,
                          size: 42,
                          onPressed: () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (context) => ParentScreen(progress: progress),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    _progressCard(ar, completed, lessons.length),
                    Expanded(
                      child: _MapArea(
                        lessons: lessons,
                        progress: progress,
                        onTap: (lesson, unlocked) => _open(context, lesson, unlocked, ar),
                      ),
                    ),
                    _nextCard(context, ar, next, lessons),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Lesson? _nextLesson(List<Lesson> lessons) {
    for (final lesson in lessons) {
      if (!progress.isCompleted(lesson.id)) return lesson;
    }
    return null;
  }

  bool _unlocked(List<Lesson> lessons, int index) {
    if (index == 0) return true;
    return progress.isCompleted(lessons[index - 1].id) || progress.isCompleted(lessons[index].id);
  }

  void _open(BuildContext context, Lesson lesson, bool unlocked, bool ar) {
    if (!unlocked) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              ar ? 'الدرس ده لسه مقفول. خلّص اللي قبله الأول.' : 'This lesson is still locked. Finish the one before it first.',
              style: ts(size: 15, color: Colors.white),
            ),
            backgroundColor: Palette.navy,
            behavior: SnackBarBehavior.floating,
            duration: const Duration(seconds: 2),
          ),
        );
      Voice.play('B03');
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) => LessonScreen(progress: progress, lesson: lesson),
      ),
    );
  }

  Widget _progressCard(bool ar, int completed, int total) {
    final percent = total == 0 ? 0 : ((completed / total) * 100).round();
    return CreamCard(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              Text(
                ar ? 'خلّصت $completed من $total درس' : 'You finished $completed of $total lessons',
                style: ts(size: 16, weight: FontWeight.w800),
              ),
              const Spacer(),
              Text('$percent%', style: ts(size: 16, weight: FontWeight.w900, color: Palette.mintDeep)),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: total == 0 ? 0 : completed / total,
              minHeight: 12,
              backgroundColor: const Color(0xFFE7EEF4),
              valueColor: const AlwaysStoppedAnimation<Color>(Palette.mint),
            ),
          ),
        ],
      ),
    );
  }

  Widget _nextCard(BuildContext context, bool ar, Lesson? next, List<Lesson> lessons) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 34, top: 8),
      child: GestureDetector(
        onTap: next == null ? null : () => _open(context, next, true, ar),
        child: Container(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          decoration: BoxDecoration(
            color: Palette.cream,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Palette.creamDeep, width: 1.5),
            boxShadow: <BoxShadow>[
              BoxShadow(color: Colors.black.withValues(alpha: 0.12), blurRadius: 12, offset: const Offset(0, 5)),
            ],
          ),
          child: Row(
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      ar ? 'الدرس الجاي' : 'Next lesson',
                      style: ts(size: 13, weight: FontWeight.w700, color: Palette.grey),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      next == null
                          ? (ar ? 'خلصت كل دروس السن ده!' : 'You finished every lesson for this age!')
                          : next.title(ar ? 'ar' : 'en'),
                      style: ts(size: 17, weight: FontWeight.w900),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: const Color(0xFFEAF4FF),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Center(child: Text('⭐', style: TextStyle(fontSize: 22))),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

const List<Offset> _slots = <Offset>[
  Offset(0.17, 0.82),
  Offset(0.50, 0.78),
  Offset(0.82, 0.70),
  Offset(0.62, 0.56),
  Offset(0.27, 0.47),
  Offset(0.56, 0.34),
];

class _MapArea extends StatelessWidget {
  const _MapArea({required this.lessons, required this.progress, required this.onTap});

  final List<Lesson> lessons;
  final ProgressStore progress;
  final void Function(Lesson lesson, bool unlocked) onTap;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final height = constraints.maxHeight;
        final points = <Offset>[];
        for (var i = 0; i < lessons.length; i++) {
          final slot = _slots[i % _slots.length];
          final row = i ~/ _slots.length;
          points.add(Offset(slot.dx * width, slot.dy * height + row * 26));
        }
        final castlePoint = Offset(width * 0.84, height * 0.10);
        return Stack(
          children: <Widget>[
            Positioned.fill(
              child: CustomPaint(
                painter: _TrailPainter(points: <Offset>[...points, castlePoint]),
              ),
            ),
            Positioned(
              left: castlePoint.dx - 38,
              top: castlePoint.dy - 30,
              child: Column(
                children: <Widget>[
                  Container(
                    width: 76,
                    height: 60,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.55),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Text('🏰', style: TextStyle(fontSize: 34)),
                  ),
                ],
              ),
            ),
            ...List<Widget>.generate(lessons.length, (i) {
              final lesson = lessons[i];
              final done = progress.isCompleted(lesson.id);
              final unlocked = i == 0 || progress.isCompleted(lessons[i - 1].id) || done;
              final current = !done && unlocked;
              final point = points[i];
              return Positioned(
                left: point.dx - 38,
                top: point.dy - 44,
                child: GestureDetector(
                  onTap: () => onTap(lesson, unlocked),
                  child: _Node(
                    number: i + 1,
                    locked: !unlocked,
                    done: done,
                    current: current,
                    stars: progress.starsFor(lesson.id),
                  ),
                ),
              );
            }),
          ],
        );
      },
    );
  }
}

class _Node extends StatelessWidget {
  const _Node({
    required this.number,
    required this.locked,
    required this.done,
    required this.current,
    required this.stars,
  });

  final int number;
  final bool locked;
  final bool done;
  final bool current;
  final int stars;

  @override
  Widget build(BuildContext context) {
    final base = locked ? Palette.grey : (done ? Palette.mint : Palette.yellow);
    final deep = locked ? const Color(0xFF6E7C88) : (done ? Palette.mintDeep : Palette.yellowDeep);
    final size = current ? 68.0 : 58.0;
    return SizedBox(
      width: 76,
      height: 84,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        children: <Widget>[
          Container(
            width: size,
            height: size,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: <Color>[
                  Color.lerp(base, Colors.white, 0.35) ?? base,
                  base,
                  deep,
                ],
              ),
              border: Border.all(color: Colors.white, width: 4),
              boxShadow: <BoxShadow>[
                BoxShadow(color: deep.withValues(alpha: 0.45), blurRadius: 10, offset: const Offset(0, 5)),
              ],
            ),
            child: locked
                ? const Icon(Icons.lock_rounded, color: Colors.white, size: 24)
                : Text(
                    '$number',
                    style: ts(size: 24, weight: FontWeight.w900, color: Colors.white),
                  ),
          ),
          Transform.translate(
            offset: const Offset(0, -6),
            child: Container(
              width: 34,
              height: 18,
              decoration: BoxDecoration(
                color: Palette.woodDark,
                borderRadius: const BorderRadius.vertical(bottom: Radius.circular(12), top: Radius.circular(3)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TrailPainter extends CustomPainter {
  _TrailPainter({required this.points});
  final List<Offset> points;

  @override
  void paint(Canvas canvas, Size size) {
    final dot = Paint()..color = const Color(0xFFFFF6E0).withValues(alpha: 0.95);
    for (var i = 0; i + 1 < points.length; i++) {
      final a = points[i];
      final b = points[i + 1];
      final path = Path()
        ..moveTo(a.dx, a.dy)
        ..quadraticBezierTo((a.dx + b.dx) / 2 + 16, (a.dy + b.dy) / 2, b.dx, b.dy);
      for (final metric in path.computeMetrics()) {
        var distance = 8.0;
        while (distance < metric.length - 8) {
          final tangent = metric.getTangentForOffset(distance);
          if (tangent != null) {
            canvas.drawCircle(tangent.position, 4.5, dot);
          }
          distance += 18;
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant _TrailPainter oldDelegate) => oldDelegate.points != points;
}
