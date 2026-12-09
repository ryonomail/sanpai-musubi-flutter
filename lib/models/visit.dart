import '../utils/calendar_utils.dart';

enum PurposeCategory {
  money("金運", "💰"),
  love("恋愛", "💕"),
  work("仕事", "💼"),
  health("健康", "🌿"),
  protection("厄除け", "🛡"),
  study("学業", "📚"),
  family("家庭", "🏠");

  final String label;
  final String emoji;
  const PurposeCategory(this.label, this.emoji);
}

class Visit {
  final String id;
  final String shrineName;
  final String? location;
  final DateTime date;
  final PurposeCategory purpose;
  final int mood; // 1〜5
  final Rokuyo rokuyo;
  final String sekkiName;
  final List<String> photoPaths;
  final DateTime createdAt;

  const Visit({
    required this.id,
    required this.shrineName,
    this.location,
    required this.date,
    required this.purpose,
    required this.mood,
    required this.rokuyo,
    required this.sekkiName,
    this.photoPaths = const [],
    required this.createdAt,
  });
}
