import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

void main() => runApp(const VoiceShieldApp());

class VoiceShieldApp extends StatelessWidget {
  const VoiceShieldApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Voice Shield',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: Colors.indigo, useMaterial3: true),
      home: const HomeScreen(),
    );
  }
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  Widget tile(BuildContext context, IconData icon, String title,
      String subtitle, Widget page) {
    return Card(
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        leading: Icon(icon, size: 36),
        title: Text(title),
        subtitle: Text(subtitle),
        onTap: () => Navigator.push(
            context, MaterialPageRoute(builder: (_) => page)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Voice Shield')),
      body: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          tile(context, Icons.menu_book, 'Learn', 'How voice scams work',
              const LessonsScreen()),
          tile(context, Icons.quiz, 'Quiz', 'Test your awareness',
              const QuizScreen()),
          tile(context, Icons.checklist, 'Check a call',
              'Is this call suspicious?', const CheckScreen()),
          tile(context, Icons.sos, 'Emergency help', 'What to do if scammed',
              const HelpScreen()),
        ],
      ),
    );
  }
}

class LessonsScreen extends StatelessWidget {
  const LessonsScreen({super.key});

  static const lessons = [
    [
      'What is AI voice cloning?',
      'Software learns how a person sounds from recordings, then creates new speech in that voice. Scammers may take samples from videos, voice notes or phone calls.'
    ],
    [
      'Common scams',
      'A "family member" in trouble asks for money. A "boss" asks for an urgent transfer. A "bank officer" asks for an OTP. A "police officer" threatens arrest.'
    ],
    [
      'Warning signs',
      'Urgency, secrecy, fear, unusual payment requests, and refusal to let you call back.'
    ],
    [
      'Stay safe',
      'Hang up and call back on a saved number. Agree on a family code word. Never share OTPs or PINs. A familiar voice is not proof of identity.'
    ],
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Learn')),
      body: ListView(
        children: [
          for (final lesson in lessons)
            ExpansionTile(
              title: Text(lesson[0]),
              childrenPadding: const EdgeInsets.all(16),
              children: [Text(lesson[1])],
            ),
        ],
      ),
    );
  }
}

class Question {
  final String text;
  final List<String> options;
  final int answer;
  final String why;
  const Question(this.text, this.options, this.answer, this.why);
}

const questions = [
  Question(
      'A relative calls crying and asks for money now. What do you do first?',
      ['Send it quickly', 'Hang up and call their saved number', 'Share an OTP'],
      1,
      'Calling back on a known number checks who it really is.'),
  Question(
      'The voice sounds exactly like your friend. Is that proof?',
      ['Yes', 'Only if they know your name', 'No'],
      2,
      'Voices can be cloned, and names are easy to find.'),
  Question(
      'A caller from your "bank" asks for your OTP. What do you do?',
      ['Refuse and hang up', 'Share half of it', 'Share it if they are polite'],
      0,
      'Never share an OTP with any caller.'),
  Question(
      'Which is a strong warning sign?',
      ['A call in the daytime', '"Do not tell anyone"', 'A short call'],
      1,
      'Secrecy stops you from checking with others.'),
  Question(
      'You lost money to a scam in India. Which number do you call?',
      ['1930', '100100', '12345'],
      0,
      '1930 is the national cyber fraud helpline. Call as soon as possible.'),
];

class QuizScreen extends StatefulWidget {
  const QuizScreen({super.key});

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  int index = 0;
  int score = 0;
  int? selected;

  void choose(int i) {
    if (selected != null) return;
    setState(() {
      selected = i;
      if (i == questions[index].answer) score++;
    });
  }

  void next() {
    setState(() {
      index++;
      selected = null;
    });
  }

  void restart() {
    setState(() {
      index = 0;
      score = 0;
      selected = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (index >= questions.length) {
      return Scaffold(
        appBar: AppBar(title: const Text('Result')),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text('You scored $score / ${questions.length}',
                  style: Theme.of(context).textTheme.headlineSmall),
              const SizedBox(height: 16),
              FilledButton(onPressed: restart, child: const Text('Try again')),
            ],
          ),
        ),
      );
    }

    final q = questions[index];
    return Scaffold(
      appBar: AppBar(title: Text('Question ${index + 1} of ${questions.length}')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(q.text, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 16),
          for (var i = 0; i < q.options.length; i++)
            Card(
              color: selected == null
                  ? null
                  : i == q.answer
                      ? Colors.green.shade100
                      : i == selected
                          ? Colors.red.shade100
                          : null,
              child: ListTile(title: Text(q.options[i]), onTap: () => choose(i)),
            ),
          if (selected != null) ...[
            const SizedBox(height: 12),
            Text(q.why),
            const SizedBox(height: 12),
            FilledButton(onPressed: next, child: const Text('Next')),
          ],
        ],
      ),
    );
  }
}

class CheckScreen extends StatefulWidget {
  const CheckScreen({super.key});

  @override
  State<CheckScreen> createState() => _CheckScreenState();
}

class _CheckScreenState extends State<CheckScreen> {
  static const signs = [
    'Asks for money, OTP or PIN',
    'Says it is very urgent',
    'Asks you to keep it secret',
    'Threatens you or creates fear',
    'Calls from an unknown number',
    'Will not let you call back',
  ];
  final Set<int> ticked = {};

  @override
  Widget build(BuildContext context) {
    final risky = ticked.contains(0) || ticked.length >= 2;
    return Scaffold(
      appBar: AppBar(title: const Text('Check a call')),
      body: ListView(
        children: [
          for (var i = 0; i < signs.length; i++)
            CheckboxListTile(
              title: Text(signs[i]),
              value: ticked.contains(i),
              onChanged: (on) => setState(() {
                on == true ? ticked.add(i) : ticked.remove(i);
              }),
            ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              risky
                  ? 'High risk. Hang up and verify on a saved number.'
                  : 'Stay alert. No ticks does not mean the call is safe.',
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
        ],
      ),
    );
  }
}

class HelpScreen extends StatelessWidget {
  const HelpScreen({super.key});

  Widget item(BuildContext context, String title, String value) {
    return Card(
      child: ListTile(
        title: Text(title),
        subtitle: Text(value),
        trailing: const Icon(Icons.copy),
        onTap: () {
          Clipboard.setData(ClipboardData(text: value));
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text('Copied $value')));
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Emergency help')),
      body: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          item(context, 'Cyber fraud helpline', '1930'),
          item(context, 'Report online', 'cybercrime.gov.in'),
          const Padding(
            padding: EdgeInsets.all(12),
            child: Text(
                'Also tell your bank at once, and save call logs, messages and transaction details.'),
          ),
        ],
      ),
    );
  }
}
