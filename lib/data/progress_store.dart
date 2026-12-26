import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ProgressStore extends ChangeNotifier {
  static const _kLang = 'lang';
  static const _kAge = 'age';
  static const _kOnboarded = 'onboarded';
  static const _kStars = 'stars_by_lesson';
  static const _kSeconds = 'seconds_by_day';

  String lang = 'ar';
  int age = 5;
  bool onboarded = false;
  Map<String, int> starsByLesson = <String, int>{};
  Map<String, int> secondsByDay = <String, int>{};

  SharedPreferences? _prefs;

  bool get isArabic => lang == 'ar';
  TextDirection get dir => isArabic ? TextDirection.rtl : TextDirection.ltr;

  String t(String ar, String en) => isArabic ? ar : en;

  int get totalStars {
    var sum = 0;
    for (final value in starsByLesson.values) {
      sum += value;
    }
    return sum;
  }

  int get lessonsCompleted => starsByLesson.length;

  int get minutesToday => ((secondsByDay[_todayKey()] ?? 0) / 60).round();

  int get minutesThisWeek {
    var seconds = 0;
    for (var i = 0; i < 7; i++) {
      seconds += secondsByDay[_keyFor(DateTime.now().subtract(Duration(days: i)))] ?? 0;
    }
    return (seconds / 60).round();
  }

  List<MapEntry<String, int>> get lastSevenDays {
    final out = <MapEntry<String, int>>[];
    for (var i = 6; i >= 0; i--) {
      final day = DateTime.now().subtract(Duration(days: i));
      out.add(MapEntry(_keyFor(day), secondsByDay[_keyFor(day)] ?? 0));
    }
    return out;
  }

  int starsFor(String lessonId) => starsByLesson[lessonId] ?? 0;
  bool isCompleted(String lessonId) => starsByLesson.containsKey(lessonId);

  Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _prefs = prefs;
      lang = prefs.getString(_kLang) ?? 'ar';
      age = prefs.getInt(_kAge) ?? 5;
      onboarded = prefs.getBool(_kOnboarded) ?? false;
      starsByLesson = _decode(prefs.getString(_kStars));
      secondsByDay = _decode(prefs.getString(_kSeconds));
    } catch (_) {
      // Storage unavailable: keep in-memory defaults instead of crashing.
    }
  }

  Future<void> setProfile({required String language, required int childAge}) async {
    lang = language;
    age = childAge;
    onboarded = true;
    notifyListeners();
    await _save();
  }

  Future<void> setLanguage(String language) async {
    lang = language;
    notifyListeners();
    await _save();
  }

  Future<void> recordLesson(String lessonId, int stars) async {
    final best = starsByLesson[lessonId] ?? 0;
    if (stars > best) {
      starsByLesson[lessonId] = stars;
    }
    notifyListeners();
    await _save();
  }

  Future<void> addSeconds(int seconds) async {
    if (seconds <= 0) return;
    final key = _todayKey();
    secondsByDay[key] = (secondsByDay[key] ?? 0) + seconds;
    await _save();
  }

  Future<void> _save() async {
    final prefs = _prefs;
    if (prefs == null) return;
    try {
      await prefs.setString(_kLang, lang);
      await prefs.setInt(_kAge, age);
      await prefs.setBool(_kOnboarded, onboarded);
      await prefs.setString(_kStars, jsonEncode(starsByLesson));
      await prefs.setString(_kSeconds, jsonEncode(secondsByDay));
    } catch (_) {
      // Ignore write failures; the session keeps working in memory.
    }
  }

  Map<String, int> _decode(String? raw) {
    if (raw == null || raw.isEmpty) return <String, int>{};
    try {
      final map = jsonDecode(raw) as Map<String, dynamic>;
      final out = <String, int>{};
      map.forEach((key, value) {
        if (value is num) out[key] = value.toInt();
      });
      return out;
    } catch (_) {
      return <String, int>{};
    }
  }

  String _todayKey() => _keyFor(DateTime.now());

  String _keyFor(DateTime d) {
    final month = d.month.toString().padLeft(2, '0');
    final day = d.day.toString().padLeft(2, '0');
    return '${d.year}-$month-$day';
  }
}
