import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'elifba_screen.dart';

class GunlukGorevlerScreen extends StatefulWidget {
  const GunlukGorevlerScreen({super.key});

  @override
  State<GunlukGorevlerScreen> createState() => _GunlukGorevlerScreenState();
}

class _GunlukGorevlerScreenState extends State<GunlukGorevlerScreen> {
  // Task completion states
  bool _task1Done = false; // Fatiha okuma
  int _task2Counter = 0; // Besmele counter (0-3)
  bool _task2Done = false;
  bool _task3Done = false; // Elif-Ba (navigate)
  bool _task4Done = false; // Anne/baba yardım
  bool _task5Done = false; // İyilik
  String _task5Note = ''; // Optional note for task 5

  int _streakCount = 0;
  bool _allDoneDialogShown = false;

  static const String _fatihaText =
      'بِسْمِ اللّٰهِ الرَّحْمٰنِ الرَّح۪يمِ\n'
      'اَلْحَمْدُ لِلّٰهِ رَبِّ الْعَالَم۪ينَۙ\n'
      'اَلرَّحْمٰنِ الرَّح۪يمِۙ\n'
      'مَالِكِ يَوْمِ الدّ۪ينِۜ\n'
      'اِيَّاكَ نَعْبُدُ وَاِيَّاكَ نَسْتَع۪ينُۜ\n'
      'اِهْدِنَا الصِّرَاطَ الْمُسْتَق۪يمَۙ\n'
      'صِرَاطَ الَّذ۪ينَ اَنْعَمْتَ عَلَيْهِمْۙ غَيْرِ الْمَغْضُوبِ عَلَيْهِمْ وَلَا الضَّالّ۪ينَ';

  String get _todayKey {
    final now = DateTime.now();
    return 'daily_tasks_${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
  }

  String get _todayDateStr {
    final now = DateTime.now();
    return '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
  }

  @override
  void initState() {
    super.initState();
    _loadTasks();
    _loadStreak();
  }

  Future<void> _loadTasks() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonStr = prefs.getString(_todayKey);
    if (jsonStr != null) {
      final data = jsonDecode(jsonStr) as Map<String, dynamic>;
      setState(() {
        _task1Done = data['task1'] as bool? ?? false;
        _task2Counter = data['task2counter'] as int? ?? 0;
        _task2Done = data['task2'] as bool? ?? false;
        _task3Done = data['task3'] as bool? ?? false;
        _task4Done = data['task4'] as bool? ?? false;
        _task5Done = data['task5'] as bool? ?? false;
        _task5Note = data['task5note'] as String? ?? '';
      });
    }
  }

  Future<void> _saveTasks() async {
    final prefs = await SharedPreferences.getInstance();
    final data = {
      'task1': _task1Done,
      'task2counter': _task2Counter,
      'task2': _task2Done,
      'task3': _task3Done,
      'task4': _task4Done,
      'task5': _task5Done,
      'task5note': _task5Note,
    };
    await prefs.setString(_todayKey, jsonEncode(data));
  }

  Future<void> _loadStreak() async {
    final prefs = await SharedPreferences.getInstance();
    final streak = prefs.getInt('task_streak') ?? 0;
    final lastDate = prefs.getString('task_last_date') ?? '';
    setState(() {
      _streakCount = streak;
    });
    // Check if streak is still valid (last date was yesterday or today)
    if (lastDate.isNotEmpty && lastDate != _todayDateStr) {
      final lastDt = DateTime.tryParse(lastDate);
      final now = DateTime.now();
      if (lastDt != null) {
        final diff = now.difference(lastDt).inDays;
        if (diff > 1) {
          // Streak broken
          await prefs.setInt('task_streak', 0);
          setState(() => _streakCount = 0);
        }
      }
    }
  }

  Future<void> _updateStreakForCompletion() async {
    final prefs = await SharedPreferences.getInstance();
    final lastDate = prefs.getString('task_last_date') ?? '';
    if (lastDate == _todayDateStr) return; // Already updated today
    final streak = prefs.getInt('task_streak') ?? 0;
    await prefs.setInt('task_streak', streak + 1);
    await prefs.setString('task_last_date', _todayDateStr);
    setState(() => _streakCount = streak + 1);
  }

  int get _completedCount {
    int count = 0;
    if (_task1Done) count++;
    if (_task2Done) count++;
    if (_task3Done) count++;
    if (_task4Done) count++;
    if (_task5Done) count++;
    return count;
  }

  bool get _allDone => _completedCount == 5;

  void _checkAllDone() {
    if (_allDone && !_allDoneDialogShown) {
      _allDoneDialogShown = true;
      _updateStreakForCompletion();
      Future.delayed(const Duration(milliseconds: 300), () {
        if (mounted) _showCompletionDialog();
      });
    }
  }

  void _showCompletionDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('⭐', style: TextStyle(fontSize: 56)),
            const SizedBox(height: 12),
            const Text(
              'MaşaAllah!',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1ABC9C),
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            const Text(
              'Bugünkü görevlerini tamamladın! ⭐',
              style: TextStyle(fontSize: 16, color: Color(0xFF2C3E50)),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 4),
            Text(
              'Seri: $_streakCount gün 🔥',
              style: const TextStyle(
                fontSize: 14,
                color: Color(0xFFE67E22),
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
        actions: [
          Center(
            child: ElevatedButton(
              onPressed: () => Navigator.of(ctx).pop(),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1ABC9C),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text('Teşekkürler! 🌟'),
            ),
          ),
        ],
      ),
    );
  }

  void _showFatihaDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Row(
          children: [
            Text('📖', style: TextStyle(fontSize: 24)),
            SizedBox(width: 8),
            Text(
              'Fatiha Suresi',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1ABC9C),
              ),
            ),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFF1ABC9C).withOpacity(0.08),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Text(
                  _fatihaText,
                  style: TextStyle(
                    fontSize: 20,
                    fontFamily: 'Noto Naskh Arabic',
                    height: 2.0,
                    color: Color(0xFF2C3E50),
                  ),
                  textAlign: TextAlign.right,
                  textDirection: TextDirection.rtl,
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'Fatiha\'yı oku, sonra görevi tamamla!',
                style: TextStyle(fontSize: 13, color: Color(0xFF7F8C8D)),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Henüz okumadım'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              setState(() => _task1Done = true);
              _saveTasks();
              _checkAllDone();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF1ABC9C),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
            ),
            child: const Text('Okudum ✅'),
          ),
        ],
      ),
    );
  }

  void _showTask5Dialog() {
    final controller = TextEditingController(text: _task5Note);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Row(
          children: [
            Text('⭐', style: TextStyle(fontSize: 24)),
            SizedBox(width: 8),
            Text(
              'Bir İyilik Yaptım!',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1ABC9C),
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Ne iyiliği yaptın? (isteğe bağlı)',
              style: TextStyle(fontSize: 14, color: Color(0xFF7F8C8D)),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: controller,
              decoration: InputDecoration(
                hintText: 'Örn: Arkadaşıma yardım ettim...',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(color: Color(0xFF1ABC9C)),
                ),
              ),
              maxLines: 2,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('İptal'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              setState(() {
                _task5Done = true;
                _task5Note = controller.text;
              });
              _saveTasks();
              _checkAllDone();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF1ABC9C),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
            ),
            child: const Text('Tamamladım ✅'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF1ABC9C), Color(0xFF16A085)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        title: const Text(
          'Günlük Görevler ✅',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.of(context).pop(),
        ),
        elevation: 0,
        backgroundColor: Colors.transparent,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFF0FFF8), Color(0xFFFFF8E7)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Column(
          children: [
            // Progress section
            Container(
              margin: const EdgeInsets.all(16),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF1ABC9C).withOpacity(0.15),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '$_completedCount / 5 Görev Tamamlandı',
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF1ABC9C),
                            ),
                          ),
                          if (_streakCount > 0)
                            Text(
                              '🔥 $_streakCount günlük seri!',
                              style: const TextStyle(
                                fontSize: 13,
                                color: Color(0xFFE67E22),
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                        ],
                      ),
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: _allDone
                              ? const Color(0xFF1ABC9C)
                              : const Color(0xFF1ABC9C).withOpacity(0.12),
                          shape: BoxShape.circle,
                        ),
                        child: Center(
                          child: Text(
                            _allDone ? '🌟' : '$_completedCount',
                            style: TextStyle(
                              fontSize: _allDone ? 22 : 18,
                              fontWeight: FontWeight.bold,
                              color: _allDone
                                  ? Colors.white
                                  : const Color(0xFF1ABC9C),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: LinearProgressIndicator(
                      value: _completedCount / 5,
                      backgroundColor: const Color(0xFFE8F8F5),
                      valueColor: const AlwaysStoppedAnimation<Color>(
                          Color(0xFF1ABC9C)),
                      minHeight: 10,
                    ),
                  ),
                ],
              ),
            ),

            // Tasks list
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                children: [
                  // Task 1 - Fatiha
                  _TaskCard(
                    emoji: '📖',
                    title: "Bugün Fatiha'yı oku",
                    isDone: _task1Done,
                    color: const Color(0xFF9B59B6),
                    onTap: _task1Done
                        ? null
                        : () => _showFatihaDialog(),
                    subtitle: _task1Done ? 'Tamamlandı ✅' : 'Dokunarak oku',
                  ),

                  // Task 2 - Besmele counter
                  _BesmeleTaskCard(
                    counter: _task2Counter,
                    isDone: _task2Done,
                    onTap: _task2Done
                        ? null
                        : () {
                            setState(() {
                              _task2Counter++;
                              if (_task2Counter >= 3) {
                                _task2Counter = 3;
                                _task2Done = true;
                              }
                            });
                            _saveTasks();
                            if (_task2Done) _checkAllDone();
                          },
                  ),

                  // Task 3 - Elif-Ba (navigate)
                  _TaskCard(
                    emoji: 'الـ',
                    emojiIsArabic: true,
                    title: "Elif-Ba'dan 5 harf öğren",
                    isDone: _task3Done,
                    color: const Color(0xFF3498DB),
                    onTap: () async {
                      await Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => const ElifbaScreen()),
                      );
                      if (!_task3Done) {
                        setState(() => _task3Done = true);
                        _saveTasks();
                        _checkAllDone();
                      }
                    },
                    subtitle: _task3Done
                        ? 'Tamamlandı ✅'
                        : 'Elif-Ba ekranına git',
                  ),

                  // Task 4 - Help parent
                  _TaskCard(
                    emoji: '❤️',
                    title: 'Anne veya babana yardım et',
                    isDone: _task4Done,
                    color: const Color(0xFFE74C3C),
                    onTap: _task4Done
                        ? null
                        : () {
                            setState(() => _task4Done = true);
                            _saveTasks();
                            _checkAllDone();
                          },
                    subtitle: _task4Done
                        ? 'Tamamlandı ✅'
                        : 'Yardım ettim ✅ dokunarak işaretle',
                  ),

                  // Task 5 - Good deed
                  _TaskCard(
                    emoji: '⭐',
                    title: 'Bir iyilik yap',
                    isDone: _task5Done,
                    color: const Color(0xFFF39C12),
                    onTap: _task5Done ? null : _showTask5Dialog,
                    subtitle: _task5Done
                        ? (_task5Note.isNotEmpty
                            ? 'Yaptığın iyilik: $_task5Note ✅'
                            : 'Tamamlandı ✅')
                        : 'Ne iyilik yaptın?',
                  ),

                  const SizedBox(height: 20),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TaskCard extends StatelessWidget {
  final String emoji;
  final String title;
  final bool isDone;
  final Color color;
  final VoidCallback? onTap;
  final String subtitle;
  final bool emojiIsArabic;

  const _TaskCard({
    required this.emoji,
    required this.title,
    required this.isDone,
    required this.color,
    required this.onTap,
    required this.subtitle,
    this.emojiIsArabic = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: isDone ? color.withOpacity(0.08) : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isDone ? color.withOpacity(0.4) : Colors.grey.shade200,
            width: isDone ? 2 : 1,
          ),
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.1),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          child: Row(
            children: [
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Center(
                  child: Text(
                    emoji,
                    style: TextStyle(
                      fontSize: emojiIsArabic ? 22 : 26,
                      fontFamily: emojiIsArabic ? 'Noto Naskh Arabic' : null,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: isDone
                            ? const Color(0xFF7F8C8D)
                            : const Color(0xFF2C3E50),
                        decoration: isDone ? TextDecoration.lineThrough : null,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 12,
                        color: isDone ? color : const Color(0xFF95A5A6),
                        fontWeight:
                            isDone ? FontWeight.w600 : FontWeight.normal,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Icon(
                isDone ? Icons.check_circle : Icons.circle_outlined,
                color: isDone ? color : Colors.grey.shade300,
                size: 28,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BesmeleTaskCard extends StatelessWidget {
  final int counter;
  final bool isDone;
  final VoidCallback? onTap;

  const _BesmeleTaskCard({
    required this.counter,
    required this.isDone,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    const color = Color(0xFF1ABC9C);
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: isDone ? color.withOpacity(0.08) : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isDone ? color.withOpacity(0.4) : Colors.grey.shade200,
            width: isDone ? 2 : 1,
          ),
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.1),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          child: Row(
            children: [
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Center(
                  child: Text(
                    '🤲',
                    style: TextStyle(fontSize: 26),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '3 kere Besmele de',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: isDone
                            ? const Color(0xFF7F8C8D)
                            : const Color(0xFF2C3E50),
                        decoration:
                            isDone ? TextDecoration.lineThrough : null,
                      ),
                    ),
                    const SizedBox(height: 3),
                    isDone
                        ? const Text(
                            'Tamamlandı ✅',
                            style: TextStyle(
                              fontSize: 12,
                              color: color,
                              fontWeight: FontWeight.w600,
                            ),
                          )
                        : Row(
                            children: List.generate(3, (i) {
                              return Padding(
                                padding: const EdgeInsets.only(right: 4),
                                child: Container(
                                  width: 28,
                                  height: 28,
                                  decoration: BoxDecoration(
                                    color: i < counter
                                        ? color
                                        : color.withOpacity(0.15),
                                    shape: BoxShape.circle,
                                  ),
                                  child: Center(
                                    child: Text(
                                      '${i + 1}',
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                        color: i < counter
                                            ? Colors.white
                                            : color,
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            }),
                          ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Icon(
                isDone ? Icons.check_circle : Icons.touch_app,
                color: isDone ? color : Colors.grey.shade400,
                size: 28,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
