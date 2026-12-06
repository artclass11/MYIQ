import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class TestRecord {
  const TestRecord({
    required this.completedAt,
    required this.title,
    required this.category,
    required this.score,
    required this.total,
    required this.durationSeconds,
  });

  final DateTime completedAt;
  final String title;
  final String category;
  final int score;
  final int total;
  final int durationSeconds;

  double get percentage => total == 0 ? 0 : score / total;

  Map<String, Object> toJson() => {
        'completedAt': completedAt.toIso8601String(),
        'title': title,
        'category': category,
        'score': score,
        'total': total,
        'durationSeconds': durationSeconds,
      };

  factory TestRecord.fromJson(Map<String, dynamic> json) {
    return TestRecord(
      completedAt: DateTime.tryParse(json['completedAt'] as String? ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0),
      title: json['title'] as String? ?? 'Practice session',
      category: json['category'] as String? ?? 'Mixed',
      score: (json['score'] as num?)?.toInt() ?? 0,
      total: (json['total'] as num?)?.toInt() ?? 0,
      durationSeconds: (json['durationSeconds'] as num?)?.toInt() ?? 0,
    );
  }
}

class ProgressStore {
  static const _storageKey = 'myiq.progress.v1';

  static Future<List<TestRecord>> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_storageKey);
    if (raw == null || raw.isEmpty) return [];

    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return [];
      return decoded
          .whereType<Map>()
          .map((item) => TestRecord.fromJson(
                Map<String, dynamic>.from(item),
              ))
          .toList()
        ..sort((a, b) => b.completedAt.compareTo(a.completedAt));
    } on FormatException {
      return [];
    } on TypeError {
      return [];
    }
  }

  static Future<void> save(TestRecord record) async {
    final prefs = await SharedPreferences.getInstance();
    final records = await load();
    records.insert(0, record);
    final recent = records.take(50).map((item) => item.toJson()).toList();
    await prefs.setString(_storageKey, jsonEncode(recent));
  }
}
