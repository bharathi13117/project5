import 'package:flutter/material.dart';

void main() => runApp(const QuizApp());

// ─────────────────────────────────────────────────────────────
// MODEL
// ─────────────────────────────────────────────────────────────

/// A single multiple-choice question.
class Question {
  const Question({
    required this.text,
    required this.options,
    required this.answerIndex,
  });

  final String text;
  final List<String> options;
  final int answerIndex;
}

// ─────────────────────────────────────────────────────────────
// DATA  (kept separate from UI so it is easy to edit or replace)
// ─────────────────────────────────────────────────────────────

const List<Question> questions = [
  Question(
    text: 'Which programming language does Flutter use?',
    options: ['Java', 'Dart', 'Swift', 'Go'],
    answerIndex: 1,
  ),
  Question(
    text: 'In Flutter, almost everything on screen is a...',
    options: ['Widget', 'Activity', 'Page', 'Script'],
    answerIndex: 0,
  ),
  Question(
    text: 'Which widget type can hold changing data (state)?',
    options: ['StatelessWidget', 'StatefulWidget', 'Container', 'Text'],
    answerIndex: 1,
  ),
  Question(
    text: 'Which method tells Flutter to rebuild a State\'s UI?',
    options: ['build()', 'setState()', 'initState()', 'dispose()'],
    answerIndex: 1,
  ),
  Question(
    text: 'Which widget arranges its children vertically?',
    options: ['Row', 'Column', 'Stack', 'Wrap'],
    answerIndex: 1,
  ),
  Question(
    text: 'Which widget places children on top of each other?',
    options: ['Stack', 'Column', 'ListView', 'Expanded'],
    answerIndex: 0,
  ),
  Question(
    text: 'Which file lists a Flutter project\'s dependencies?',
    options: ['main.dart', 'pubspec.yaml', 'build.gradle', 'README.md'],
    answerIndex: 1,
  ),
  Question(
    text: 'Which Dart keyword creates a compile-time constant?',
    options: ['var', 'final', 'const', 'static'],
    answerIndex: 2,
  ),
  Question(
    text: 'What does the type "int?" mean in Dart?',
    options: [
      'A nullable integer',
      'An optional method',
      'An integer constant',
      'A private integer',
    ],
    answerIndex: 0,
  ),
  Question(
    text: 'Which widget usually sits at the root of a Material app?',
    options: ['Scaffold', 'MaterialApp', 'AppBar', 'Container'],
    answerIndex: 1,
  ),
];

// ─────────────────────────────────────────────────────────────
// APP
// ─────────────────────────────────────────────────────────────

class QuizApp extends StatelessWidget {
  const QuizApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Quiz App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(useMaterial3: true, colorSchemeSeed: Colors.indigo),
      home: const QuizPage(),
    );
  }
}

// ─────────────────────────────────────────────────────────────
// STATE HOLDER  (index, score, selected option)
// ─────────────────────────────────────────────────────────────

class QuizPage extends StatefulWidget {
  const QuizPage({super.key});

  @override
  State<QuizPage> createState() => _QuizPageState();
}

class _QuizPageState extends State<QuizPage> {
  int _index = 0;
  int _score = 0;
  int? _selected; // null = not answered yet

  bool get _isFinished => _index >= questions.length;
  bool get _isAnswered => _selected != null;
  bool get _isLastQuestion => _index == questions.length - 1;

  void _choose(int optionIndex) {
    if (_isAnswered) return; // ignore taps after answering (no double scoring)
    setState(() {
      _selected = optionIndex;
      if (optionIndex == questions[_index].answerIndex) _score++;
    });
  }

  void _next() {
    setState(() {
      _index++;
      _selected = null;
    });
  }

  void _restart() {
    setState(() {
      _index = 0;
      _score = 0;
      _selected = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isFinished ? 'Results' : 'Quiz'),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                child: _isFinished
                    ? ResultView(
                        key: const ValueKey('results'),
                        score: _score,
                        total: questions.length,
                        onRestart: _restart,
                      )
                    : QuestionView(
                        key: ValueKey(_index),
                        questionNumber: _index + 1,
                        total: questions.length,
                        question: questions[_index],
                        selected: _selected,
                        isLast: _isLastQuestion,
                        onChoose: _choose,
                        onNext: _next,
                      ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────
// QUESTION SCREEN
// ─────────────────────────────────────────────────────────────

class QuestionView extends StatelessWidget {
  const QuestionView({
    super.key,
    required this.questionNumber,
    required this.total,
    required this.question,
    required this.selected,
    required this.isLast,
    required this.onChoose,
    required this.onNext,
  });

  final int questionNumber;
  final int total;
  final Question question;
  final int? selected;
  final bool isLast;
  final ValueChanged<int> onChoose;
  final VoidCallback onNext;

  OptionStatus _statusFor(int i) {
    if (selected == null) return OptionStatus.idle;
    if (i == question.answerIndex) return OptionStatus.correct;
    if (i == selected) return OptionStatus.wrong;
    return OptionStatus.disabled;
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final answered = selected != null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Progress
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Question $questionNumber of $total',
              style: textTheme.labelLarge,
            ),
          ],
        ),
        const SizedBox(height: 8),
        TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: questionNumber / total),
          duration: const Duration(milliseconds: 400),
          builder: (context, value, _) => ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(value: value, minHeight: 8),
          ),
        ),
        const SizedBox(height: 28),

        // Question text
        Text(question.text, style: textTheme.headlineSmall),
        const SizedBox(height: 24),

        // Options
        Expanded(
          child: ListView.separated(
            itemCount: question.options.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (context, i) => OptionTile(
              label: question.options[i],
              status: _statusFor(i),
              onTap: () => onChoose(i),
            ),
          ),
        ),

        // Feedback + Next button
        AnimatedSize(
          duration: const Duration(milliseconds: 250),
          child: answered
              ? Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        selected == question.answerIndex
                            ? 'Correct! 🎉'
                            : 'Not quite. The right answer is highlighted.',
                        textAlign: TextAlign.center,
                        style: textTheme.titleMedium?.copyWith(
                          color: selected == question.answerIndex
                              ? Colors.green.shade700
                              : Colors.red.shade700,
                        ),
                      ),
                      const SizedBox(height: 12),
                      FilledButton(
                        onPressed: onNext,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          child: Text(isLast ? 'See results' : 'Next'),
                        ),
                      ),
                    ],
                  ),
                )
              : const SizedBox.shrink(),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────
// OPTION TILE
// ─────────────────────────────────────────────────────────────

enum OptionStatus { idle, correct, wrong, disabled }

class OptionTile extends StatelessWidget {
  const OptionTile({
    super.key,
    required this.label,
    required this.status,
    required this.onTap,
  });

  final String label;
  final OptionStatus status;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    late final Color background;
    late final Color border;
    IconData? icon;
    Color? iconColor;

    switch (status) {
      case OptionStatus.idle:
        background = scheme.surface;
        border = scheme.outlineVariant;
      case OptionStatus.correct:
        background = Colors.green.shade50;
        border = Colors.green;
        icon = Icons.check_circle;
        iconColor = Colors.green;
      case OptionStatus.wrong:
        background = Colors.red.shade50;
        border = Colors.red;
        icon = Icons.cancel;
        iconColor = Colors.red;
      case OptionStatus.disabled:
        background = scheme.surfaceContainerLowest;
        border = scheme.outlineVariant;
    }

    final bool tappable = status == OptionStatus.idle;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: border, width: 1.5),
      ),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: tappable ? onTap : null, // taps disabled after answering
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    label,
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: status == OptionStatus.disabled
                          ? scheme.onSurface.withOpacity(0.5)
                          : scheme.onSurface,
                    ),
                  ),
                ),
                if (icon != null) Icon(icon, color: iconColor),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────
// RESULTS SCREEN
// ─────────────────────────────────────────────────────────────

class ResultView extends StatelessWidget {
  const ResultView({
    super.key,
    required this.score,
    required this.total,
    required this.onRestart,
  });

  final int score;
  final int total;
  final VoidCallback onRestart;

  String get _message {
    final ratio = score / total;
    if (ratio == 1) return 'Perfect score! Outstanding!';
    if (ratio >= 0.8) return 'Great job! Almost perfect.';
    if (ratio >= 0.5) return 'Good effort. Keep practising!';
    return 'Don\'t give up, try again!';
  }

  IconData get _icon {
    final ratio = score / total;
    if (ratio >= 0.8) return Icons.emoji_events;
    if (ratio >= 0.5) return Icons.thumb_up;
    return Icons.refresh;
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(_icon, size: 80, color: scheme.primary),
        const SizedBox(height: 16),
        Text('Your score', style: textTheme.titleMedium),
        const SizedBox(height: 4),
        Text(
          '$score / $total',
          style: textTheme.displayMedium?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        Text(
          _message,
          textAlign: TextAlign.center,
          style: textTheme.titleMedium,
        ),
        const SizedBox(height: 32),
        FilledButton.icon(
          onPressed: onRestart,
          icon: const Icon(Icons.replay),
          label: const Padding(
            padding: EdgeInsets.symmetric(vertical: 14, horizontal: 8),
            child: Text('Try again'),
          ),
        ),
      ],
    );
  }
}
