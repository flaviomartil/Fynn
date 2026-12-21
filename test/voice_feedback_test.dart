import 'package:flutter_test/flutter_test.dart';
import 'package:fynn_placement_prep/features/voice_feedback.dart';

void main() {
  group('analyzeAnswer', () {
    test('counts words and speaking speed', () {
      final feedback = analyzeAnswer(
        transcript: 'one two three four five six seven eight nine ten',
        duration: const Duration(seconds: 30),
        modelAnswer: 'A model answer about databases and indexes.',
      );
      expect(feedback.wordCount, 10);
      expect(feedback.wordsPerMinute, 20);
    });

    test('empty transcript and zero duration are safe', () {
      final feedback = analyzeAnswer(
        transcript: '',
        duration: Duration.zero,
        modelAnswer: 'Databases store records in tables with indexes.',
      );
      expect(feedback.wordCount, 0);
      expect(feedback.wordsPerMinute, 0);
      expect(feedback.fillerCount, 0);
      expect(feedback.fillerWords, isEmpty);
      expect(feedback.keyPointsCovered, isEmpty);
      expect(feedback.keyPointsMissed, isNotEmpty);
      expect(feedback.verdict, isNotEmpty);
    });

    test('zero duration with words does not divide by zero', () {
      final feedback = analyzeAnswer(
        transcript: 'hello there general kenobi',
        duration: Duration.zero,
        modelAnswer: 'Databases store records in tables.',
      );
      expect(feedback.wordCount, 4);
      expect(feedback.wordsPerMinute, 0);
    });

    test('counts English and Hinglish fillers, phrases count once', () {
      final feedback = analyzeAnswer(
        transcript:
            'Um, so like, you know, matlab basically I actually did it, '
            'toh uh it worked, you know?',
        duration: const Duration(minutes: 1),
        modelAnswer: 'Databases store records in tables with indexes.',
      );
      expect(feedback.fillerCounts['um'], 1);
      expect(feedback.fillerCounts['like'], 1);
      expect(feedback.fillerCounts['you know'], 2);
      expect(feedback.fillerCounts['matlab'], 1);
      expect(feedback.fillerCounts['basically'], 1);
      expect(feedback.fillerCounts['actually'], 1);
      expect(feedback.fillerCounts['toh'], 1);
      expect(feedback.fillerCounts['uh'], 1);
      expect(feedback.fillerCount, 9);
      // Distinct fillers, first-appearance order.
      expect(feedback.fillerWords.first, 'um');
      expect(feedback.fillerWords, contains('you know'));
      expect(feedback.fillerWords.length, 8);
    });

    test('filler matching is whole-word, not substring', () {
      final feedback = analyzeAnswer(
        transcript: 'I likely unlike umbrellas actuallyx',
        duration: const Duration(minutes: 1),
        modelAnswer: 'Databases store records in tables.',
      );
      expect(feedback.fillerCount, 0);
    });

    test('key points covered vs missed, with stem matching', () {
      final feedback = analyzeAnswer(
        transcript: 'I tested the database carefully and checked every record '
            'before shipping the feature to real users in production.',
        duration: const Duration(minutes: 1),
        modelAnswer: 'Testing a database means checking records and indexes. '
            'Testing catches broken queries before users see them. '
            'Example: test the database first. '
            'Interview line: testing saves production.',
      );
      // "tested" covers testing/test stems; indexes/queries never said.
      expect(feedback.keyPointsCovered, contains('testing'));
      expect(feedback.keyPointsCovered, contains('database'));
      expect(feedback.keyPointsMissed, contains('indexes'));
      expect(feedback.keyPointsMissed, contains('queries'));
      expect(feedback.coverage, greaterThan(0));
      expect(feedback.coverage, lessThan(1));
    });

    test('verdict flags a very short answer', () {
      final feedback = analyzeAnswer(
        transcript: 'yes I did that',
        duration: const Duration(seconds: 5),
        modelAnswer: 'Databases store records in tables with indexes.',
      );
      expect(feedback.verdict, contains('very short'));
    });

    test('verdict praises a clean, on-point answer', () {
      final feedback = analyzeAnswer(
        transcript: 'Testing a database means checking records and indexes and '
            'queries carefully before users see broken results in '
            'production systems every single day.',
        duration: const Duration(seconds: 12),
        modelAnswer: 'Testing a database means checking records and indexes. '
            'Testing catches broken queries before users see them.',
      );
      expect(feedback.fillerCount, 0);
      expect(feedback.verdict, contains('clean'));
    });
  });

  group('extractKeyPoints', () {
    test('filters stopwords, short words, and answer boilerplate', () {
      final points = extractKeyPoints(
        'Example: the interview line about this database and that index. '
        'A database stores records.',
      );
      expect(points, contains('database'));
      expect(points, isNot(contains('example')));
      expect(points, isNot(contains('interview')));
      expect(points, isNot(contains('about')));
      expect(points, isNot(contains('this')));
    });

    test('ranks by frequency and caps the list', () {
      final points = extractKeyPoints(
        'cache cache cache database database queries records indexes '
        'servers clients networks packets routing latency throughput '
        'scaling sharding replicas',
        limit: 3,
      );
      expect(points, ['cache', 'database', 'queries']);
    });

    test('empty model answer gives no key points', () {
      expect(extractKeyPoints(''), isEmpty);
    });
  });
}
