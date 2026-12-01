enum QuestionType {
  passFail('Pass / Fail'),
  yesNo('Yes / No'),
  numericRange('Numeric Reading');

  const QuestionType(this.label);
  final String label;
}

enum CheckAnswerState {
  unanswered,
  passed,
  failed,
  notApplicable,
}

class InspectionQuestion {
  final String id;
  final String prompt;
  final QuestionType type;
  final bool required;
  final String? conditionalOnQuestionId;
  final String? guidance;
  final String? unit;
  final double? minAcceptable;
  final double? maxAcceptable;

  const InspectionQuestion({
    required this.id,
    required this.prompt,
    required this.type,
    required this.required,
    this.conditionalOnQuestionId,
    this.guidance,
    this.unit,
    this.minAcceptable,
    this.maxAcceptable,
  });
}

class InspectionTemplate {
  final String id;
  final String title;
  final String revision;
  final List<String> applicableCategories;
  final int estimatedMinutes;
  final List<InspectionQuestion> questions;

  const InspectionTemplate({
    required this.id,
    required this.title,
    required this.revision,
    required this.applicableCategories,
    required this.estimatedMinutes,
    required this.questions,
  });
}

class InspectionAnswer {
  final String questionId;
  final CheckAnswerState state;
  final String? numericValue;
  final String? note;

  const InspectionAnswer({
    required this.questionId,
    required this.state,
    this.numericValue,
    this.note,
  });

  InspectionAnswer copyWith({
    CheckAnswerState? state,
    String? numericValue,
    String? note,
  }) {
    return InspectionAnswer(
      questionId: questionId,
      state: state ?? this.state,
      numericValue: numericValue ?? this.numericValue,
      note: note ?? this.note,
    );
  }
}

class InspectionResponse {
  final String id;
  final String templateId;
  final String templateTitle;
  final String assetId;
  final String assetTag;
  final String assetName;
  final String performedBy;
  final DateTime startedAt;
  final DateTime completedAt;
  final List<InspectionAnswer> answers;
  final bool passedOverall;
  final String notes;
  final List<String> attachments;
  final String? generatedWorkOrderId;
  final bool syncedToServer;

  const InspectionResponse({
    required this.id,
    required this.templateId,
    required this.templateTitle,
    required this.assetId,
    required this.assetTag,
    required this.assetName,
    required this.performedBy,
    required this.startedAt,
    required this.completedAt,
    required this.answers,
    required this.passedOverall,
    required this.notes,
    required this.attachments,
    this.generatedWorkOrderId,
    this.syncedToServer = true,
  });

  InspectionResponse copyWith({bool? syncedToServer}) {
    return InspectionResponse(
      id: id,
      templateId: templateId,
      templateTitle: templateTitle,
      assetId: assetId,
      assetTag: assetTag,
      assetName: assetName,
      performedBy: performedBy,
      startedAt: startedAt,
      completedAt: completedAt,
      answers: answers,
      passedOverall: passedOverall,
      notes: notes,
      attachments: attachments,
      generatedWorkOrderId: generatedWorkOrderId,
      syncedToServer: syncedToServer ?? this.syncedToServer,
    );
  }
}
