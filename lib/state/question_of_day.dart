import '../data/question_bank.dart';

/// Deterministic daily pick: the same question all day, a different one
/// tomorrow. Index wraps around the bank, so it never goes out of range.
PlacementQuestion questionOfTheDay([DateTime? day]) {
  final d = day ?? DateTime.now();
  final dayOfYear = d.difference(DateTime(d.year, 1, 1)).inDays + 1;
  return placementQuestions[dayOfYear % placementQuestions.length];
}

/// Notification body: the question itself, kept short enough to read
/// on a lock screen.
String notificationBody(PlacementQuestion q) {
  const prefix = 'Question of the day: ';
  final body = '$prefix${q.question}';
  if (body.length <= 150) return body;
  return '${body.substring(0, 149)}…';
}
