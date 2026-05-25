class MedicalChatResponse {
  const MedicalChatResponse({
    required this.reply,
    required this.primarySpecialty,
    required this.suggestedSpecialties,
    required this.severity,
    this.emergencyAdvice,
    required this.followUpQuestions,
    this.ambulanceNumber,
    this.fallbackUsed,
    this.fallbackReason,
  });

  final String reply;
  final String primarySpecialty;
  final List<String> suggestedSpecialties;
  final String severity;
  final String? emergencyAdvice;
  final List<String> followUpQuestions;
  final String? ambulanceNumber;
  final bool? fallbackUsed;
  final String? fallbackReason;

  factory MedicalChatResponse.fromJson(Map<String, dynamic> json) {
    return MedicalChatResponse(
      reply: json['reply'] as String? ?? '',
      primarySpecialty: json['primarySpecialty'] as String? ?? '',
      suggestedSpecialties: (json['suggestedSpecialties'] as List? ?? const [])
          .map((value) => value.toString())
          .toList(),
      severity: json['severity'] as String? ?? 'normal',
      emergencyAdvice: json['emergencyAdvice'] as String?,
      followUpQuestions: (json['followUpQuestions'] as List? ?? const [])
          .map((value) => value.toString())
          .toList(),
      ambulanceNumber: json['ambulanceNumber'] as String?,
      fallbackUsed: json['fallbackUsed'] as bool?,
      fallbackReason: json['fallbackReason'] as String?,
    );
  }
}
