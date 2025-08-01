import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../models/prayer.dart';
import '../prayer/add_prayer_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _supabase = Supabase.instance.client;
  List<Prayer> _prayers = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadTodayPrayers();
  }

  Future<void> _loadTodayPrayers() async {
    setState(() => _loading = true);
    final todayStr = DateTime.now().toIso8601String().substring(0, 10);

    final response = await _supabase
        .from('prayers')
        .select('id, content, created_at, user_id, checked_dates')
        .order('created_at', ascending: false);

    final data = response as List;
    final prayers = data
        .map((item) => Prayer.fromMap(item))
        .where((p) => p.createdAt.toIso8601String().startsWith(todayStr))
        .toList();

    setState(() {
      _prayers = prayers;
      _loading = false;
    });
  }

  Future<void> _toggleCheck(Prayer prayer) async {
    final today = DateTime.now().toIso8601String().substring(0, 10);
    final updatedDates = List<String>.from(
        (prayer.checkedDates ?? []).map((date) => date.toIso8601String())
    );

    if (updatedDates.contains(today)) {
      updatedDates.remove(today);
    } else {
      updatedDates.add(today);
    }

    await _supabase.from('prayers').update({
      'checked_dates': updatedDates,
    }).eq('id', prayer.id);

    _loadTodayPrayers();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('오늘의 기도제목 🙏'),
        actions: [
          IconButton(onPressed: _loadTodayPrayers, icon: const Icon(Icons.refresh)),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _prayers.isEmpty
          ? const Center(child: Text('오늘의 기도제목이 없어요 😇'))
          : ListView.builder(
        itemCount: _prayers.length,
        itemBuilder: (context, index) {
          final prayer = _prayers[index];
          final today = DateTime.now().toIso8601String().substring(0, 10);
          final checked = (prayer.checkedDates ?? []).contains(today);          return ListTile(
            title: Text(prayer.content),
            subtitle: Text(
              '작성일: ${prayer.createdAt.toLocal().toString().split(' ')[0]}',
            ),
            trailing: Checkbox(
              value: checked,
              onChanged: (_) => _toggleCheck(prayer),
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AddPrayerScreen()),
          ).then((_) => _loadTodayPrayers());
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
