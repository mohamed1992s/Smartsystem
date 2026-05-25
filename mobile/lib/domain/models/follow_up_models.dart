import '../enums/enums.dart';

/// Mirror of `SPFS.Application.DTOs.FollowUpModule.FollowUpQuestionDto`.
class FollowUpQuestion {
  final int followUpQuestionId;
  final String code;
  final String text;
  final int sortOrder;
  final bool isRequired;

  const FollowUpQuestion({
    required this.followUpQuestionId,
    required this.code,
    required this.text,
    required this.sortOrder,
    required this.isRequired,
  });

  factory FollowUpQuestion.fromJson(Map<String, dynamic> json) =>
      FollowUpQuestion(
        followUpQuestionId: json['followUpQuestionId'] as int,
        code: json['code'] as String? ?? '',
        text: json['text'] as String? ?? '',
        sortOrder: json['sortOrder'] as int? ?? 0,
        isRequired: json['isRequired'] as bool? ?? true,
      );
}

/// Mirror of `FollowUpPlanDto`.
class FollowUpPlan {
  final int followUpPlanId;
  final int patientId;
  final String patientName;
  final int doctorId;
  final RiskLevel riskLevel;
  final int durationDays;
  final DateTime startDate;
  final DateTime endDate;
  final FollowUpPlanStatus status;
  final DateTime? nextPromptAt;
  final DateTime? lastPromptAt;
  final String? notes;
  final List<FollowUpQuestion> questions;

  const FollowUpPlan({
    required this.followUpPlanId,
    required this.patientId,
    required this.patientName,
    required this.doctorId,
    required this.riskLevel,
    required this.durationDays,
    required this.startDate,
    required this.endDate,
    required this.status,
    required this.nextPromptAt,
    required this.lastPromptAt,
    required this.notes,
    required this.questions,
  });

  factory FollowUpPlan.fromJson(Map<String, dynamic> json) => FollowUpPlan(
        followUpPlanId: json['followUpPlanId'] as int,
        patientId: json['patientId'] as int,
        patientName: json['patientName'] as String? ?? '',
        doctorId: json['doctorId'] as int? ?? 0,
        riskLevel: RiskLevel.fromWire(json['riskLevel']),
        durationDays: json['durationDays'] as int? ?? 7,
        startDate: DateTime.parse(json['startDate'] as String).toLocal(),
        endDate: DateTime.parse(json['endDate'] as String).toLocal(),
        status: FollowUpPlanStatus.fromWire(json['status']),
        nextPromptAt: json['nextPromptAt'] == null
            ? null
            : DateTime.parse(json['nextPromptAt'] as String).toLocal(),
        lastPromptAt: json['lastPromptAt'] == null
            ? null
            : DateTime.parse(json['lastPromptAt'] as String).toLocal(),
        notes: json['notes'] as String?,
        questions: (json['questions'] as List?)
                ?.map(
                    (e) => FollowUpQuestion.fromJson(e as Map<String, dynamic>))
                .toList() ??
            const [],
      );
}

/// Mirror of `FollowUpAnswerDto`.
class FollowUpAnswer {
  final int followUpQuestionId;
  final String questionCode;
  final YesNo answer;
  final int points;

  const FollowUpAnswer({
    required this.followUpQuestionId,
    required this.questionCode,
    required this.answer,
    required this.points,
  });

  factory FollowUpAnswer.fromJson(Map<String, dynamic> json) => FollowUpAnswer(
        followUpQuestionId: json['followUpQuestionId'] as int,
        questionCode: json['questionCode'] as String? ?? '',
        answer: YesNo.fromWire(json['answer']),
        points: json['points'] as int? ?? 0,
      );
}

/// Mirror of `FollowUpResponseDto`.
class FollowUpResponse {
  final int followUpResponseId;
  final int followUpPlanId;
  final int patientId;
  final PatientResponseStatus status;
  final int riskScore;
  final RiskLevel riskLevel;
  final String? comment;
  final bool submittedByFamily;
  final DateTime createdAt;
  final List<FollowUpAnswer> answers;

  const FollowUpResponse({
    required this.followUpResponseId,
    required this.followUpPlanId,
    required this.patientId,
    required this.status,
    required this.riskScore,
    required this.riskLevel,
    required this.comment,
    required this.submittedByFamily,
    required this.createdAt,
    required this.answers,
  });

  factory FollowUpResponse.fromJson(Map<String, dynamic> json) =>
      FollowUpResponse(
        followUpResponseId: (json['followUpResponseId'] as num).toInt(),
        followUpPlanId: json['followUpPlanId'] as int,
        patientId: json['patientId'] as int,
        status: PatientResponseStatus.fromWire(json['status']),
        riskScore: json['riskScore'] as int? ?? 0,
        riskLevel: RiskLevel.fromWire(json['riskLevel']),
        comment: json['comment'] as String?,
        submittedByFamily: json['submittedByFamily'] as bool? ?? false,
        createdAt: DateTime.parse(json['createdAt'] as String).toLocal(),
        answers: (json['answers'] as List?)
                ?.map((e) => FollowUpAnswer.fromJson(e as Map<String, dynamic>))
                .toList() ??
            const [],
      );
}

/// Doctor sends this when creating a plan.
class CreateFollowUpPlanRequest {
  final int patientId;
  final RiskLevel riskLevel;
  final int durationDays;
  final String? notes;
  final List<({String code, String text, bool isRequired})> extraQuestions;

  const CreateFollowUpPlanRequest({
    required this.patientId,
    required this.riskLevel,
    required this.durationDays,
    this.notes,
    this.extraQuestions = const [],
  });

  Map<String, dynamic> toJson() => {
        'patientId': patientId,
        'riskLevel': riskLevel.wire,
        'durationDays': durationDays,
        if (notes != null) 'notes': notes,
        'extraQuestions': extraQuestions
            .map((e) => {
                  'code': e.code,
                  'text': e.text,
                  'isRequired': e.isRequired,
                })
            .toList(),
      };
}

/// Patient submits this to answer a check-in.
class SubmitFollowUpResponseRequest {
  final int followUpPlanId;
  final PatientResponseStatus status;
  final String? comment;
  final List<({int questionId, String code, YesNo answer})> answers;

  const SubmitFollowUpResponseRequest({
    required this.followUpPlanId,
    required this.status,
    this.comment,
    this.answers = const [],
  });

  Map<String, dynamic> toJson() => {
        'followUpPlanId': followUpPlanId,
        'status': status.wire,
        if (comment != null) 'comment': comment,
        'answers': answers
            .map((a) => {
                  'followUpQuestionId': a.questionId,
                  'questionCode': a.code,
                  'answer': a.answer.wire,
                })
            .toList(),
      };
}
