import '../../../models/ai_generated_study_item.dart';

class AiChatMessage {
  final String text;
  final bool isUser;
  final DateTime timestamp;
  final String? studyItemId;
  final AiStudyType? studyType;
  final String? studyTitle;

  AiChatMessage({
    required this.text,
    required this.isUser,
    DateTime? timestamp,
    this.studyItemId,
    this.studyType,
    this.studyTitle,
  }) : timestamp = timestamp ?? DateTime.now();

  Map<String, dynamic> toGeminiContent() {
    return {
      'role': isUser ? 'user' : 'model',
      'parts': [
        {'text': text},
      ],
    };
  }

  Map<String, dynamic> toJson() {
    return {
      'text': text,
      'isUser': isUser,
      'timestamp': timestamp.toIso8601String(),
      if (studyItemId != null) 'studyItemId': studyItemId,
      if (studyType != null) 'studyType': studyType!.name,
      if (studyTitle != null) 'studyTitle': studyTitle,
    };
  }

  factory AiChatMessage.fromJson(Map<String, dynamic> json) {
    final rawType = json['studyType']?.toString();
    final parsedType = rawType == AiStudyType.flashcard.name
        ? AiStudyType.flashcard
        : (rawType == AiStudyType.quiz.name ? AiStudyType.quiz : null);

    return AiChatMessage(
      text: json['text'] as String? ?? '',
      isUser: json['isUser'] as bool? ?? false,
      timestamp: json['timestamp'] != null
          ? DateTime.tryParse(json['timestamp'] as String) ?? DateTime.now()
          : DateTime.now(),
      studyItemId: json['studyItemId']?.toString(),
      studyType: parsedType,
      studyTitle: json['studyTitle']?.toString(),
    );
  }
}
