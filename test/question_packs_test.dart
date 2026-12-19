import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:fynn_placement_prep/data/question_bank.dart';
import 'package:fynn_placement_prep/features/question_packs.dart';
import 'package:shared_preferences/shared_preferences.dart';

String packJson(int version, List<Object?> rows) =>
    jsonEncode({'version': version, 'questions': rows});

Map<String, String> row(
  String id, {
  String section = '6',
  String difficulty = 'easy',
  String question = 'What is a pack question?',
}) =>
    {
      'id': id,
      'section': section,
      'difficulty': difficulty,
      'question': question,
      'answerEnglish': 'An English answer.',
      'answerHinglish': 'Ek Hinglish jawab.',
    };

PlacementQuestion bankQuestion(String id) => PlacementQuestion(
      id: id,
      section: '0',
      difficulty: 'easy',
      question: 'Bank question $id',
      answerEnglish: 'Answer.',
      answerHinglish: 'Jawab.',
    );

void main() {
  group('parsePack', () {
    test('parses a valid pack', () {
      final pack = parsePack(packJson(2, [row('p2_1'), row('p2_2')]));
      expect(pack.version, 2);
      expect(pack.questions.map((q) => q.id), ['p2_1', 'p2_2']);
      expect(pack.questions.first.section, '6');
    });

    test('empty pack is a valid no-op', () {
      final pack = parsePack('{"version": 1, "questions": []}');
      expect(pack.version, 1);
      expect(pack.questions, isEmpty);
    });

    test('broken envelope throws FormatException', () {
      expect(() => parsePack('not json'), throwsFormatException);
      expect(() => parsePack('[1,2]'), throwsFormatException);
      expect(() => parsePack('{"questions": []}'), throwsFormatException);
      expect(() => parsePack('{"version": 0, "questions": []}'),
          throwsFormatException);
      expect(() => parsePack('{"version": "2", "questions": []}'),
          throwsFormatException);
      expect(() => parsePack('{"version": 2}'), throwsFormatException);
    });

    test('malformed rows are skipped, good rows survive', () {
      final pack = parsePack(packJson(2, [
        row('p2_1'),
        'garbage',
        {'id': 'p2_2'}, // missing fields
        row('p2_3', section: '99'), // section out of range
        row('p2_4', section: 'dbms'), // section not a number
        row('p2_5', difficulty: 'extreme'), // unknown difficulty
        row('p2_6', question: '   '), // blank question
        row('bad id!'), // illegal id characters
        row('p2_7'),
      ]));
      expect(pack.questions.map((q) => q.id), ['p2_1', 'p2_7']);
    });

    test('duplicate and existing ids are rejected', () {
      final pack = parsePack(
        packJson(2, [row('p2_1'), row('p2_1'), row('q1'), row('q9999')]),
        existingIds: {'q1', 'p2_9'},
      );
      // Second p2_1 is a duplicate; q1 exists in the bank; q9999 uses
      // the bank id shape and is rejected even though it is new.
      expect(pack.questions.map((q) => q.id), ['p2_1']);
    });
  });

  group('mergeQuestions', () {
    test('append-only dedupe by id, existing order kept', () {
      final existing = [bankQuestion('q1'), bankQuestion('q2')];
      final pack = parsePack(packJson(2, [row('p2_1'), row('p2_2')]));
      final merged = mergeQuestions(
        existing,
        [...pack.questions, bankQuestion('q1'), pack.questions.first],
      );
      expect(merged.map((q) => q.id), ['q1', 'q2', 'p2_1', 'p2_2']);
      // Existing row wins on a clash.
      expect(merged.first.question, 'Bank question q1');
    });

    test('merging an empty pack changes nothing', () {
      final existing = [bankQuestion('q1')];
      expect(mergeQuestions(existing, const []), existing);
    });
  });

  group('QuestionPackStore', () {
    setUp(() => SharedPreferences.setMockInitialValues({}));

    test('load with no cache is version 0, no questions', () async {
      final store = QuestionPackStore();
      await store.load();
      expect(store.version, 0);
      expect(store.questions, isEmpty);
    });

    test('newer pack downloads, saves, and reloads from cache', () async {
      final store = QuestionPackStore();
      await store.load();
      final outcome = await store.checkForUpdates(
        httpGet: (_) async => packJson(2, [row('p2_1'), row('p2_2')]),
      );
      expect(outcome.result, PackUpdateResult.updated);
      expect(outcome.version, 2);
      expect(store.questions.map((q) => q.id), ['p2_1', 'p2_2']);

      final reloaded = QuestionPackStore();
      await reloaded.load();
      expect(reloaded.version, 2);
      expect(reloaded.questions.map((q) => q.id), ['p2_1', 'p2_2']);
      expect(reloaded.questions.first.answerHinglish, 'Ek Hinglish jawab.');
    });

    test('same or older version is upToDate and cache is untouched', () async {
      SharedPreferences.setMockInitialValues({
        QuestionPackStore.versionKey: 3,
        QuestionPackStore.questionsKey: jsonEncode([row('p3_1')]),
      });
      final store = QuestionPackStore();
      await store.load();

      for (final remoteVersion in [3, 2]) {
        final outcome = await store.checkForUpdates(
          httpGet: (_) async => packJson(remoteVersion, [row('p9_1')]),
        );
        expect(outcome.result, PackUpdateResult.upToDate);
        expect(outcome.version, 3);
      }
      expect(store.questions.map((q) => q.id), ['p3_1']);
    });

    test('empty v1 pack updates a fresh install (the shipped no-op)', () async {
      final store = QuestionPackStore();
      await store.load();
      final outcome = await store.checkForUpdates(
        httpGet: (_) async => '{"version": 1, "questions": []}',
      );
      expect(outcome.result, PackUpdateResult.updated);
      expect(store.version, 1);
      expect(store.questions, isEmpty);
    });

    test('network failure reports failed and keeps the cache', () async {
      SharedPreferences.setMockInitialValues({
        QuestionPackStore.versionKey: 2,
        QuestionPackStore.questionsKey: jsonEncode([row('p2_1')]),
      });
      final store = QuestionPackStore();
      await store.load();
      final outcome = await store.checkForUpdates(
        httpGet: (_) async => throw Exception('no internet'),
      );
      expect(outcome.result, PackUpdateResult.failed);
      expect(outcome.version, 2);
      expect(store.questions.map((q) => q.id), ['p2_1']);
    });

    test('garbage response reports failed, never crashes', () async {
      final store = QuestionPackStore();
      await store.load();
      final outcome = await store.checkForUpdates(
        httpGet: (_) async => '<html>404</html>',
      );
      expect(outcome.result, PackUpdateResult.failed);
      expect(store.version, 0);
    });

    test('corrupt cache loads as empty instead of crashing', () async {
      SharedPreferences.setMockInitialValues({
        QuestionPackStore.versionKey: 5,
        QuestionPackStore.questionsKey: 'not json at all',
      });
      final store = QuestionPackStore();
      await store.load();
      expect(store.version, 5);
      expect(store.questions, isEmpty);
    });

    test('pack rows colliding with the real bank are dropped on update',
        () async {
      final store = QuestionPackStore();
      await store.load();
      final outcome = await store.checkForUpdates(
        httpGet: (_) async =>
            packJson(2, [row(placementQuestions.first.id), row('p2_1')]),
      );
      expect(outcome.result, PackUpdateResult.updated);
      expect(store.questions.map((q) => q.id), ['p2_1']);
    });
  });
}
