// ignore_for_file: deprecated_member_use, prefer_interpolation_to_compose_strings

import 'dart:math';

import 'package:flutter/material.dart';

import 'data/question_bank.dart';
import 'models/question.dart';
import 'quiz_logic.dart';
import 'services/progress_store.dart';

void main() {
  runApp(const MyIQApp());
}

class MyIQApp extends StatelessWidget {
  const MyIQApp({super.key});

  @override
  Widget build(BuildContext context) {
    const seed = Color(0xFF5B63E8);
    return MaterialApp(
      title: 'MYIQ',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: seed,
          brightness: Brightness.light,
          surface: const Color(0xFFFFFFFF),
        ),
        scaffoldBackgroundColor: const Color(0xFFF6F7FB),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFFF6F7FB),
          foregroundColor: Color(0xFF171A25),
          elevation: 0,
          centerTitle: false,
        ),
        navigationBarTheme: NavigationBarThemeData(
          backgroundColor: Colors.white,
          indicatorColor: seed.withValues(alpha: 0.12),
          labelTextStyle: WidgetStateProperty.resolveWith((states) {
            return TextStyle(
              fontSize: 11,
              fontWeight: states.contains(WidgetState.selected)
                  ? FontWeight.w700
                  : FontWeight.w500,
            );
          }),
        ),
      ),
      home: const AppShell(),
    );
  }
}

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _selectedTab = 0;
  bool _loading = true;
  List<TestRecord> _records = [];

  @override
  void initState() {
    super.initState();
    _loadProgress();
  }

  Future<void> _loadProgress() async {
    final records = await ProgressStore.load();
    if (!mounted) return;
    setState(() {
      _records = records;
      _loading = false;
    });
  }

  Future<void> _startSession({String? category}) async {
    final pool = questionBank
        .where((question) => category == null || question.category == category)
        .toList()
      ..shuffle(Random());

    final questions = pool.take(category == null ? 10 : pool.length).toList();
    if (questions.isEmpty) return;

    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => QuizScreen(
          title: category == null ? 'Quick practice' : category + ' practice',
          category: category ?? 'Mixed',
          questions: questions,
        ),
      ),
    );
    await _loadProgress();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : IndexedStack(
                index: _selectedTab,
                children: [
                  DashboardPage(
                    records: _records,
                    onQuickStart: () => _startSession(),
                    onCategoryStart: (category) =>
                        _startSession(category: category),
                  ),
                  ProgressPage(records: _records),
                ],
              ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedTab,
        onDestinationSelected: (index) {
          setState(() => _selectedTab = index);
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.grid_view_rounded),
            selectedIcon: Icon(Icons.grid_view_rounded),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.insights_rounded),
            selectedIcon: Icon(Icons.insights_rounded),
            label: 'Progress',
          ),
        ],
      ),
    );
  }
}

class DashboardPage extends StatelessWidget {
  const DashboardPage({
    required this.records,
    required this.onQuickStart,
    required this.onCategoryStart,
    super.key,
  });

  final List<TestRecord> records;
  final VoidCallback onQuickStart;
  final ValueChanged<String> onCategoryStart;

  @override
  Widget build(BuildContext context) {
    final best = records.isEmpty
        ? 0
        : records.map((record) => record.percentage).reduce((a, b) => a > b ? a : b);
    final color = Theme.of(context).colorScheme.primary;

    return ListView(
      padding: const EdgeInsets.fromLTRB(22, 18, 22, 28),
      children: [
        Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(Icons.bubble_chart_rounded, color: color, size: 25),
            ),
            const SizedBox(width: 11),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'MYIQ',
                    style: TextStyle(
                      fontSize: 18,
                      letterSpacing: 1.2,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  Text(
                    'Reasoning practice',
                    style: TextStyle(fontSize: 12, color: Color(0xFF777D8D)),
                  ),
                ],
              ),
            ),
            IconButton(
              tooltip: 'About MYIQ',
              onPressed: () => _showAbout(context),
              icon: const Icon(Icons.info_outline_rounded),
            ),
          ],
        ),
        const SizedBox(height: 25),
        Container(
          padding: const EdgeInsets.all(23),
          decoration: BoxDecoration(
            color: const Color(0xFF20243A),
            borderRadius: BorderRadius.circular(27),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF20243A).withValues(alpha: 0.12),
                blurRadius: 22,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(50),
                ),
                child: const Text(
                  'THINK · PRACTISE · IMPROVE',
                  style: TextStyle(
                    color: Color(0xFFD7DAF7),
                    fontSize: 9,
                    letterSpacing: 1.1,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(height: 18),
              const Text(
                'Make room for\nbetter thinking.',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 29,
                  height: 1.08,
                  letterSpacing: -0.8,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 11),
              const Text(
                'A few thoughtful questions can make a good daily habit.',
                style: TextStyle(
                  color: Color(0xFFB9BED2),
                  fontSize: 13,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 22),
              Row(
                children: [
                  const Icon(
                    Icons.bolt_rounded,
                    color: Color(0xFFFFD166),
                    size: 16,
                  ),
                  const SizedBox(width: 5),
                  const Text(
                    '10 questions  ·  about 5 minutes',
                    style: TextStyle(
                      color: Color(0xFFE0E3F0),
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const Spacer(),
                  FilledButton(
                    onPressed: onQuickStart,
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xFF858BFF),
                      foregroundColor: const Color(0xFF11152C),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 13,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Start',
                          style: TextStyle(fontWeight: FontWeight.w800),
                        ),
                        SizedBox(width: 5),
                        Icon(Icons.arrow_forward_rounded, size: 16),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 23),
        Row(
          children: [
            Expanded(
              child: _SummaryCard(
                icon: Icons.check_circle_outline_rounded,
                label: 'Sessions',
                value: records.length.toString(),
              ),
            ),
            const SizedBox(width: 11),
            Expanded(
              child: _SummaryCard(
                icon: Icons.emoji_events_outlined,
                label: 'Best score',
                value: records.isEmpty
                    ? '—'
                    : (best * 100).round().toString() + '%',
              ),
            ),
          ],
        ),
        const SizedBox(height: 28),
        Row(
          children: [
            const Expanded(
              child: Text(
                'Choose a focus',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.3,
                ),
              ),
            ),
            Text(
              '6 questions each',
              style: TextStyle(
                color: Colors.blueGrey.shade500,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        const SizedBox(height: 13),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 11,
          crossAxisSpacing: 11,
          childAspectRatio: 1.48,
          children: [
            _CategoryTile(
              title: 'Patterns',
              subtitle: 'Sequences & shapes',
              icon: Icons.timeline_rounded,
              tint: const Color(0xFFEEF0FF),
              iconColor: const Color(0xFF555FD4),
              onTap: () => onCategoryStart('Patterns'),
            ),
            _CategoryTile(
              title: 'Numbers',
              subtitle: 'Math & quantity',
              icon: Icons.calculate_outlined,
              tint: const Color(0xFFE9F7F2),
              iconColor: const Color(0xFF27856B),
              onTap: () => onCategoryStart('Numbers'),
            ),
            _CategoryTile(
              title: 'Logic',
              subtitle: 'Deduction & ideas',
              icon: Icons.psychology_alt_outlined,
              tint: const Color(0xFFFFF3E7),
              iconColor: const Color(0xFFB86C25),
              onTap: () => onCategoryStart('Logic'),
            ),
            _CategoryTile(
              title: 'Words',
              subtitle: 'Language & meaning',
              icon: Icons.menu_book_rounded,
              tint: const Color(0xFFF5EDFC),
              iconColor: const Color(0xFF8754B1),
              onTap: () => onCategoryStart('Words'),
            ),
            _CategoryTile(
              title: 'Attention',
              subtitle: 'Details & focus',
              icon: Icons.center_focus_strong_rounded,
              tint: const Color(0xFFEAF3FC),
              iconColor: const Color(0xFF3B78B5),
              onTap: () => onCategoryStart('Attention'),
            ),
          ],
        ),
        const SizedBox(height: 18),
        Container(
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            color: Colors.white,
            border: Border.all(color: const Color(0xFFE9EAF0)),
            borderRadius: BorderRadius.circular(18),
          ),
          child: const Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Icons.lock_outline_rounded,
                size: 18,
                color: Color(0xFF697184),
              ),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Private by design. Your practice history stays on this device. MYIQ is for learning, not clinical IQ measurement.',
                  style: TextStyle(
                    color: Color(0xFF697184),
                    fontSize: 11,
                    height: 1.45,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  static void _showAbout(BuildContext context) {
    showAboutDialog(
      context: context,
      applicationName: 'MYIQ',
      applicationVersion: '1.0.0',
      applicationLegalese: 'A private, offline-first reasoning practice app.',
      children: const [
        SizedBox(height: 10),
        Text(
          'Session scores reflect only the questions answered in this app. They are not clinical IQ scores or a diagnosis.',
        ),
      ],
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 15),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: const Color(0xFFE9EAF0)),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          Icon(icon, size: 19, color: const Color(0xFF777F96)),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                    letterSpacing: -0.5,
                  ),
                ),
                Text(
                  label,
                  style: const TextStyle(
                    color: Color(0xFF858B9B),
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CategoryTile extends StatelessWidget {
  const _CategoryTile({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.tint,
    required this.iconColor,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final Color tint;
  final Color iconColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.all(13),
          decoration: BoxDecoration(
            border: Border.all(color: const Color(0xFFE9EAF0)),
            borderRadius: BorderRadius.circular(18),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                height: 34,
                width: 34,
                decoration: BoxDecoration(
                  color: tint,
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Icon(icon, color: iconColor, size: 19),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      color: Color(0xFF858B9B),
                      fontSize: 10,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class ProgressPage extends StatelessWidget {
  const ProgressPage({required this.records, super.key});

  final List<TestRecord> records;

  @override
  Widget build(BuildContext context) {
    final best = records.isEmpty
        ? 0
        : records.map((record) => record.percentage).reduce((a, b) => a > b ? a : b);
    final average = records.isEmpty
        ? 0
        : records.map((record) => record.percentage).reduce((a, b) => a + b) /
            records.length;

    return ListView(
      padding: const EdgeInsets.fromLTRB(22, 24, 22, 30),
      children: [
        const Text(
          'Your progress',
          style: TextStyle(
            fontSize: 27,
            fontWeight: FontWeight.w900,
            letterSpacing: -0.8,
          ),
        ),
        const SizedBox(height: 6),
        const Text(
          'A record of your practice sessions.',
          style: TextStyle(color: Color(0xFF7C8291), fontSize: 13),
        ),
        const SizedBox(height: 22),
        Row(
          children: [
            Expanded(
              child: _ProgressMetric(
                label: 'Sessions',
                value: records.length.toString(),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _ProgressMetric(
                label: 'Best',
                value: records.isEmpty
                    ? '—'
                    : (best * 100).round().toString() + '%',
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _ProgressMetric(
                label: 'Average',
                value: records.isEmpty
                    ? '—'
                    : (average * 100).round().toString() + '%',
              ),
            ),
          ],
        ),
        const SizedBox(height: 28),
        const Text(
          'Recent sessions',
          style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 12),
        if (records.isEmpty)
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border.all(color: const Color(0xFFE9EAF0)),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Column(
              children: [
                Icon(
                  Icons.auto_graph_rounded,
                  size: 32,
                  color: Color(0xFF8A90A0),
                ),
                SizedBox(height: 10),
                Text(
                  'Your progress starts here',
                  style: TextStyle(fontWeight: FontWeight.w800),
                ),
                SizedBox(height: 5),
                Text(
                  'Complete a practice session to see your results.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Color(0xFF858B9B),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          )
        else
          ...records.map((record) => _HistoryTile(record: record)),
        const SizedBox(height: 17),
        const Text(
          'Scores show how you performed in these practice sessions. They are not standardized IQ measurements.',
          style: TextStyle(
            color: Color(0xFF858B9B),
            fontSize: 11,
            height: 1.5,
          ),
        ),
      ],
    );
  }
}

class _ProgressMetric extends StatelessWidget {
  const _ProgressMetric({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 15, 12, 15),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: const Color(0xFFE9EAF0)),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 3),
          Text(
            label,
            style: const TextStyle(
              color: Color(0xFF858B9B),
              fontSize: 10,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _HistoryTile extends StatelessWidget {
  const _HistoryTile({required this.record});

  final TestRecord record;

  @override
  Widget build(BuildContext context) {
    final pct = (record.percentage * 100).round();
    return Container(
      margin: const EdgeInsets.only(bottom: 9),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: const Color(0xFFE9EAF0)),
        borderRadius: BorderRadius.circular(17),
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: const Color(0xFFEEF0FF),
              borderRadius: BorderRadius.circular(13),
            ),
            child: const Icon(
              Icons.quiz_outlined,
              color: Color(0xFF555FD4),
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  record.title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  record.category + '  ·  ' + _formatDate(record.completedAt),
                  style: const TextStyle(
                    color: Color(0xFF858B9B),
                    fontSize: 10,
                  ),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                record.score.toString() + '/' + record.total.toString(),
                style: const TextStyle(
                  fontWeight: FontWeight.w900,
                  fontSize: 15,
                ),
              ),
              Text(
                pct.toString() + '%',
                style: const TextStyle(
                  color: Color(0xFF858B9B),
                  fontSize: 10,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class QuizScreen extends StatefulWidget {
  const QuizScreen({
    required this.title,
    required this.category,
    required this.questions,
    super.key,
  });

  final String title;
  final String category;
  final List<Question> questions;

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  late final List<int?> _answers;
  final Stopwatch _stopwatch = Stopwatch()..start();
  int _index = 0;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _answers = List<int?>.filled(widget.questions.length, null);
  }

  Future<void> _finish() async {
    if (_saving) return;
    setState(() => _saving = true);
    _stopwatch.stop();

    final record = TestRecord(
      completedAt: DateTime.now(),
      title: widget.title,
      category: widget.category,
      score: calculateScore(widget.questions, _answers),
      total: widget.questions.length,
      durationSeconds: max(1, _stopwatch.elapsed.inSeconds),
    );
    await ProgressStore.save(record);

    if (!mounted) return;
    Navigator.of(context).pushReplacement<void, void>(
      MaterialPageRoute<void>(
        builder: (_) => ResultScreen(
          record: record,
          questions: widget.questions,
          answers: List<int?>.from(_answers),
        ),
      ),
    );
  }

  void _next() {
    if (_index == widget.questions.length - 1) {
      _finish();
    } else {
      setState(() => _index++);
    }
  }

  @override
  Widget build(BuildContext context) {
    final question = widget.questions[_index];
    final selected = _answers[_index];
    final progress = (_index + 1) / widget.questions.length;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.title,
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
        ),
        leading: IconButton(
          tooltip: 'Exit test',
          icon: const Icon(Icons.close_rounded),
          onPressed: () => _confirmExit(context),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 5, 22, 0),
              child: Column(
                children: [
                  Row(
                    children: [
                      Text(
                        'QUESTION ' + (_index + 1).toString(),
                        style: const TextStyle(
                          color: Color(0xFF777F91),
                          fontSize: 10,
                          letterSpacing: 1,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const Spacer(),
                      Text(
                        (_index + 1).toString() + ' / ' +
                            widget.questions.length.toString(),
                        style: const TextStyle(
                          color: Color(0xFF777F91),
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 9),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: LinearProgressIndicator(
                      value: progress,
                      minHeight: 6,
                      backgroundColor: const Color(0xFFE7E9F0),
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(22, 30, 22, 18),
                children: [
                  Text(
                    question.category.toUpperCase(),
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.primary,
                      fontSize: 10,
                      letterSpacing: 1.2,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    question.prompt,
                    style: const TextStyle(
                      fontSize: 24,
                      height: 1.28,
                      letterSpacing: -0.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 25),
                  ...List.generate(question.options.length, (optionIndex) {
                    return _AnswerTile(
                      index: optionIndex,
                      label: question.options[optionIndex],
                      selected: selected == optionIndex,
                      onTap: () {
                        setState(() => _answers[_index] = optionIndex);
                      },
                    );
                  }),
                  const SizedBox(height: 8),
                  if (selected == null)
                    const Text(
                      'Choose an answer, or skip and return to the next question.',
                      style: TextStyle(
                        color: Color(0xFF858B9B),
                        fontSize: 11,
                      ),
                    ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.fromLTRB(22, 14, 22, 20),
              decoration: const BoxDecoration(
                color: Colors.white,
                border: Border(
                  top: BorderSide(color: Color(0xFFE9EAF0)),
                ),
              ),
              child: Row(
                children: [
                  TextButton(
                    onPressed: _saving
                        ? null
                        : () {
                            if (_index == widget.questions.length - 1) {
                              _finish();
                            } else {
                              setState(() => _index++);
                            }
                          },
                    child: const Text('Skip'),
                  ),
                  const Spacer(),
                  FilledButton(
                    onPressed: _saving ? null : _next,
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(145, 49),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                    ),
                    child: _saving
                        ? const SizedBox(
                            height: 18,
                            width: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                _index == widget.questions.length - 1
                                    ? 'See result'
                                    : 'Continue',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(width: 7),
                              const Icon(Icons.arrow_forward_rounded, size: 17),
                            ],
                          ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmExit(BuildContext context) async {
    final shouldExit = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Leave this session?'),
        content: const Text('Your answers in this unfinished session will not be saved.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Keep going'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Leave'),
          ),
        ],
      ),
    );
    if (!context.mounted) return;
    if (shouldExit == true) {
      Navigator.of(context).pop();
    }
  }
}

class _AnswerTile extends StatelessWidget {
  const _AnswerTile({
    required this.index,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final int index;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: selected ? primary.withValues(alpha: 0.08) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 15),
            decoration: BoxDecoration(
              border: Border.all(
                color: selected ? primary : const Color(0xFFE5E7EE),
                width: selected ? 1.6 : 1,
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                Container(
                  height: 29,
                  width: 29,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: selected ? primary : const Color(0xFFF0F1F5),
                    borderRadius: BorderRadius.circular(9),
                  ),
                  child: Text(
                    String.fromCharCode(65 + index),
                    style: TextStyle(
                      color: selected ? Colors.white : const Color(0xFF73798A),
                      fontSize: 11,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    label,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                if (selected)
                  Icon(Icons.check_circle_rounded, color: primary, size: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class ResultScreen extends StatelessWidget {
  const ResultScreen({
    required this.record,
    required this.questions,
    required this.answers,
    super.key,
  });

  final TestRecord record;
  final List<Question> questions;
  final List<int?> answers;

  @override
  Widget build(BuildContext context) {
    final percentage = record.percentage;
    final label = percentage >= 0.8
        ? 'Strong session'
        : percentage >= 0.5
            ? 'Good effort'
            : 'Keep practising';
    final message = percentage >= 0.8
        ? 'You answered many of these questions correctly. Keep exploring new types of reasoning.'
        : percentage >= 0.5
            ? 'You are building familiarity. Review the explanations and try again another day.'
            : 'Every session is a chance to learn. Take a look at the explanations and practise one category at a time.';

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const Text(
          'Session complete',
          style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(22, 22, 22, 28),
          children: [
            Container(
              padding: const EdgeInsets.all(23),
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border.all(color: const Color(0xFFE9EAF0)),
                borderRadius: BorderRadius.circular(24),
              ),
              child: Column(
                children: [
                  SizedBox(
                    height: 142,
                    width: 142,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        CircularProgressIndicator(
                          value: percentage,
                          strokeWidth: 10,
                          strokeCap: StrokeCap.round,
                          backgroundColor: const Color(0xFFE9EAF0),
                          color: Theme.of(context).colorScheme.primary,
                        ),
                        Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              record.score.toString() +
                                  '/' +
                                  record.total.toString(),
                              style: const TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.w900,
                                letterSpacing: -1,
                              ),
                            ),
                            const Text(
                              'correct',
                              style: TextStyle(
                                color: Color(0xFF858B9B),
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 19),
                  Text(
                    label,
                    style: const TextStyle(
                      fontSize: 21,
                      fontWeight: FontWeight.w900,
                      letterSpacing: -0.4,
                    ),
                  ),
                  const SizedBox(height: 7),
                  Text(
                    message,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Color(0xFF777F91),
                      fontSize: 12,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    alignment: WrapAlignment.center,
                    children: [
                      _ResultChip(
                        icon: Icons.timer_outlined,
                        text: _formatDuration(record.durationSeconds),
                      ),
                      _ResultChip(
                        icon: Icons.category_outlined,
                        text: record.category,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 15),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFEEF0FF),
                borderRadius: BorderRadius.circular(17),
              ),
              child: const Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.info_outline_rounded, color: Color(0xFF555FD4)),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'This is a practice-session score, not an IQ score. A standardized IQ assessment requires a validated test administered under controlled conditions.',
                      style: TextStyle(
                        color: Color(0xFF434A83),
                        fontSize: 11,
                        height: 1.5,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),
            OutlinedButton.icon(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => ReviewScreen(
                      questions: questions,
                      answers: answers,
                    ),
                  ),
                );
              },
              icon: const Icon(Icons.fact_check_outlined),
              label: const Text('Review answers'),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(50),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
            ),
            const SizedBox(height: 10),
            FilledButton(
              onPressed: () =>
                  Navigator.of(context).popUntil((route) => route.isFirst),
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(52),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
              child: const Text(
                'Back to home',
                style: TextStyle(fontWeight: FontWeight.w800),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ResultChip extends StatelessWidget {
  const _ResultChip({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFFF2F3F7),
        borderRadius: BorderRadius.circular(30),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: const Color(0xFF687084)),
          const SizedBox(width: 5),
          Text(
            text,
            style: const TextStyle(
              color: Color(0xFF687084),
              fontSize: 10,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class ReviewScreen extends StatelessWidget {
  const ReviewScreen({
    required this.questions,
    required this.answers,
    super.key,
  });

  final List<Question> questions;
  final List<int?> answers;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Answer review',
          style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
        ),
      ),
      body: ListView.separated(
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 28),
        itemCount: questions.length,
        separatorBuilder: (_, __) => const SizedBox(height: 10),
        itemBuilder: (context, index) {
          final question = questions[index];
          final answer = answers.length > index ? answers[index] : null;
          final isCorrect = answer == question.answerIndex;
          return Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border.all(color: const Color(0xFFE9EAF0)),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      'QUESTION ' + (index + 1).toString(),
                      style: const TextStyle(
                        color: Color(0xFF858B9B),
                        fontSize: 9,
                        letterSpacing: 1,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const Spacer(),
                    Icon(
                      isCorrect
                          ? Icons.check_circle_rounded
                          : Icons.info_rounded,
                      size: 16,
                      color: isCorrect
                          ? const Color(0xFF27856B)
                          : const Color(0xFFB86C25),
                    ),
                    const SizedBox(width: 5),
                    Text(
                      isCorrect
                          ? 'Correct'
                          : answer == null
                              ? 'Skipped'
                              : 'Not quite',
                      style: TextStyle(
                        color: isCorrect
                            ? const Color(0xFF27856B)
                            : const Color(0xFFB86C25),
                        fontWeight: FontWeight.w800,
                        fontSize: 10,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 9),
                Text(
                  question.prompt,
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 14,
                    height: 1.35,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  'Your answer: ' +
                      (answer == null ? 'Skipped' : question.options[answer]),
                  style: const TextStyle(
                    color: Color(0xFF777F91),
                    fontSize: 11,
                  ),
                ),
                if (!isCorrect) ...[
                  const SizedBox(height: 4),
                  Text(
                    'Correct answer: ' + question.options[question.answerIndex],
                    style: const TextStyle(
                      color: Color(0xFF27856B),
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
                const SizedBox(height: 10),
                Text(
                  question.explanation,
                  style: const TextStyle(
                    color: Color(0xFF687084),
                    fontSize: 11,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

String _formatDate(DateTime date) {
  final day = date.day.toString().padLeft(2, '0');
  final month = date.month.toString().padLeft(2, '0');
  return day + '/' + month + '/' + date.year.toString();
}

String _formatDuration(int seconds) {
  final minutes = seconds ~/ 60;
  final remainder = seconds % 60;
  return minutes.toString() + 'm ' + remainder.toString() + 's';
}
