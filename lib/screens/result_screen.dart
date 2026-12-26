import 'package:flutter/material.dart';

import '../data/lessons_repository.dart';
import '../data/models.dart';
import '../data/progress_store.dart';
import '../data/voice.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'lesson_screen.dart';

class ResultScreen extends StatefulWidget {
  const ResultScreen({
    super.key,
    required this.progress,
    required this.lesson,
    required this.stars,
  });

  final ProgressStore progress;
  final Lesson lesson;
  final int stars;

  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen> {
  @override
  void initState() {
    super.initState();
    Voice.play('E01');
  }

  Lesson? get _nextLesson {
    final lessons = LessonsRepository.instance.forAge(widget.lesson.age);
    final index = lessons.indexWhere((l) => l.id == widget.lesson.id);
    if (index >= 0 && index + 1 < lessons.length) return lessons[index + 1];
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final ar = widget.progress.isArabic;
    final next = _nextLesson;
    return Scaffold(
      body: SkyBackground(
        child: Stack(
          children: <Widget>[
            Positioned.fill(child: Confetti()),
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 10, 20, 16),
                child: Column(
                  children: <Widget>[
                    const Spacer(flex: 1),
                    StarRow(earned: widget.stars, size: 64),
                    const SizedBox(height: 10),
                    WoodenSign(text: ar ? 'خلصت الدرس!' : 'Lesson finished!', fontSize: 26),
                    const SizedBox(height: 10),
                    Text(
                      '${widget.lesson.title(ar ? 'ar' : 'en')} · ${ar ? 'سنة' : 'age'} ${widget.lesson.age}',
                      textAlign: TextAlign.center,
                      style: ts(size: 15, weight: FontWeight.w700, color: const Color(0xFF2B4A63)),
                    ),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 9),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(22),
                        boxShadow: <BoxShadow>[
                          BoxShadow(color: Colors.black.withValues(alpha: 0.1), blurRadius: 10, offset: const Offset(0, 4)),
                        ],
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          const Text('⭐', style: TextStyle(fontSize: 18)),
                          const SizedBox(width: 6),
                          Text(
                            ar ? 'كسبت ${widget.stars} نجوم' : 'You earned ${widget.stars} stars',
                            style: ts(size: 16, weight: FontWeight.w800),
                          ),
                        ],
                      ),
                    ),
                    const Spacer(flex: 1),
                    const OwlImage(asset: 'assets/images/owl_cheer.png', size: 170),
                    const Spacer(flex: 1),
                    CreamCard(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                      child: Row(
                        children: <Widget>[
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(
                                  ar ? 'باقي معاك ${widget.progress.totalStars} نجمة' : 'You have ${widget.progress.totalStars} stars',
                                  style: ts(size: 13, weight: FontWeight.w700, color: Palette.grey),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  next == null
                                      ? (ar ? 'خلصت كل دروس السن ده!' : 'You finished every lesson for this age!')
                                      : (ar
                                          ? 'الدرس اللي بعده: ${next.title('ar')}'
                                          : 'Next lesson: ${next.title('en')}'),
                                  style: ts(size: 16, weight: FontWeight.w900),
                                  maxLines: 2,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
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
                    const SizedBox(height: 12),
                    GlossyButton(
                      label: ar ? 'يلا نكمّل' : "Let's keep going",
                      height: 58,
                      onPressed: () {
                        if (next == null) {
                          Navigator.of(context).pop();
                        } else {
                          Navigator.of(context).pushReplacement(
                            MaterialPageRoute<void>(
                              builder: (context) => LessonScreen(progress: widget.progress, lesson: next),
                            ),
                          );
                        }
                      },
                    ),
                    const SizedBox(height: 10),
                    GlossyButton(
                      label: ar ? 'خريطة الدروس' : 'Lesson map',
                      color: Palette.cream,
                      deep: Palette.creamDeep,
                      height: 54,
                      fontSize: 18,
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
