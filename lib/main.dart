import 'package:flutter/material.dart';

void main() {
  runApp(const TutorApp());
}

class TutorApp extends StatelessWidget {
  const TutorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Репетитор 3D',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        colorSchemeSeed: Colors.indigoAccent,
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFF0E1015),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF0E1015),
          elevation: 0,
        ),
        navigationBarTheme: const NavigationBarThemeData(
          backgroundColor: Color(0xFF161922),
        ),
      ),
      home: const MainScreen(),
    );
  }
}

class HomeworkItem {
  String id;
  String date;
  String text;
  bool isDone;

  HomeworkItem({
    required this.id,
    required this.date,
    required this.text,
    this.isDone = false,
  });
}

class LessonLog {
  String id;
  String date;
  int month;
  int year;
  double price;
  bool isPaid;

  LessonLog({
    required this.id,
    required this.date,
    required this.month,
    required this.year,
    required this.price,
    this.isPaid = false,
  });
}

class Student {
  String id;
  String name;
  String grade;
  int weekday;
  String timeRange;
  double lessonPrice;
  List<HomeworkItem> homeworks;
  List<LessonLog> lessonLogs;

  Student({
    required this.id,
    required this.name,
    required this.grade,
    required this.weekday,
    required this.timeRange,
    this.lessonPrice = 15.0,
    List<HomeworkItem>? homeworks,
    List<LessonLog>? lessonLogs,
  }) : homeworks = homeworks ?? [],
       lessonLogs = lessonLogs ?? [];
}

class Card3D extends StatelessWidget {
  final Widget child;
  final bool isHighlighted;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;

  const Card3D({
    super.key,
    required this.child,
    this.isHighlighted = false,
    this.onTap,
    this.padding = const EdgeInsets.all(0),
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: padding,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: isHighlighted
                ? [const Color(0xFF282E44), const Color(0xFF1A1E2E)]
                : [const Color(0xFF212430), const Color(0xFF161821)],
          ),
          border: Border.all(
            color: isHighlighted
                ? Colors.indigoAccent.withValues(alpha: 0.55)
                : Colors.white.withValues(alpha: 0.12),
            width: 1.2,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.6),
              offset: const Offset(0, 8),
              blurRadius: 14,
            ),
            if (isHighlighted)
              BoxShadow(
                color: Colors.indigoAccent.withValues(alpha: 0.18),
                offset: const Offset(0, 4),
                blurRadius: 16,
              ),
          ],
        ),
        child: child,
      ),
    );
  }
}

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _selectedIndex = 0;
  int _selectedMonth = DateTime.now().month;
  int _selectedYear = DateTime.now().year;

  final List<String> _weekdays = [
    'Понедельник',
    'Вторник',
    'Среда',
    'Четверг',
    'Пятница',
    'Суббота',
    'Воскресенье',
  ];

  final List<String> _months = [
    'Январь',
    'Февраль',
    'Март',
    'Апрель',
    'Май',
    'Июнь',
    'Июль',
    'Август',
    'Сентябрь',
    'Октябрь',
    'Ноябрь',
    'Декабрь',
  ];

  final List<Student> _students = [];

  void _changeMonth(int delta) {
    setState(() {
      _selectedMonth += delta;
      if (_selectedMonth > 12) {
        _selectedMonth = 1;
        _selectedYear++;
      } else if (_selectedMonth < 1) {
        _selectedMonth = 12;
        _selectedYear--;
      }
    });
  }

  void _addStudentDialog() {
    final nameCtrl = TextEditingController();
    final gradeCtrl = TextEditingController();
    final timeCtrl = TextEditingController(text: '17:00 - 18:00');
    final priceCtrl = TextEditingController(text: '15');
    int selectedDay = DateTime.now().weekday;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          backgroundColor: const Color(0xFF1C1F2B),
          title: const Text('Новый ученик'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(labelText: 'Имя ученика'),
                ),
                TextField(
                  controller: gradeCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Класс (например, 9 класс)',
                  ),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<int>(
                  initialValue: selectedDay,
                  dropdownColor: const Color(0xFF252938),
                  decoration: const InputDecoration(labelText: 'День недели'),
                  items: List.generate(
                    7,
                    (i) => DropdownMenuItem(
                      value: i + 1,
                      child: Text(_weekdays[i]),
                    ),
                  ),
                  onChanged: (val) => setDialogState(() => selectedDay = val!),
                ),
                TextField(
                  controller: timeCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Время (17:00 - 18:00)',
                  ),
                ),
                TextField(
                  controller: priceCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Цена за 60 мин (BYN)',
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Отмена'),
            ),
            FilledButton(
              onPressed: () {
                if (nameCtrl.text.trim().isEmpty) return;
                setState(() {
                  _students.add(
                    Student(
                      id: DateTime.now().millisecondsSinceEpoch.toString(),
                      name: nameCtrl.text.trim(),
                      grade: gradeCtrl.text.trim(),
                      weekday: selectedDay,
                      timeRange: timeCtrl.text.trim(),
                      lessonPrice: double.tryParse(priceCtrl.text) ?? 15.0,
                    ),
                  );
                });
                Navigator.pop(ctx);
              },
              child: const Text('Добавить'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          _selectedIndex == 0 ? 'Расписание' : 'Заработок (BYN)',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: _selectedIndex == 0 ? _buildScheduleTab() : _buildFinanceTab(),
      floatingActionButton: _selectedIndex == 0
          ? FloatingActionButton.extended(
              onPressed: _addStudentDialog,
              icon: const Icon(Icons.person_add),
              label: const Text('Ученик'),
            )
          : null,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (i) => setState(() => _selectedIndex = i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.calendar_month_outlined),
            selectedIcon: Icon(Icons.calendar_month),
            label: 'Расписание',
          ),
          NavigationDestination(
            icon: Icon(Icons.account_balance_wallet_outlined),
            selectedIcon: Icon(Icons.account_balance_wallet),
            label: 'Сумма',
          ),
        ],
      ),
    );
  }

  Widget _buildScheduleTab() {
    if (_students.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Card3D(
            padding: const EdgeInsets.all(28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      colors: [
                        Colors.indigoAccent.withValues(alpha: 0.3),
                        Colors.indigo.withValues(alpha: 0.1),
                      ],
                    ),
                  ),
                  child: const Icon(
                    Icons.school_rounded,
                    size: 48,
                    color: Colors.indigoAccent,
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Пока нет ни одного ученика',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Text(
                  'Нажми на кнопку «+ Ученик» внизу, чтобы собрать своё расписание.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.grey.shade400),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final today = DateTime.now().weekday;
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 80),
      itemCount: 7,
      itemBuilder: (context, index) {
        final dayNum = index + 1;
        final dayStudents = _students.where((s) => s.weekday == dayNum).toList()
          ..sort((a, b) => a.timeRange.compareTo(b.timeRange));

        if (dayStudents.isEmpty) return const SizedBox.shrink();

        final isToday = dayNum == today;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Row(
                children: [
                  Text(
                    _weekdays[index],
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: isToday
                          ? Colors.indigoAccent.shade100
                          : Colors.white,
                    ),
                  ),
                  if (isToday) ...[
                    const SizedBox(width: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Colors.indigoAccent, Color(0xFF3949AB)],
                        ),
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.indigoAccent.withValues(alpha: 0.4),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: const Text(
                        'Сегодня',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            ...dayStudents.map(
              (student) => Card3D(
                isHighlighted: isToday,
                onTap: () async {
                  await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => StudentDetailScreen(
                        student: student,
                        onSave: () => setState(() {}),
                        onDelete: () =>
                            setState(() => _students.remove(student)),
                      ),
                    ),
                  );
                },
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  leading: Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: isToday
                            ? [Colors.indigoAccent, const Color(0xFF283593)]
                            : [
                                const Color(0xFF2E3346),
                                const Color(0xFF1F2330),
                              ],
                      ),
                    ),
                    child: Center(
                      child: Text(
                        student.name.isNotEmpty
                            ? student.name[0].toUpperCase()
                            : '?',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                        ),
                      ),
                    ),
                  ),
                  title: Text(
                    student.grade.isEmpty
                        ? student.name
                        : '${student.name} • ${student.grade}',
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 16,
                    ),
                  ),
                  subtitle: Text(
                    student.timeRange,
                    style: TextStyle(color: Colors.grey.shade400, fontSize: 14),
                  ),
                  trailing: const Icon(Icons.chevron_right, color: Colors.grey),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildFinanceTab() {
    double monthEarned = 0;
    double monthUnpaid = 0;
    int paidCount = 0;
    int unpaidCount = 0;

    for (var s in _students) {
      for (var log in s.lessonLogs) {
        if (log.month == _selectedMonth && log.year == _selectedYear) {
          if (log.isPaid) {
            monthEarned += log.price;
            paidCount++;
          } else {
            monthUnpaid += log.price;
            unpaidCount++;
          }
        }
      }
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card3D(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                icon: const Icon(Icons.chevron_left),
                onPressed: () => _changeMonth(-1),
              ),
              Text(
                '${_months[_selectedMonth - 1]} $_selectedYear',
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                ),
              ),
              IconButton(
                icon: const Icon(Icons.chevron_right),
                onPressed: () => _changeMonth(1),
              ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF4C5CE8), Color(0xFF242E82)],
            ),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.35),
              width: 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF3949AB).withValues(alpha: 0.45),
                offset: const Offset(0, 12),
                blurRadius: 20,
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Заработано за ${_months[_selectedMonth - 1].toLowerCase()}',
                    style: const TextStyle(color: Colors.white70, fontSize: 15),
                  ),
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.payments_rounded,
                      color: Colors.white,
                      size: 22,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                '${monthEarned.toStringAsFixed(0)} BYN',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 38,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.22),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  'Оплачено: $paidCount  •  Ожидают оплаты: $unpaidCount (${monthUnpaid.toStringAsFixed(0)} BYN)',
                  style: const TextStyle(color: Colors.white, fontSize: 13),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 22),
        if (_students.isNotEmpty) ...[
          const Text(
            'По ученикам за этот месяц',
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
        ],
        ..._students.map((s) {
          final monthLogs = s.lessonLogs.where(
            (l) => l.month == _selectedMonth && l.year == _selectedYear,
          );
          final studentPaid = monthLogs
              .where((l) => l.isPaid)
              .fold<double>(0.0, (sum, l) => sum + l.price);
          final studentUnpaid = monthLogs.where((l) => !l.isPaid).length;

          return Card3D(
            child: ListTile(
              title: Text(s.grade.isEmpty ? s.name : '${s.name} (${s.grade})'),
              subtitle: Text(
                studentUnpaid > 0
                    ? 'Не оплачено уроков: $studentUnpaid'
                    : 'Долгов за месяц нет',
                style: TextStyle(
                  color: studentUnpaid > 0
                      ? Colors.orangeAccent
                      : Colors.greenAccent.shade400,
                ),
              ),
              trailing: Text(
                '${studentPaid.toStringAsFixed(0)} BYN',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ),
          );
        }),
      ],
    );
  }
}

class StudentDetailScreen extends StatefulWidget {
  final Student student;
  final VoidCallback onSave;
  final VoidCallback onDelete;

  const StudentDetailScreen({
    super.key,
    required this.student,
    required this.onSave,
    required this.onDelete,
  });

  @override
  State<StudentDetailScreen> createState() => _StudentDetailScreenState();
}

class _StudentDetailScreenState extends State<StudentDetailScreen> {
  String _todayFormatted() {
    final now = DateTime.now();
    final d = now.day.toString().padLeft(2, '0');
    final m = now.month.toString().padLeft(2, '0');
    return '$d.$m';
  }

  void _addHomework() {
    final dateCtrl = TextEditingController(text: _todayFormatted());
    final textCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1C1F2B),
        title: const Text('Новое ДЗ'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: dateCtrl,
              decoration: const InputDecoration(
                labelText: 'Дата (например, 23.12)',
              ),
            ),
            TextField(
              controller: textCtrl,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Задание',
                hintText: 'Например: упр. из скриншота 14-20',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Отмена'),
          ),
          FilledButton(
            onPressed: () {
              if (textCtrl.text.trim().isEmpty) return;
              setState(() {
                widget.student.homeworks.insert(
                  0,
                  HomeworkItem(
                    id: DateTime.now().millisecondsSinceEpoch.toString(),
                    date: dateCtrl.text.trim(),
                    text: textCtrl.text.trim(),
                  ),
                );
              });
              widget.onSave();
              Navigator.pop(ctx);
            },
            child: const Text('Сохранить'),
          ),
        ],
      ),
    );
  }

  void _addLessonLog() {
    final now = DateTime.now();
    setState(() {
      widget.student.lessonLogs.insert(
        0,
        LessonLog(
          id: now.millisecondsSinceEpoch.toString(),
          date: _todayFormatted(),
          month: now.month,
          year: now.year,
          price: widget.student.lessonPrice,
          isPaid: false,
        ),
      );
    });
    widget.onSave();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.student.grade.isEmpty
              ? widget.student.name
              : '${widget.student.name} • ${widget.student.grade}',
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
            onPressed: () {
              widget.onDelete();
              Navigator.pop(context);
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Занятия и оплата',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              FilledButton.tonalIcon(
                onPressed: _addLessonLog,
                icon: const Icon(Icons.add),
                label: Text(
                  'Урок (${widget.student.lessonPrice.toStringAsFixed(0)} BYN)',
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (widget.student.lessonLogs.isEmpty)
            Text(
              'Нажми «+ Урок» после проведения занятия, чтобы отметить оплату.',
              style: TextStyle(color: Colors.grey.shade500),
            ),
          ...widget.student.lessonLogs.map(
            (log) => Card3D(
              child: CheckboxListTile(
                value: log.isPaid,
                activeColor: Colors.greenAccent.shade400,
                checkColor: Colors.black,
                title: Text(
                  'Занятие от ${log.date} — ${log.price.toStringAsFixed(0)} BYN',
                ),
                subtitle: Text(
                  log.isPaid ? 'Оплачено' : 'Не оплачено (не идет в сумму)',
                  style: TextStyle(
                    color: log.isPaid
                        ? Colors.greenAccent.shade400
                        : Colors.orangeAccent,
                  ),
                ),
                onChanged: (val) {
                  setState(() => log.isPaid = val ?? false);
                  widget.onSave();
                },
              ),
            ),
          ),
          const Divider(height: 32, color: Colors.white12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Домашние задания',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              FilledButton.icon(
                onPressed: _addHomework,
                icon: const Icon(Icons.edit_note),
                label: const Text('Задать ДЗ'),
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (widget.student.homeworks.isEmpty)
            Text(
              'Пока нет записанных домашних заданий.',
              style: TextStyle(color: Colors.grey.shade500),
            ),
          ...widget.student.homeworks.map(
            (hw) => Card3D(
              child: CheckboxListTile(
                value: hw.isDone,
                activeColor: Colors.indigoAccent,
                title: Text(
                  '${hw.date} — ${hw.text}',
                  style: TextStyle(
                    decoration: hw.isDone ? TextDecoration.lineThrough : null,
                    color: hw.isDone ? Colors.grey.shade500 : Colors.white,
                  ),
                ),
                subtitle: Text(hw.isDone ? 'Выполнено' : 'Задано'),
                onChanged: (val) {
                  setState(() => hw.isDone = val ?? false);
                  widget.onSave();
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
