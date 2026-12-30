enum QuestionStatus {
  pending(apiValue: 'PENDING', label: '대기중', resultMessage: null),
  rejected(apiValue: 'REJECTED', label: '반려', resultMessage: '반려된 질문입니다'),
  approved(apiValue: 'APPROVED', label: '승인', resultMessage: '승인된 질문입니다');

  const QuestionStatus({
    required this.apiValue,
    required this.label,
    required this.resultMessage,
  });

  final String apiValue;
  final String label;
  final String? resultMessage;

  static QuestionStatus fromApi(String? value) => QuestionStatus.values
      .firstWhere((e) => e.apiValue == value, orElse: () => pending);
}

/// 학생이 제안한 질문
class Question {
  final int id;
  final QuestionStatus status;

  /// 화면 표시용 "학번 이름"
  final String author;
  final String content;

  /// 질문과 함께 제안한 이모지 (선택)
  final String? emoji;
  final String? rejectReason;
  final DateTime createdAt;

  const Question({
    required this.id,
    required this.status,
    required this.author,
    required this.content,
    required this.createdAt,
    this.emoji,
    this.rejectReason,
  });

  factory Question.fromJson(Map<String, dynamic> json) => Question(
    id: (json['id'] as num).toInt(),
    status: QuestionStatus.fromApi(json['status'] as String?),
    author: '${json['writerSchoolNumber'] ?? ''} ${json['writerName'] ?? ''}'
        .trim(),
    content: json['question'] as String,
    emoji: json['emoji'] as String?,
    rejectReason: json['rejectReason'] as String?,
    createdAt: DateTime.parse(json['createdAt'] as String),
  );

  /// 화면 표시용 "이모지 질문"
  String get displayText => '${emoji ?? ''} $content'.trim();

  Question copyWith({QuestionStatus? status, String? rejectReason}) => Question(
    id: id,
    status: status ?? this.status,
    author: author,
    content: content,
    emoji: emoji,
    createdAt: createdAt,
    rejectReason: rejectReason ?? this.rejectReason,
  );
}
