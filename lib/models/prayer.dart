class Prayer {
  final String id;
  final String content;
  final bool isChecked;
  final DateTime createdAt;
  final String userId;
  final String? groupId;
  final String? authorNickname;

  // 🆕 날짜별 체크 상태 추적 (선택사항, 안 쓰면 null 가능)
  final List<DateTime>? checkedDates;

  Prayer({
    required this.id,
    required this.content,
    required this.isChecked,
    required this.createdAt,
    required this.userId,
    this.groupId,
    this.authorNickname,
    this.checkedDates,
  });

  // 🔁 Supabase에서 가져온 Map을 Prayer 객체로 변환
  factory Prayer.fromMap(Map<String, dynamic> map) {
    return Prayer(
      id: map['id'] as String,
      content: map['content'] as String,
      isChecked: map['is_checked'] as bool,
      createdAt: DateTime.parse(map['created_at'] as String),
      userId: map['user_id'] as String,
      groupId: map['group_id'] as String?,
      authorNickname: map['author_nickname'] as String?,
      checkedDates: map['checked_dates'] != null
          ? List<String>.from(map['checked_dates'])
          .map((d) => DateTime.parse(d))
          .toList()
          : null,
    );
  }

  // 🧾 Supabase에 저장할 수 있도록 Prayer 객체를 Map으로 변환
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'content': content,
      'is_checked': isChecked,
      'created_at': createdAt.toIso8601String(),
      'user_id': userId,
      'group_id': groupId,
      'author_nickname': authorNickname,
      'checked_dates': checkedDates?.map((d) => d.toIso8601String()).toList(),
    };
  }
}
