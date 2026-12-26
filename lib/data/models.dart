class Question {
  const Question({
    required this.promptAr,
    required this.promptEn,
    required this.choices,
    required this.answer,
    required this.explainAr,
    required this.explainEn,
    this.frameFilled,
    this.frameTotal = 10,
  });

  final String promptAr;
  final String promptEn;
  final List<String> choices;
  final String answer;
  final String explainAr;
  final String explainEn;
  final int? frameFilled;
  final int frameTotal;

  String prompt(String lang) => lang == 'ar' ? promptAr : promptEn;
  String explain(String lang) => lang == 'ar' ? explainAr : explainEn;
}

class Lesson {
  const Lesson({
    required this.id,
    required this.age,
    required this.order,
    required this.topic,
    required this.titleAr,
    required this.titleEn,
    required this.explanationAr,
    required this.explanationEn,
    required this.rewardStars,
  });

  final String id;
  final int age;
  final int order;
  final String topic;
  final String titleAr;
  final String titleEn;
  final String explanationAr;
  final String explanationEn;
  final int rewardStars;

  String title(String lang) => lang == 'ar' ? titleAr : titleEn;
  String explanation(String lang) => lang == 'ar' ? explanationAr : explanationEn;

  factory Lesson.fromJson(Map<String, dynamic> j) {
    final title = (j['title'] as Map).cast<String, dynamic>();
    final expl = (j['explanation'] as Map).cast<String, dynamic>();
    return Lesson(
      id: j['id'] as String,
      age: (j['age'] as num).toInt(),
      order: (j['order'] as num).toInt(),
      topic: (j['topic'] as String?) ?? '',
      titleAr: (title['ar'] as String?) ?? '',
      titleEn: (title['en'] as String?) ?? '',
      explanationAr: (expl['ar'] as String?) ?? '',
      explanationEn: (expl['en'] as String?) ?? '',
      rewardStars: ((j['reward_stars'] as num?) ?? 3).toInt(),
    );
  }
}
