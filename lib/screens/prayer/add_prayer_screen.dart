import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AddPrayerScreen extends StatefulWidget {
  const AddPrayerScreen({super.key});

  @override
  State<AddPrayerScreen> createState() => _AddPrayerScreenState();
}

class _AddPrayerScreenState extends State<AddPrayerScreen> {
  final _supabase = Supabase.instance.client;
  final _contentController = TextEditingController();
  bool _loading = false;
  String? _error;

  Future<void> _submitPrayer() async {
    final content = _contentController.text.trim();
    final user = _supabase.auth.currentUser;

    if (content.isEmpty) {
      setState(() => _error = '기도 내용을 입력해 주세요');
      return;
    }
    if (user == null) {
      setState(() => _error = '로그인이 필요합니다');
      return;
    }

    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      await _supabase.from('prayers').insert({
        'content': content,
        'user_id': user.id,
        'checked_dates': [],
      });

      if (mounted) Navigator.pop(context);
    } catch (e) {
      setState(() => _error = '오류가 발생했습니다');
    } finally {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('기도제목 추가')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const Text('✍️ 오늘의 기도제목을 적어주세요'),
            const SizedBox(height: 16),
            TextField(
              controller: _contentController,
              maxLines: 4,
              decoration: const InputDecoration(
                labelText: '기도 내용',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            if (_error != null) Text(_error!, style: const TextStyle(color: Colors.red)),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _loading ? null : _submitPrayer,
              child: _loading
                  ? const CircularProgressIndicator()
                  : const Text('등록하기'),
            )
          ],
        ),
      ),
    );
  }
}
