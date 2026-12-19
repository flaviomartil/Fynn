/// Pure analysis of a spoken mock-interview answer.
///
/// No Flutter, no I/O: the voice screen feeds in the speech transcript,
/// how long the user spoke, and the model answer, and shows the result.
/// Everything here is unit-testable offline.

/// Filler words/phrases counted in a transcript. Hinglish fillers
/// (matlab, toh) are included because Fynn answers are bilingual.
const fillerPhrases = <String>[
  'you know',
  'um',
  'uh',
  'like',
  'actually',
  'basically',
  'matlab',
  'toh',
];

/// Words that carry no topic signal when extracting key points from a
/// model answer. 'example' / 'interview' are here because every Fynn
/// model answer ends with an Example + Interview line.
const _stopwords = <String>{
  'about',
  'above',
  'after',
  'again',
  'against',
  'always',
  'because',
  'before',
  'being',
  'below',
  'between',
  'could',
  'doesn',
  'doing',
  'during',
  'each',
  'example',
  'first',
  'from',
  'have',
  'having',
  'interview',
  'into',
  'itself',
  'just',
  'more',
  'most',
  'other',
  'over',
  'same',
  'should',
  'some',
  'such',
  'than',
  'that',
  'their',
  'them',
  'then',
  'there',
  'these',
  'they',
  'this',
  'those',
  'through',
  'under',
  'until',
  'very',
  'what',
  'when',
  'where',
  'which',
  'while',
  'with',
  'would',
  'your',
  'yours',
};

class VoiceFeedback {
  const VoiceFeedback({
    required this.wordCount,
    required this.wordsPerMinute,
    required this.fillerCount,
    required this.fillerWords,
    required this.fillerCounts,
    required this.keyPointsCovered,
    required this.keyPointsMissed,
    required this.verdict,
  });

  final int wordCount;

  /// Speaking speed. 0 when the duration is zero/unknown.
  final double wordsPerMinute;

  /// Total filler occurrences (a phrase like "you know" counts once).
  final int fillerCount;

  /// Distinct fillers found, in order of first appearance.
  final List<String> fillerWords;

  /// Occurrences per filler, e.g. {'um': 3, 'like': 2}.
  final Map<String, int> fillerCounts;

  /// Key points from the model answer the transcript touched.
  final List<String> keyPointsCovered;

  /// Key points from the model answer the transcript never mentioned.
  final List<String> keyPointsMissed;

  /// One short Hinglish line summing the attempt up.
  final String verdict;

  int get keyPointTotal => keyPointsCovered.length + keyPointsMissed.length;

  /// 0.0-1.0 share of key points covered; 0 when there are none.
  double get coverage =>
      keyPointTotal == 0 ? 0 : keyPointsCovered.length / keyPointTotal;
}

final _wordPattern = RegExp(r"[a-z0-9']+");

List<String> _words(String text) => _wordPattern
    .allMatches(text.toLowerCase())
    .map((m) => m.group(0)!.replaceAll("'", ''))
    .where((w) => w.isNotEmpty)
    .toList();

/// Crude stem: drop a common suffix so "testing" matches "test" and
/// "databases" matches "database". Never stems below 4 characters.
String _stem(String word) {
  for (final suffix in const ['ingly', 'ing', 'edly', 'ed', 'es', 'ly', 's']) {
    if (word.endsWith(suffix) && word.length - suffix.length >= 4) {
      return word.substring(0, word.length - suffix.length);
    }
  }
  return word;
}

/// Top content keywords of [modelAnswer]: lowercase words of length >= 5,
/// stopword-filtered, ranked by frequency (ties keep first-seen order),
/// capped at [limit].
List<String> extractKeyPoints(String modelAnswer, {int limit = 12}) {
  final counts = <String, int>{};
  final firstSeen = <String, int>{};
  final words = _words(modelAnswer);
  for (var i = 0; i < words.length; i++) {
    final word = words[i];
    if (word.length < 5 || _stopwords.contains(word)) continue;
    counts[word] = (counts[word] ?? 0) + 1;
    firstSeen.putIfAbsent(word, () => i);
  }
  final ranked = counts.keys.toList()
    ..sort((a, b) {
      final byCount = counts[b]!.compareTo(counts[a]!);
      return byCount != 0 ? byCount : firstSeen[a]!.compareTo(firstSeen[b]!);
    });
  return ranked.take(limit).toList();
}

/// Analyse one spoken answer. Safe on an empty transcript and on a
/// zero duration (speed reports 0 instead of dividing by zero).
VoiceFeedback analyzeAnswer({
  required String transcript,
  required Duration duration,
  required String modelAnswer,
}) {
  final words = _words(transcript);
  final wordCount = words.length;
  final seconds = duration.inMilliseconds / 1000;
  final wordsPerMinute = seconds > 0 ? wordCount / (seconds / 60) : 0.0;

  // Fillers: count the multi-word phrase first, then single words, so
  // "you know" is one filler and not two stray words.
  final lower = ' ${transcript.toLowerCase()} ';
  final fillerCounts = <String, int>{};
  final firstAt = <String, int>{};
  for (final filler in fillerPhrases) {
    final pattern = RegExp('\\b${filler.replaceAll(' ', r'\s+')}\\b');
    final matches = pattern.allMatches(lower).toList();
    if (matches.isEmpty) continue;
    fillerCounts[filler] = matches.length;
    firstAt[filler] = matches.first.start;
  }
  final fillerWords = fillerCounts.keys.toList()
    ..sort((a, b) => firstAt[a]!.compareTo(firstAt[b]!));
  final fillerCount =
      fillerCounts.values.fold<int>(0, (sum, count) => sum + count);

  // Key points: covered when the keyword's stem appears anywhere in
  // the transcript (substring, so "test" inside "testing" counts).
  final transcriptLower = transcript.toLowerCase();
  final covered = <String>[];
  final missed = <String>[];
  for (final point in extractKeyPoints(modelAnswer)) {
    (transcriptLower.contains(_stem(point)) ? covered : missed).add(point);
  }

  return VoiceFeedback(
    wordCount: wordCount,
    wordsPerMinute: wordsPerMinute,
    fillerCount: fillerCount,
    fillerWords: fillerWords,
    fillerCounts: fillerCounts,
    keyPointsCovered: covered,
    keyPointsMissed: missed,
    verdict: _verdict(
      wordCount: wordCount,
      wordsPerMinute: wordsPerMinute,
      fillerCount: fillerCount,
      covered: covered.length,
      total: covered.length + missed.length,
    ),
  );
}

String _verdict({
  required int wordCount,
  required double wordsPerMinute,
  required int fillerCount,
  required int covered,
  required int total,
}) {
  if (wordCount == 0) {
    return 'Kuch suna nahi — mic check karke phir se bolo.';
  }
  if (wordCount < 15) {
    return 'Bahut chhota jawab hai — 4-5 line me example ke saath bolo.';
  }

  final parts = <String>[];
  final coverage = total == 0 ? 0.0 : covered / total;
  if (coverage >= 0.6) {
    parts.add('Main points cover ho gaye, solid jawab');
  } else if (coverage >= 0.3) {
    parts.add('Kuch main points aaye, kuch reh gaye');
  } else {
    parts.add('Main points miss ho gaye — model answer dekh ke retry karo');
  }

  if (wordsPerMinute > 0 && wordsPerMinute < 90) {
    parts.add('speed thodi slow hai, flow badhao');
  } else if (wordsPerMinute > 170) {
    parts.add('bahut tez bol rahe ho, thoda slow karo');
  } else if (wordsPerMinute > 0) {
    parts.add('speed sahi hai');
  }

  if (fillerCount >= 6) {
    parts.add('filler words ($fillerCount) kam karo, pause lena better hai');
  } else if (fillerCount > 0) {
    parts.add('filler words control me hain');
  } else {
    parts.add('ek bhi filler nahi, clean bola');
  }

  return '${parts.join('; ')}.';
}
