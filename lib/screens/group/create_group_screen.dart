import 'dart:math';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class CreateGroupScreen extends StatefulWidget {
  const CreateGroupScreen({super.key});

  @override
  State<CreateGroupScreen> createState() => _CreateGroupScreenState();
}

class _CreateGroupScreenState extends State<CreateGroupScreen> {
  final _groupNameController = TextEditingController();
  final _supabase = Supabase.instance.client;
  bool _loading = false;
  String? _error;
  String? _inviteCode;

  String _generateCode() {
    const chars = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
    return List.generate(6, (index) {
      final rand = Random();
      return chars[rand.nextInt(chars.length)];
    }).join();
  }

  Future<void> _createGroup() async {
    final name = _groupNameController.text.trim();
    if (name.isEmpty) {
      setState(() => _error = '그룹 이름을 입력해 주세요');
      return;
    }

    final user = _supabase.auth.currentUser;
    if (user == null) return;

    final code = _generateCode();
    setState(() => _loading = true);

    try {
      final group = await _supabase.from('group').insert({
        'name': name,
        'invite_code': code,
        'created_by': user.id,
      }).select().single();

      await _supabase.from('group_member').insert({
        'group_id': group['id'],
        'user_id': user.id,
      });

      setState(() => _inviteCode = code);
    } catch (e) {
      setState(() => _error = '오류가 발생했습니다');
    } finally {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('그룹 만들기')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            TextField(
              controller: _groupNameController,
              decoration: const InputDecoration(labelText: '그룹 이름'),
            ),
            const SizedBox(height: 16),
            if (_error != null)
              Text(_error!, style: const TextStyle(color: Colors.red)),
            if (_inviteCode != null)
              Text('✅ 그룹 생성 완료! 코드: $_inviteCode'),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _loading ? null : _createGroup,
              child: _loading
                  ? const CircularProgressIndicator()
                  : const Text('그룹 만들기'),
            ),
          ],
        ),
      ),
    );
  }
}
