import 'package:flutter_test/flutter_test.dart';
import 'package:fynn_placement_prep/data/question_bank.dart';
import 'package:fynn_placement_prep/widgets/answer_check.dart';

void main() {
  test('keyword scoring matches English and Hinglish answers', () {
    final q = placementQuestions.firstWhere((q) => q.id == 'q61');
    final keywords = answerKeywords(q);
    expect(keywords, isNotEmpty);
    // Typing the keywords themselves scores high in either language mix.
    final full = scoreAnswer(q, keywords.join(' '));
    expect(full.percent, 100);
    final empty = scoreAnswer(q, 'I do not know');
    expect(empty.percent, lessThan(50));
    // Hinglish answer text also matches (both-language keywords).
    final hinglish = scoreAnswer(q, q.answerHinglish);
    expect(hinglish.percent, greaterThan(30));
  });
}
