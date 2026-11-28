import 'dart:convert';
import 'lesson.dart';
import 'word.dart';

class CustomWord {
  final String uzbek;
  final String russian;

  const CustomWord({required this.uzbek, required this.russian});

  Map<String, dynamic> toJson() => {'uzbek': uzbek, 'russian': russian};

  factory CustomWord.fromJson(Map<String, dynamic> j) =>
      CustomWord(uzbek: j['uzbek'] as String, russian: j['russian'] as String);
}

class CustomCollection {
  final String id;
  final String title;
  final List<CustomWord> words;

  const CustomCollection({
    required this.id,
    required this.title,
    required this.words,
  });

  Lesson toLesson({Set<String>? completedModes}) => Lesson(
        id: id,
        title: title,
        subtitle: '${words.length} слов',
        totalCards: words.length,
        learnedCards: 0,
        words: words
            .map((w) => Word(uzbek: w.uzbek, russian: w.russian))
            .toList(),
        completedModes: completedModes ?? {},
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'words': words.map((w) => w.toJson()).toList(),
      };

  factory CustomCollection.fromJson(Map<String, dynamic> j) =>
      CustomCollection(
        id: j['id'] as String,
        title: j['title'] as String,
        words: (j['words'] as List)
            .map((w) => CustomWord.fromJson(w as Map<String, dynamic>))
            .toList(),
      );

  static List<CustomCollection> listFromJson(String s) {
    final list = jsonDecode(s) as List;
    return list
        .map((e) => CustomCollection.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  static String listToJson(List<CustomCollection> cols) =>
      jsonEncode(cols.map((c) => c.toJson()).toList());
}
