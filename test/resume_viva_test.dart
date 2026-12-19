import 'package:flutter_test/flutter_test.dart';
import 'package:fynn_placement_prep/data/question_bank.dart';
import 'package:fynn_placement_prep/features/resume_viva.dart';

const _resume = '''
Rishabh Sharma
B.Tech Computer Science, GLA University

Skills
Java, Python, JavaScript, React, Flutter, SQL, MongoDB, Firebase,
Data Structures, OOP, DBMS, Operating Systems, Git

Projects
SafeLife — Flutter SOS app with live location sharing
Built the SOS flow and integrated Firebase for alerts.
LocalKart | React and Node.js campus marketplace
Developed chat with Socket.io and fixed pagination bugs.

Education
B.Tech, 2023-2027
''';

PlacementQuestion _q(String id, String section, String difficulty,
        String question, String answer) =>
    PlacementQuestion(
      id: id,
      section: section,
      difficulty: difficulty,
      question: question,
      answerEnglish: answer,
      answerHinglish: 'Hint line for $id. Aur detail yahan hai.',
    );

void main() {
  group('parseResume skills', () {
    test('extracts skills by keyword matching', () {
      final parsed = parseResume(_resume);
      expect(
        parsed.skills,
        containsAll(<String>[
          'Java',
          'Python',
          'JavaScript',
          'React',
          'Flutter',
          'SQL',
          'MongoDB',
          'Firebase',
          'DSA',
          'OOP',
          'DBMS',
          'Operating Systems',
          'Git',
          'Node.js',
        ]),
      );
    });

    test('JavaScript alone does not count as Java', () {
      final parsed = parseResume('Skills: JavaScript, HTML, CSS');
      expect(parsed.skills, contains('JavaScript'));
      expect(parsed.skills, isNot(contains('Java')));
    });

    test('C++ and aliases are detected', () {
      final parsed = parseResume('Languages: C++, nodejs, postgres');
      expect(parsed.skills, containsAll(<String>['C++', 'Node.js', 'SQL']));
    });
  });

  group('parseResume projects', () {
    test('extracts project titles under a Projects heading', () {
      final parsed = parseResume(_resume);
      expect(parsed.projects, ['SafeLife', 'LocalKart']);
    });

    test('description lines and later sections are not projects', () {
      final parsed = parseResume('''
Projects
- ChatApp: real-time chat
  Built with React and WebSockets for instant messaging
Education
GLA University
''');
      expect(parsed.projects, ['ChatApp']);
    });

    test('caps projects at 5', () {
      final parsed = parseResume('''
Projects
Alpha
Beta
Gamma
Delta
Epsilon
Zeta
''');
      expect(parsed.projects, hasLength(5));
    });

    test('falls back to Name — skill lines without a heading', () {
      final parsed = parseResume(
        'SafeLife — Flutter SOS app\nSome random line about college',
      );
      expect(parsed.projects, ['SafeLife']);
    });
  });

  group('buildVivaSet', () {
    test('contains project templates and matched bank questions', () {
      final bank = [
        _q('a', '9', 'easy', 'What is React?', 'React is a UI library.'),
        _q('b', '6', 'medium', 'Explain SQL joins.', 'SQL joins combine rows.'),
        _q('c', '3', 'easy', 'What is a class in Java?',
            'A Java class is a blueprint.'),
        _q('d', '8', 'easy', 'What is DNS?', 'DNS maps names to IPs.'),
      ];
      final items = buildVivaSet(_resume, bank);

      final projectItems =
          items.where((i) => i.source == 'Your project').toList();
      expect(projectItems, isNotEmpty);
      expect(
        projectItems.map((i) => i.question),
        contains(
          'Explain your project SafeLife — what problem does it solve?',
        ),
      );
      expect(
        projectItems.map((i) => i.question),
        contains(
          'If 10,000 users came to LocalKart tomorrow, what breaks first?',
        ),
      );
      expect(projectItems.every((i) => i.hint.isNotEmpty), isTrue);

      final bankItems =
          items.where((i) => i.source != 'Your project').toList();
      expect(
        bankItems.map((i) => i.question),
        containsAll(<String>['What is React?', 'Explain SQL joins.']),
      );
      // DNS was not in the resume, so its question stays out.
      expect(bankItems.map((i) => i.question), isNot(contains('What is DNS?')));
      expect(bankItems.every((i) => i.hint.isNotEmpty), isTrue);
    });

    test('dedupes bank questions and respects the cap', () {
      final bank = [
        for (var i = 0; i < 40; i++)
          _q('q$i', '9', i.isEven ? 'easy' : 'medium',
              'React question $i?', 'React answer $i.'),
      ];
      final items = buildVivaSet('Skills: React\nProjects\nSolo', bank);
      expect(items.length, lessThanOrEqualTo(15));
      final questions = items.map((i) => i.question).toList();
      expect(questions.toSet(), hasLength(questions.length));
    });

    test('prefers easy over hard bank questions', () {
      final bank = [
        _q('hard', '9', 'hard', 'Deep React internals?', 'React fiber.'),
        _q('easy', '9', 'easy', 'What is React?', 'React is a library.'),
      ];
      final items = buildVivaSet('Skills: React', bank, cap: 1);
      expect(items.single.question, 'What is React?');
    });

    test('works against the real question bank', () {
      final items = buildVivaSet(_resume, placementQuestions);
      expect(items, isNotEmpty);
      expect(items.length, lessThanOrEqualTo(15));
      expect(items.any((i) => i.source == 'Your project'), isTrue);
      expect(items.any((i) => i.source != 'Your project'), isTrue);
    });
  });

  group('empty and short input', () {
    test('empty input is safe', () {
      final parsed = parseResume('');
      expect(parsed.skills, isEmpty);
      expect(parsed.projects, isEmpty);
      expect(buildVivaSet('', placementQuestions), isEmpty);
      expect(buildVivaSet('   \n  ', placementQuestions), isEmpty);
    });

    test('short input with nothing detected returns empty set', () {
      expect(buildVivaSet('hello there', placementQuestions), isEmpty);
    });
  });
}
