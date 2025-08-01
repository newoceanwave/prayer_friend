import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../models/prayer.dart';

class GroupPrayersScreen extends StatefulWidget {
  final String groupId;
  final String groupName;

  const GroupPrayersScreen({
    super.key,
    required this.groupId,
    required this.groupName,
  });

  @override
  State<GroupPrayersScreen> createState() => _GroupPrayersScreenState();
}

class _GroupPrayersScreenState extends State<GroupPrayersScreen> {
  final _supabase = Supabase.instance.client;
  List<Prayer> _prayers = [];
  Map<String, String> _userNicknames = {};
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadGroupPrayers();
  }

  Future<void> _loadGroupPrayers() async {
    setState(() => _loading = true);

    // 1. 기도제목 불러오기
    final response = await _supabase
        .from('prayers')
        .select('id, content, created_at, user_id, checked_dates')
        .eq('group_id', widget.groupId)
        .order('created_at', ascending: false);

    final data = response as List;
    final prayers = data.map((item) => Prayer.fromMap(item)).toList();

    // 2. 유저 닉네임 매핑
    final userIds = prayers.map((p) => p.userId).toSet().toList();
    final nicknameRows = await _supabase
        .from('users')
        .select('id, nickname')
        .in_('id', userIds); // ✅ inFilter → in_ 으로 수정

    final nicknames = {
      for (var row in nicknameRows)
        row['id'] as String: (row['nickname'] ?? '알 수 없음') as String
    };

    setState(() {
      _prayers = prayers;
      _userNicknames = nicknames;
      _loading = false;
    });
  }

  Future<void> _toggleCheck(Prayer prayer) async {
    final today = DateTime.now().toIso8601String().substring(0, 10);

    // null-safe 처리
    final updatedDates = List<String>.from(prayer.checkedDates ?? []);

    if (updatedDates.contains(today)) {
      updatedDates.remove(today);
    } else {
      updatedDates.add(today);
    }

    await _supabase.from('prayers').update({
      'checked_dates': updatedDates,
    }).eq('id', prayer.id);

    _loadGroupPrayers();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('${widget.groupName}의 기도제목')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _prayers.isEmpty
          ? const Center(child: Text('아직 등록된 기도제목이 없어요 🙏'))
          : ListView.builder(
        itemCount: _prayers.length,
        itemBuilder: (context, index) {
          final prayer = _prayers[index];
          final today = DateTime.now().toIso8601String().substring(0, 10);

          final checked = prayer.checkedDates?.contains(today) ?? false; // ✅ null-safe 처리

          return ListTile(
            title: Text(prayer.content),
            subtitle: Text(
              '작성일: ${prayer.createdAt.toLocal().toString().split(' ')[0]}\n작성자: ${_userNicknames[prayer.userId] ?? '알 수 없음'}',
            ),
            isThreeLine: true,
            trailing: Checkbox(
              value: checked,
              onChanged: (_) => _toggleCheck(prayer),
            ),
          );
        },
      ),
    );
  }
}
