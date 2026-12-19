import '../data/question_bank.dart';

/// One viva prompt. [source] is 'Your project' for template prompts built
/// from a detected project, otherwise the detected skill it came from.
class VivaItem {
  const VivaItem({
    required this.question,
    required this.hint,
    required this.source,
  });

  final String question;
  final String hint;
  final String source;
}

class _Skill {
  const _Skill(this.name, this.aliases, this.section, this.bankKeywords);

  final String name;

  /// Regex sources matched (case-insensitive) against the resume text.
  final List<String> aliases;

  /// Index into placementSections this skill belongs to.
  final int section;

  /// Lowercase phrases searched in bank question + English answer.
  final List<String> bankKeywords;
}

// Section indexes: 2 Programming Basics, 3 Languages & OOP, 4 DSA,
// 6 DBMS & SQL, 7 OS, 8 Networks, 9 Web & APIs, 10 Security,
// 11 System Design, 15 AI & ML.
const _skills = <_Skill>[
  _Skill('Java', [r'\bjava\b'], 3, ['java']),
  _Skill('Python', [r'\bpython\b'], 3, ['python']),
  _Skill('C++', [r'c\+\+'], 2, ['c++']),
  _Skill('C#', [r'c#'], 3, ['c#']),
  _Skill('JavaScript', [r'\bjavascript\b', r'\bjs\b'], 9, ['javascript']),
  _Skill('TypeScript', [r'\btypescript\b'], 9, ['typescript', 'javascript']),
  _Skill('Kotlin', [r'\bkotlin\b'], 3, ['kotlin', 'android']),
  _Skill('Dart', [r'\bdart\b'], 3, ['dart', 'flutter']),
  _Skill('React', [r'\breact(?:\.js|js| native)?\b'], 9, ['react']),
  _Skill('Flutter', [r'\bflutter\b'], 9, ['flutter', 'mobile app']),
  _Skill('Angular', [r'\bangular\b'], 9, ['angular']),
  _Skill('Vue', [r'\bvue(?:\.js|js)?\b'], 9, ['vue']),
  _Skill('Node.js', [r'\bnode(?:\.js|js)?\b'], 9,
      ['node.js', 'express', 'event loop', 'npm']),
  _Skill('Express', [r'\bexpress(?:\.js|js)?\b'], 9, ['express']),
  _Skill('Django', [r'\bdjango\b'], 9, ['django']),
  _Skill('Spring', [r'\bspring(?: boot)?\b'], 9, ['spring']),
  _Skill('HTML/CSS', [r'\bhtml\b', r'\bcss\b'], 9, ['html', 'css']),
  _Skill('SQL', [r'\bsql\b', r'\bmysql\b', r'\bpostgres(?:ql)?\b'], 6,
      ['sql', 'query', 'join']),
  _Skill('MongoDB', [r'\bmongo(?:db)?\b'], 6, ['mongodb', 'nosql']),
  _Skill('Firebase', [r'\bfirebase\b', r'\bfirestore\b'], 6,
      ['firebase', 'firestore', 'nosql']),
  _Skill('Supabase', [r'\bsupabase\b'], 6, ['supabase', 'row level security']),
  _Skill('Redis', [r'\bredis\b'], 6, ['redis', 'cache']),
  _Skill('DSA', [r'\bdsa\b', r'\bdata structures?\b', r'\balgorithms?\b'], 4,
      ['array', 'linked list', 'binary tree', 'hash', 'complexity']),
  _Skill('OOP', [r'\boop\b', r'\bobject[- ]oriented\b'], 3,
      ['oop', 'inheritance', 'polymorphism', 'encapsulation']),
  _Skill('DBMS', [r'\bdbms\b', r'\bdatabases?\b'], 6,
      ['dbms', 'normalization', 'transaction', 'index']),
  _Skill('Operating Systems', [r'\boperating systems?\b'], 7,
      ['process', 'thread', 'deadlock', 'scheduling']),
  _Skill('Computer Networks',
      [r'\bcomputer networks?\b', r'\bnetworking\b', r'\btcp/ip\b'], 8,
      ['tcp', 'http', 'dns', 'osi']),
  _Skill('Machine Learning',
      [r'\bmachine learning\b', r'\bml\b', r'\bdeep learning\b'], 15,
      ['machine learning', 'model', 'training']),
  _Skill('Git', [r'\bgit\b', r'\bgithub\b'], 2, ['git', 'version control']),
  _Skill('Docker', [r'\bdocker\b'], 11, ['docker', 'container']),
  _Skill('REST APIs', [r'\brest(?:ful)?\b', r'\bapis?\b'], 9,
      ['rest', 'api', 'endpoint']),
  _Skill('System Design', [r'\bsystem design\b'], 11,
      ['system design', 'scal', 'load balanc']),
  _Skill('Cybersecurity', [r'\bcyber ?security\b', r'\bsecurity\b'], 10,
      ['security', 'authentication', 'encryption']),
];

final _projectHeading = RegExp(
  r'^(?:personal |academic |key |major |selected )?projects?\s*:?\s*(.*)$',
  caseSensitive: false,
);

const _otherHeadings = <String>{
  'education', 'skills', 'technical skills', 'experience',
  'work experience', 'internships', 'achievements', 'certifications',
  'summary', 'objective', 'profile', 'languages', 'interests', 'hobbies',
  'extracurricular', 'publications', 'awards', 'contact', 'references',
  'coursework', 'relevant coursework', 'positions of responsibility',
};

const _descriptionStarts = <String>{
  'built', 'developed', 'designed', 'implemented', 'created', 'used',
  'using', 'worked', 'added', 'integrated', 'deployed', 'achieved',
  'improved', 'reduced', 'increased', 'led', 'managed', 'wrote',
  'responsible', 'features', 'tech', 'stack', 'tools', 'link', 'github',
  'live', 'demo',
};

String _cleanLine(String line) => line
    .trim()
    .replaceFirst(RegExp(r'^[•\-\*▪◦·>]+\s*'), '')
    .replaceFirst(RegExp(r'^\d+[.)]\s*'), '')
    .trim();

bool _isHeading(String cleaned) {
  final lower = cleaned.toLowerCase().replaceAll(RegExp(r':$'), '').trim();
  if (_otherHeadings.contains(lower)) return true;
  // Short ALL-CAPS line reads as a section heading.
  return cleaned.length >= 3 &&
      cleaned.length <= 40 &&
      cleaned == cleaned.toUpperCase() &&
      RegExp(r'[A-Z]').hasMatch(cleaned) &&
      !cleaned.contains(RegExp(r'[a-z]'));
}

/// Title part of a possible project line, or null if it looks like a
/// description rather than a title. "SafeLife — Flutter SOS app" -> SafeLife.
String? _projectTitle(String rawLine) {
  var line = _cleanLine(rawLine);
  if (line.isEmpty) return null;
  // Split off "— description", "| tech", ": description", "(2024)" tails.
  final sep = RegExp(r'\s+(?:—|–|\|)\s+|\s*:\s+|\s+-\s+').firstMatch(line);
  if (sep != null) line = line.substring(0, sep.start).trim();
  line = line.replaceAll(RegExp(r'\s*\([^)]*\)\s*$'), '').trim();
  line = line.replaceAll(RegExp(r'[.:;,]+$'), '').trim();

  if (line.length < 2 || line.length > 60) return null;
  final words = line.split(RegExp(r'\s+'));
  if (words.length > 6) return null;
  if (_descriptionStarts.contains(words.first.toLowerCase())) return null;
  // Titles start capitalised (or are an acronym / CamelCase product name).
  if (!RegExp(r'^[A-Z0-9]').hasMatch(line)) return null;
  if (line.contains('@') || line.contains('http')) return null;
  return line;
}

List<String> _extractProjects(List<String> lines) {
  final projects = <String>[];
  final seen = <String>{};

  void add(String? title) {
    if (title == null || projects.length >= 5) return;
    if (seen.add(title.toLowerCase())) projects.add(title);
  }

  var inProjects = false;
  var foundHeading = false;
  for (final raw in lines) {
    final cleaned = _cleanLine(raw);
    final heading = _projectHeading.firstMatch(cleaned);
    if (heading != null && cleaned.length <= 80) {
      inProjects = true;
      foundHeading = true;
      // "Projects: Foo, Bar" — names on the heading line itself.
      final rest = heading.group(1)?.trim() ?? '';
      if (rest.isNotEmpty) {
        for (final part in rest.split(',')) {
          add(_projectTitle(part));
        }
      }
      continue;
    }
    if (inProjects) {
      if (_isHeading(cleaned)) {
        inProjects = false;
        continue;
      }
      add(_projectTitle(raw));
    }
  }

  if (!foundHeading) {
    // Fallback: "Name — description mentioning a known skill" lines.
    for (final raw in lines) {
      if (projects.length >= 5) break;
      final cleaned = _cleanLine(raw);
      if (!RegExp(r'\s+(?:—|–|\|)\s+').hasMatch(cleaned)) continue;
      final lower = cleaned.toLowerCase();
      final mentionsSkill = _skills.any(
        (s) => s.aliases.any((a) => RegExp(a, caseSensitive: false).hasMatch(lower)),
      );
      if (mentionsSkill) add(_projectTitle(raw));
    }
  }
  return projects;
}

/// Extract detected skills and project names from pasted resume text.
/// Pure and offline: keyword matching only, no AI, no network.
({List<String> skills, List<String> projects}) parseResume(String text) {
  if (text.trim().isEmpty) return (skills: const [], projects: const []);
  final skills = <String>[
    for (final skill in _skills)
      if (skill.aliases
          .any((a) => RegExp(a, caseSensitive: false).hasMatch(text)))
        skill.name,
  ];
  final projects = _extractProjects(text.split('\n'));
  return (skills: skills, projects: projects);
}

List<VivaItem> _projectPrompts(List<String> projects) {
  if (projects.isEmpty) return const [];
  // Keep room for bank questions inside the ~15 total cap.
  final perProject = projects.length <= 2 ? 4 : (projects.length == 3 ? 3 : 2);
  final items = <VivaItem>[];
  for (final project in projects) {
    final prompts = <(String, String)>[
      (
        'Explain your project $project — what problem does it solve?',
        'Pehle problem bolo, phir solution. Ek line me: kiske liye hai, '
            'aur bina iske kya dikkat thi.',
      ),
      (
        'What was your role in $project?',
        '"Humne banaya" mat bolo — apna hissa alag bolo: kaunsi screens, '
            'APIs ya logic tumne likhi.',
      ),
      (
        'What was the hardest bug in $project, and how did you fix it?',
        'STAR rakho: bug kya tha, kaise dhunda (logs/debug), fix kya tha, '
            'aur usse kya seekha.',
      ),
      (
        'If 10,000 users came to $project tomorrow, what breaks first?',
        'Pehle bottleneck naam lo — database, server ya API limit — '
            'phir ek fix bolo: caching, pagination ya indexing.',
      ),
    ];
    for (final (question, hint) in prompts.take(perProject)) {
      items.add(VivaItem(question: question, hint: hint, source: 'Your project'));
    }
  }
  return items;
}

String _hintFrom(PlacementQuestion q) {
  final firstLine = q.answerHinglish
      .split('\n')
      .map((l) => l.trim())
      .firstWhere((l) => l.isNotEmpty, orElse: () => '');
  if (firstLine.length <= 200) return firstLine;
  return '${firstLine.substring(0, 197).trimRight()}…';
}

/// Ranked bank candidates for one skill: keyword hits first (question hits
/// weigh most), easy/medium preferred. If the bank never mentions the skill
/// (e.g. Firebase), fall back to easy/medium questions from its section.
List<PlacementQuestion> _candidatesFor(_Skill skill, List<PlacementQuestion> bank) {
  final scored = <(int, PlacementQuestion)>[];
  for (final q in bank) {
    final question = q.question.toLowerCase();
    final answer = q.answerEnglish.toLowerCase();
    var score = 0;
    for (final keyword in skill.bankKeywords) {
      // Word-start match: 'java' must not hit 'javascript', 'api' not 'rapid';
      // stems like 'scal' still match 'scaling'.
      final pattern = RegExp(r'\b' + RegExp.escape(keyword));
      if (pattern.hasMatch(question)) score += 3;
      if (pattern.hasMatch(answer)) score += 1;
    }
    if (score == 0) continue;
    if (q.section == '${skill.section}') score += 2;
    if (q.difficulty == 'easy') score += 2;
    if (q.difficulty == 'medium') score += 1;
    scored.add((score, q));
  }
  if (scored.isEmpty) {
    for (final q in bank) {
      if (q.section != '${skill.section}' || q.difficulty == 'hard') continue;
      scored.add((q.difficulty == 'easy' ? 2 : 1, q));
    }
  }
  scored.sort((a, b) => b.$1.compareTo(a.$1));
  return [for (final entry in scored) entry.$2];
}

/// Build a viva set from pasted resume text: project template prompts plus
/// bank questions matched to detected skills, capped at [cap] total.
/// Returns an empty list for empty input or when nothing is detected.
List<VivaItem> buildVivaSet(
  String resumeText,
  List<PlacementQuestion> bank, {
  int cap = 15,
}) {
  final parsed = parseResume(resumeText);
  final items = [..._projectPrompts(parsed.projects)];
  if (items.length >= cap) return items.take(cap).toList();

  final detected = _skills.where((s) => parsed.skills.contains(s.name)).toList();
  final perSkill = [for (final skill in detected) _candidatesFor(skill, bank)];
  final usedIds = <String>{};

  // Round-robin so every detected skill gets a question before any repeats.
  var round = 0;
  var addedInRound = true;
  while (items.length < cap && addedInRound) {
    addedInRound = false;
    for (var i = 0; i < detected.length && items.length < cap; i++) {
      final candidates = perSkill[i];
      var index = round;
      while (index < candidates.length && usedIds.contains(candidates[index].id)) {
        index++;
      }
      if (index >= candidates.length) continue;
      final q = candidates[index];
      usedIds.add(q.id);
      items.add(VivaItem(
        question: q.question,
        hint: _hintFrom(q),
        source: detected[i].name,
      ));
      addedInRound = true;
    }
    round++;
  }
  return items;
}
