enum QuestionStatus {
  pending(
    apiValue: 'PENDING',
    label: '대기중',
    emptyMessage: '아직 들어온 질문이 없어요.',
    resultMessage: null,
  ),
  rejected(
    apiValue: 'REJECTED',
    label: '거절',
    emptyMessage: '아직 거절한 질문이 없어요.',
    resultMessage: '거절된 질문입니다',
  ),
  approved(
    apiValue: 'APPROVED',
    label: '승인',
    emptyMessage: '아직 승인한 질문이 없어요.',
    resultMessage: '승인된 질문입니다',
  );

  const QuestionStatus({
    required this.apiValue,
    required this.label,
    required this.emptyMessage,
    required this.resultMessage,
  });

  final String apiValue;
  final String label;

  /// 목록이 비었을 때 보여줄 문구
  final String emptyMessage;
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
  final DateTime createdAt;

  const Question({
    required this.id,
    required this.status,
    required this.author,
    required this.content,
    required this.createdAt,
    this.emoji,
  });

  factory Question.fromJson(Map<String, dynamic> json) => Question(
    id: (json['id'] as num).toInt(),
    status: QuestionStatus.fromApi(json['status'] as String?),
    author: '${json['writerSchoolNumber'] ?? ''} ${json['writerName'] ?? ''}'
        .trim(),
    content: json['question'] as String,
    emoji: json['emoji'] as String?,
    createdAt: DateTime.parse(json['createdAt'] as String),
  );

  /// 화면 표시용 "이모지 질문"
  String get displayText => '${emoji ?? ''} $content'.trim();

  Question copyWith({QuestionStatus? status}) => Question(
    id: id,
    status: status ?? this.status,
    author: author,
    content: content,
    emoji: emoji,
    createdAt: createdAt,
  );
}
