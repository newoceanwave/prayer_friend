import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class JoinGroupScreen extends StatefulWidget {
  const JoinGroupScreen({super.key});

  @override
  State<JoinGroupScreen> createState() => _JoinGroupScreenState();
}

class _JoinGroupScreenState extends State<JoinGroupScreen> {
  final _supabase = Supabase.instance.client;
  final _codeController = TextEditingController();
  bool _loading = false;
  String? _message;

  Future<void> _joinGroup() async {
    final code = _codeController.text.trim().toUpperCase();
    final user = _supabase.auth.currentUser;
    if (code.isEmpty || user == null) return;

    setState(() {
      _loading = true;
      _message = null;
    });

    try {
      final groups = await _supabase
          .from('group')
          .select()
          .eq('invite_code', code)
          .limit(1);

      if (groups.isEmpty) {
        setState(() => _message = '❌ 해당 코드를 가진 그룹이 없어요.');
        return;
      }

      final group = groups.first;
      final existing = await _supabase
          .from('group_member')
          .select()
          .eq('group_id', group['id'])
          .eq('user_id', user.id);

      if (existing.isNotEmpty) {
        setState(() => _message = '✅ 이미 이 그룹에 참여하고 있어요!');
        return;
      }

      await _supabase.from('group_member').insert({
        'group_id': group['id'],
        'user_id': user.id,
      });

      setState(() => _message = '✅ 그룹에 참여했어요!');
    } catch (e) {
      setState(() => _message = '오류가 발생했습니다');
    } finally {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('그룹 참여')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const Text('초대 코드를 입력해 주세요', style: TextStyle(fontSize: 18)),
            const SizedBox(height: 16),
            TextField(
              controller: _codeController,
              textCapitalization: TextCapitalization.characters,
              decoration: const InputDecoration(
                labelText: '초대 코드 (예: X7Y2ZQ)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            if (_message != null)
              Text(_message!,
                  style: TextStyle(
                      color: _message!.startsWith('✅') ? Colors.green : Colors.red)),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _loading ? null : _joinGroup,
              child: _loading
                  ? const CircularProgressIndicator()
                  : const Text('참여하기'),
            )
          ],
        ),
      ),
    );
  }
}
