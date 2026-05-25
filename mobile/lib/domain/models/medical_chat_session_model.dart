import 'medical_chat_message_model.dart';

class MedicalChatSession {
  const MedicalChatSession({
    required this.id,
    required this.title,
    this.latestSeverity,
    this.primarySpecialty,
    required this.createdAt,
    required this.updatedAt,
  });

  final int id;
  final String title;
  final String? latestSeverity;
  final String? primarySpecialty;
  final DateTime createdAt;
  final DateTime updatedAt;

  factory MedicalChatSession.fromJson(Map<String, dynamic> json) {
    return MedicalChatSession(
      id: (json['id'] as num).toInt(),
      title: json['title'] as String? ?? 'Symptoms consultation',
      latestSeverity: json['latestSeverity'] as String?,
      primarySpecialty: json['primarySpecialty'] as String?,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
    );
  }
}

class MedicalChatConversation {
  const MedicalChatConversation({
    required this.session,
    required this.messages,
  });

  final MedicalChatSession session;
  final List<MedicalChatMessage> messages;

  factory MedicalChatConversation.fromJson(Map<String, dynamic> json) {
    return MedicalChatConversation(
      session: MedicalChatSession.fromJson(
        json['session'] as Map<String, dynamic>,
      ),
      messages: (json['messages'] as List? ?? const [])
          .cast<Map<String, dynamic>>()
          .map(MedicalChatMessage.fromJson)
          .toList(),
    );
  }
}
