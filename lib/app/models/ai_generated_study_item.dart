import '../modules/flashcard/models/flashcard_model.dart';
import '../modules/quiz/models/quiz_question_model.dart';

enum AiStudyType { quiz, flashcard }

class AiGeneratedStudyItem {
  final String id;
  final String title;
  final AiStudyType type;
  final DateTime createdAt;
  final List<QuizQuestionModel> questions;
  final List<FlashcardModel> flashcards;

  const AiGeneratedStudyItem({
    required this.id,
    required this.title,
    required this.type,
    required this.createdAt,
    this.questions = const [],
    this.flashcards = const [],
  });

  int get itemCount =>
      type == AiStudyType.quiz ? questions.length : flashcards.length;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'type': type.name,
      'createdAt': createdAt.toIso8601String(),
      'questions': questions.map((q) => q.toJson()).toList(),
      'flashcards': flashcards.map((f) => f.toJson()).toList(),
    };
  }

  factory AiGeneratedStudyItem.fromJson(Map<String, dynamic> json) {
    final typeName = json['type']?.toString() ?? 'quiz';
    final parsedType = typeName == AiStudyType.flashcard.name
        ? AiStudyType.flashcard
        : AiStudyType.quiz;

    final rawQuestions = json['questions'] as List<dynamic>? ?? const [];
    final rawFlashcards = json['flashcards'] as List<dynamic>? ?? const [];

    return AiGeneratedStudyItem(
      id: json['id']?.toString() ?? '',
      title: json['title']?.toString() ?? 'Latihan AI',
      type: parsedType,
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'].toString()) ?? DateTime.now()
          : DateTime.now(),
      questions: rawQuestions
          .whereType<Map<String, dynamic>>()
          .map(QuizQuestionModel.fromJson)
          .toList(),
      flashcards: rawFlashcards
          .whereType<Map<String, dynamic>>()
          .map(FlashcardModel.fromJson)
          .toList(),
    );
  }
}
