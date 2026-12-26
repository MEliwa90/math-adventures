import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'data/lessons_repository.dart';
import 'data/progress_store.dart';
import 'data/voice.dart';
import 'screens/welcome_screen.dart';
import 'theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations(<DeviceOrientation>[DeviceOrientation.portraitUp]);
  final progress = ProgressStore();
  await progress.load();
  await LessonsRepository.load();
  await Voice.load();
  runApp(MathAdventuresApp(progress: progress));
}

class MathAdventuresApp extends StatelessWidget {
  const MathAdventuresApp({super.key, required this.progress});

  final ProgressStore progress;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: progress,
      builder: (context, _) {
        return MaterialApp(
          title: 'مغامرات الحساب',
          debugShowCheckedModeBanner: false,
          theme: ThemeData(
            useMaterial3: true,
            fontFamily: 'Cairo',
            scaffoldBackgroundColor: Palette.cream,
            colorScheme: ColorScheme.fromSeed(seedColor: Palette.sky),
          ),
          builder: (context, child) {
            return Directionality(
              textDirection: progress.dir,
              child: child ?? const SizedBox.shrink(),
            );
          },
          home: WelcomeScreen(progress: progress),
        );
      },
    );
  }
}
