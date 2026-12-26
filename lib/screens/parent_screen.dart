import 'package:flutter/material.dart';

import '../data/lessons_repository.dart';
import '../data/progress_store.dart';
import '../data/voice.dart';
import '../theme.dart';
import '../widgets/common.dart';

class ParentScreen extends StatefulWidget {
  const ParentScreen({super.key, required this.progress});

  final ProgressStore progress;

  @override
  State<ParentScreen> createState() => _ParentScreenState();
}

class _ParentScreenState extends State<ParentScreen> {
  @override
  void initState() {
    super.initState();
    Voice.play('F02');
  }

  @override
  Widget build(BuildContext context) {
    final progress = widget.progress;
    final ar = progress.isArabic;
    final all = LessonsRepository.instance.all;
    final completed = all.where((l) => progress.isCompleted(l.id)).toList();
    final week = progress.lastSevenDays;
    final maxSeconds = week.fold<int>(1, (best, entry) => entry.value > best ? entry.value : best);

    return Scaffold(
      body: SkyBackground(
        hills: false,
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 6, 16, 12),
            child: Column(
              children: <Widget>[
                Row(
                  children: <Widget>[
                    RoundIconButton(
                      icon: backIconFor(context),
                      onPressed: () => Navigator.of(context).maybePop(),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: WoodenSign(
                        text: ar ? 'لوحة الأب والأم' : 'Parent dashboard',
                        fontSize: 19,
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      children: <Widget>[
                        Row(
                          children: <Widget>[
                            _stat(ar ? 'نجوم' : 'Stars', '${progress.totalStars}', Palette.yellow, '⭐'),
                            const SizedBox(width: 10),
                            _stat(ar ? 'دروس خلصت' : 'Lessons done', '${completed.length}/${all.length}', Palette.mint, '📘'),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: <Widget>[
                            _stat(ar ? 'دقايق النهاردة' : 'Minutes today', '${progress.minutesToday}', Palette.sky, '⏱️'),
                            const SizedBox(width: 10),
                            _stat(ar ? 'دقايق الأسبوع' : 'Minutes this week', '${progress.minutesThisWeek}', Palette.coral, '📅'),
                          ],
                        ),
                        const SizedBox(height: 12),
                        CreamCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: <Widget>[
                              Text(ar ? 'وقت التعلّم آخر 7 أيام' : 'Learning time, last 7 days', style: ts(size: 15, weight: FontWeight.w800)),
                              const SizedBox(height: 12),
                              SizedBox(
                                height: 110,
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: week.map((entry) {
                                    final ratio = maxSeconds == 0 ? 0.0 : entry.value / maxSeconds;
                                    return Expanded(
                                      child: Padding(
                                        padding: const EdgeInsets.symmetric(horizontal: 4),
                                        child: Column(
                                          mainAxisAlignment: MainAxisAlignment.end,
                                          children: <Widget>[
                                            Text(
                                              '${(entry.value / 60).round()}',
                                              style: ts(size: 11, weight: FontWeight.w700, color: Palette.grey),
                                            ),
                                            const SizedBox(height: 2),
                                            Container(
                                              height: 4 + ratio * 68,
                                              decoration: BoxDecoration(
                                                color: Palette.sky,
                                                borderRadius: BorderRadius.circular(6),
                                              ),
                                            ),
                                            const SizedBox(height: 4),
                                            Text(
                                              entry.key.substring(8),
                                              style: ts(size: 10, weight: FontWeight.w600, color: Palette.grey),
                                            ),
                                          ],
                                        ),
                                      ),
                                    );
                                  }).toList(),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                        CreamCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: <Widget>[
                              Text(ar ? 'الدروس اللي خلصت' : 'Completed lessons', style: ts(size: 15, weight: FontWeight.w800)),
                              const SizedBox(height: 8),
                              if (completed.isEmpty)
                                Text(
                                  ar ? 'لسه مفيش دروس خلصت.' : 'No lessons completed yet.',
                                  style: ts(size: 14, weight: FontWeight.w600, color: Palette.grey),
                                )
                              else
                                ...completed.map(
                                  (lesson) => Padding(
                                    padding: const EdgeInsets.symmetric(vertical: 4),
                                    child: Row(
                                      children: <Widget>[
                                        Expanded(
                                          child: Text(
                                            '${lesson.title(ar ? 'ar' : 'en')} · ${ar ? 'سنة' : 'age'} ${lesson.age}',
                                            style: ts(size: 14, weight: FontWeight.w700),
                                          ),
                                        ),
                                        Text(
                                          '⭐ ${progress.starsFor(lesson.id)}',
                                          style: ts(size: 14, weight: FontWeight.w800, color: Palette.yellowDeep),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                        CreamCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: <Widget>[
                              Text(ar ? 'إعدادات التطبيق' : 'App settings', style: ts(size: 15, weight: FontWeight.w800)),
                              const SizedBox(height: 8),
                              Text(
                                '${ar ? 'اللغة' : 'Language'}: ${progress.isArabic ? 'العربية' : 'English'} · ${ar ? 'السن' : 'Age'}: ${progress.age}',
                                style: ts(size: 14, weight: FontWeight.w600),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                ar
                                    ? 'النسخة التجريبية دي بتقرا بس: تغيير اللغة والسن بيتم من شاشة البداية، ومفيش تحديد وقت لعب لسه.'
                                    : 'This trial build is read-only here: language and age are changed on the welcome screen, and play-time limits are not built yet.',
                                style: ts(size: 13, weight: FontWeight.w600, color: Palette.grey, height: 1.5),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _stat(String label, String value, Color color, String emoji) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: <BoxShadow>[
            BoxShadow(color: Colors.black.withValues(alpha: 0.08), blurRadius: 10, offset: const Offset(0, 4)),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Text(emoji, style: const TextStyle(fontSize: 16)),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(label, style: ts(size: 12, weight: FontWeight.w700, color: Palette.grey)),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(value, style: ts(size: 24, weight: FontWeight.w900, color: color)),
          ],
        ),
      ),
    );
  }
}
