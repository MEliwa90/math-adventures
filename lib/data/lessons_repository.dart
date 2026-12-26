import 'dart:convert';

import 'package:flutter/services.dart';

import 'models.dart';

class LessonsRepository {
  LessonsRepository._(this.all);

  final List<Lesson> all;
  static LessonsRepository? _instance;

  static LessonsRepository get instance {
    final repo = _instance;
    if (repo == null) {
      throw StateError('LessonsRepository.load() was not awaited');
    }
    return repo;
  }

  static Future<void> load() async {
    final raw = await rootBundle.loadString('assets/data/lessons_ar_en.json');
    final data = jsonDecode(raw) as Map<String, dynamic>;
    final list = (data['lessons'] as List)
        .map((e) => Lesson.fromJson((e as Map).cast<String, dynamic>()))
        .toList();
    list.sort((a, b) {
      final byAge = a.age.compareTo(b.age);
      return byAge != 0 ? byAge : a.order.compareTo(b.order);
    });
    _instance = LessonsRepository._(list);
  }

  List<Lesson> forAge(int age) => all.where((l) => l.age == age).toList();

  Lesson? byId(String id) {
    for (final lesson in all) {
      if (lesson.id == id) return lesson;
    }
    return null;
  }

  int get total => all.length;
}
