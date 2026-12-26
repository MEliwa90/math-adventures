import 'package:flutter/material.dart';

import '../data/progress_store.dart';
import '../data/voice.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'map_screen.dart';

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key, required this.progress});

  final ProgressStore progress;

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  late String _lang = widget.progress.lang;
  late int _age = widget.progress.age;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Voice.play('H01');
    });
  }

  void _setLang(String lang) {
    if (lang == _lang) return;
    setState(() => _lang = lang);
    widget.progress.setLanguage(lang);
  }

  Future<void> _start() async {
    await widget.progress.setProfile(language: _lang, childAge: _age);
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(builder: (context) => MapScreen(progress: widget.progress)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ar = _lang == 'ar';
    return Scaffold(
      body: SkyBackground(
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              return SingleChildScrollView(
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: constraints.maxHeight),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 10, 20, 16),
                    child: Column(
                      children: <Widget>[
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.92),
                            borderRadius: BorderRadius.circular(22),
                            boxShadow: <BoxShadow>[
                              BoxShadow(color: Colors.black.withValues(alpha: 0.08), blurRadius: 8, offset: const Offset(0, 3)),
                            ],
                          ),
                          child: Text(
                            ar ? '⭐ مغامرات الحساب' : '⭐ Math Adventures',
                            style: ts(size: 17, weight: FontWeight.w800, color: Palette.sky),
                          ),
                        ),
                        const SizedBox(height: 6),
                        const OwlImage(asset: 'assets/images/owl_wave.png', size: 208),
                        WoodenSign(
                          text: ar ? 'أهلاً بيك يا بطل!' : 'Welcome, hero!',
                          fontSize: 27,
                        ),
                        const SizedBox(height: 10),
                        Text(
                          ar ? 'هنتعلّم الحساب وإحنا بنلعب، درس ورا درس.' : 'We learn maths by playing, one lesson at a time.',
                          textAlign: TextAlign.center,
                          style: ts(size: 17, weight: FontWeight.w600, color: const Color(0xFF2B4A63)),
                        ),
                        const SizedBox(height: 18),
                        _languageCard(ar),
                        const SizedBox(height: 14),
                        _ageCard(ar),
                        const SizedBox(height: 20),
                        GlossyButton(
                          label: ar ? 'يلا نبدأ' : "Let's start",
                          icon: '⭐',
                          onPressed: _start,
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _languageCard(bool ar) {
    return CreamCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(
            ar ? 'اختار اللغة' : 'Choose language',
            textAlign: TextAlign.start,
            style: ts(size: 18, weight: FontWeight.w800),
          ),
          const SizedBox(height: 12),
          Row(
            children: <Widget>[
              _langButton('ar', 'العربية'),
              const SizedBox(width: 10),
              _langButton('en', 'English'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _langButton(String code, String label) {
    final selected = _lang == code;
    return Expanded(
      child: GestureDetector(
        onTap: () => _setLang(code),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          height: 56,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected ? const Color(0xFFEAF4FF) : Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: selected ? Palette.sky : const Color(0xFFE3E9EF),
              width: selected ? 2.4 : 1.6,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              if (selected) ...<Widget>[
                const Icon(Icons.check_rounded, size: 22, color: Palette.sky),
                const SizedBox(width: 4),
              ],
              Text(
                label,
                style: ts(
                  size: 19,
                  weight: FontWeight.w800,
                  color: selected ? Palette.sky : Palette.navy,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _ageCard(bool ar) {
    return CreamCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFFEAF4FF),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(
                  ar ? 'من 3 لـ 10' : 'Ages 3 to 10',
                  style: ts(size: 14, weight: FontWeight.w800, color: Palette.sky),
                ),
              ),
              const Spacer(),
              Text(ar ? 'عندك كام سنة؟' : 'How old are you?', style: ts(size: 18, weight: FontWeight.w800)),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: List<Widget>.generate(8, (i) {
              final value = 10 - i;
              final selected = _age == value;
              return Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 2.5),
                  child: GestureDetector(
                    onTap: () => setState(() => _age = value),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 160),
                      height: 52,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: selected ? Palette.yellow : Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: selected ? Palette.yellowDeep : const Color(0xFFE3E9EF),
                          width: selected ? 2.4 : 1.6,
                        ),
                        boxShadow: selected
                            ? <BoxShadow>[
                                BoxShadow(color: Palette.yellowDeep.withValues(alpha: 0.35), blurRadius: 8, offset: const Offset(0, 4)),
                              ]
                            : null,
                      ),
                      child: Text(
                        '$value',
                        style: ts(
                          size: 20,
                          weight: FontWeight.w900,
                          color: selected ? Colors.white : Palette.navy,
                        ),
                      ),
                    ),
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}
