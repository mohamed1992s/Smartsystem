class MedicalChatMessage {
  const MedicalChatMessage({
    required this.id,
    required this.sessionId,
    required this.senderRole,
    required this.content,
    this.severity,
    this.suggestedSpecialty,
    this.emergencyAdvice,
    required this.createdAt,
  });

  final int id;
  final int sessionId;
  final String senderRole;
  final String content;
  final String? severity;
  final String? suggestedSpecialty;
  final String? emergencyAdvice;
  final DateTime createdAt;

  bool get isPatient => senderRole.toLowerCase() == 'patient';
  bool get isAssistant => senderRole.toLowerCase() == 'assistant';

  factory MedicalChatMessage.fromJson(Map<String, dynamic> json) {
    return MedicalChatMessage(
      id: (json['id'] as num).toInt(),
      sessionId: (json['sessionId'] as num).toInt(),
      senderRole: json['senderRole'] as String? ?? '',
      content: json['content'] as String? ?? '',
      severity: json['severity'] as String?,
      suggestedSpecialty: json['suggestedSpecialty'] as String?,
      emergencyAdvice: json['emergencyAdvice'] as String?,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }
}
