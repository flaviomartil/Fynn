// Company written-test patterns: the typical structure of each company's
// fresher online test, in section order. Every figure is APPROXIMATE —
// section counts and timings change by drive, role and year, and no cutoffs
// or marks are stated anywhere. Disclaimer (also shown on screen):
// "Typical pattern — it changes by drive and role, check the official test invite."
// Verified against 2024–2026 sources (Dec 2026); where sources disagreed,
// counts read "varies by drive" instead of a number.

class TestSection {
  const TestSection({required this.name, required this.approxQuestions, required this.approxMinutes, required this.focus});
  final String name;
  final String approxQuestions;
  final String approxMinutes;
  final String focus;
}

class CompanyTestPattern {
  const CompanyTestPattern({required this.companyId, required this.companyName, required this.sections, required this.tips});
  final String companyId;
  final String companyName;
  final List<TestSection> sections;
  final String tips;
}

const companyTestPatterns = <CompanyTestPattern>[
  CompanyTestPattern(
    companyId: 'tcs',
    companyName: 'TCS',
    sections: [
      TestSection(
        name: 'Numerical Ability',
        approxQuestions: 'varies by drive',
        approxMinutes: '25 min',
        focus: 'Percentages, ratios, time-speed-distance, profit-loss, averages. TCS publishes only the time split, not the question count.',
      ),
      TestSection(
        name: 'Verbal Ability',
        approxQuestions: 'varies by drive',
        approxMinutes: '25 min',
        focus: 'Reading comprehension, synonyms, sentence completion, error spotting.',
      ),
      TestSection(
        name: 'Reasoning Ability',
        approxQuestions: 'varies by drive',
        approxMinutes: '25 min',
        focus: 'Series, blood relations, seating, coding-decoding, syllogisms.',
      ),
      TestSection(
        name: 'Advanced Quantitative & Reasoning',
        approxQuestions: 'varies by drive',
        approxMinutes: '25 min',
        focus: 'Harder quant and reasoning — this section decides the Digital/Prime track.',
      ),
      TestSection(
        name: 'Advanced Coding',
        approxQuestions: 'around 2 problems',
        approxMinutes: '90 min',
        focus: 'Two programs — usually one easy, one medium. Any language you are comfortable in.',
      ),
    ],
    tips: 'TCS publishes only the 190-minute time split — question counts are not published, so do not trust any fixed count. For coding, write clean code that compiles; partial logic still scores.',
  ),
  CompanyTestPattern(
    companyId: 'infosys',
    companyName: 'Infosys',
    sections: [
      TestSection(
        name: 'Mathematical Ability',
        approxQuestions: 'around 10 questions',
        approxMinutes: 'around 35 min',
        focus: 'Percentages, time-work, probability, permutations, data interpretation.',
      ),
      TestSection(
        name: 'Logical Reasoning',
        approxQuestions: 'around 15 questions',
        approxMinutes: 'around 25 min',
        focus: 'Puzzles, series, seating, direction sense, syllogisms.',
      ),
      TestSection(
        name: 'Verbal Ability',
        approxQuestions: 'around 20 questions',
        approxMinutes: 'around 20 min',
        focus: 'Reading comprehension, synonyms, sentence correction, one-word substitution.',
      ),
      TestSection(
        name: 'Pseudocode',
        approxQuestions: 'around 5 questions',
        approxMinutes: 'varies by drive',
        focus: 'Tracing short code — reported time is 10 to 30 minutes, sources disagree.',
      ),
      TestSection(
        name: 'Puzzle Solving',
        approxQuestions: 'around 4 questions',
        approxMinutes: 'around 10 min',
        focus: 'Short logic puzzles — quick thinking, not long maths.',
      ),
    ],
    tips: 'SP/DSE candidates take a coding test instead — three problems in about three hours. Some SE drives add an essay round.',
  ),
  CompanyTestPattern(
    companyId: 'wipro',
    companyName: 'Wipro',
    sections: [
      TestSection(
        name: 'Aptitude (Quant + Logical + Verbal)',
        approxQuestions: 'varies by drive',
        approxMinutes: '48 min',
        focus: 'Quant, logical and verbal in one timed block — sources disagree on the count (36 to 50).',
      ),
      TestSection(
        name: 'Written Communication (essay)',
        approxQuestions: '1 essay',
        approxMinutes: '20 min',
        focus: 'One essay of 200–400 words — a clear short paragraph beats a long messy one.',
      ),
      TestSection(
        name: 'Coding',
        approxQuestions: 'around 2 problems',
        approxMinutes: '60 min',
        focus: 'Two programs — arrays, strings and basic logic. Write code that runs.',
      ),
    ],
    tips: 'Turbo is the same test with a higher cut-off and harder coding. WILP is a separate route for BCA/B.Sc. students.',
  ),
  CompanyTestPattern(
    companyId: 'accenture',
    companyName: 'Accenture',
    sections: [
      TestSection(
        name: 'Communication Assessment',
        approxQuestions: 'around 63 questions',
        approxMinutes: '25–35 min',
        focus: 'Six sections of spoken English — pronunciation, fluency, listening. The biggest elimination gate.',
      ),
      TestSection(
        name: 'Cognitive Ability',
        approxQuestions: 'around 50 questions',
        approxMinutes: '35–45 min',
        focus: 'Critical reasoning, abstract reasoning, verbal ability — quick thinking, not deep maths.',
      ),
      TestSection(
        name: 'Technical Assessment',
        approxQuestions: 'around 40 questions',
        approxMinutes: 'around 20–25 min',
        focus: 'Pseudocode, CS fundamentals, MS Office — some drives merge this into the cognitive block.',
      ),
      TestSection(
        name: 'Coding',
        approxQuestions: 'around 2 problems',
        approxMinutes: '45 min',
        focus: 'Two programs — usually strings, arrays and simple logic. Difficulty decides ASE vs Advanced ASE.',
      ),
    ],
    tips: 'The order of communication and cognitive varies by drive, and some drives use a gamified variant instead — check your invite. The communication round is eliminatory.',
  ),
  CompanyTestPattern(
    companyId: 'cognizant',
    companyName: 'Cognizant',
    sections: [
      TestSection(
        name: 'Communication Assessment',
        approxQuestions: 'around 60 questions',
        approxMinutes: 'around 58 min',
        focus: 'Reading sentences, repeating sentences, jumbled sentences, Q&A and story telling.',
      ),
      TestSection(
        name: 'Numerical Ability',
        approxQuestions: 'around 25 questions',
        approxMinutes: 'around 35 min',
        focus: 'Percentages, time-work, probability, series, averages.',
      ),
      TestSection(
        name: 'Logical Reasoning',
        approxQuestions: 'around 35 questions',
        approxMinutes: 'around 45 min',
        focus: 'Series, puzzles, seating, coding-decoding, blood relations.',
      ),
      TestSection(
        name: 'Verbal Ability',
        approxQuestions: 'around 20 questions',
        approxMinutes: 'around 20 min',
        focus: 'Comprehension, synonyms, error spotting, sentence completion.',
      ),
      TestSection(
        name: 'Technical Assessment',
        approxQuestions: 'around 3 questions',
        approxMinutes: 'around 105–120 min',
        focus: 'Cluster-based coding and SQL — Java, Python or C# plus SQL, depending on your cluster.',
      ),
    ],
    tips: 'Your GenC, GenC Pro or GenC Next category is decided after the technical assessment. The 2026 brochure has no separate HR round.',
  ),
  CompanyTestPattern(
    companyId: 'hcltech',
    companyName: 'HCLTech',
    sections: [
      TestSection(
        name: 'Cognitive Test',
        approxQuestions: 'varies by drive',
        approxMinutes: 'around 90 min',
        focus: 'Numerical, verbal and reasoning — HCLTech does not publish the question count.',
      ),
      TestSection(
        name: 'Coding / Technical Test',
        approxQuestions: 'varies by drive',
        approxMinutes: '60–90 min',
        focus: 'Programming and technical questions — only candidates who clear the cognitive test take it.',
      ),
      TestSection(
        name: 'Versant Test',
        approxQuestions: 'spoken + listening',
        approxMinutes: 'varies by drive',
        focus: 'Spoken and listening English — a B1-level score (46–56) is required.',
      ),
    ],
    tips: 'Clear cognitive and coding first — only then do you take Versant. Practise speaking English out loud, not just reading it.',
  ),
  CompanyTestPattern(
    companyId: 'techmahindra',
    companyName: 'Tech Mahindra',
    sections: [
      TestSection(
        name: 'Aptitude',
        approxQuestions: 'around 75 questions',
        approxMinutes: 'around 142 min',
        focus: 'Quant, logical and verbal — the biggest section of the ELQ test.',
      ),
      TestSection(
        name: 'Technical',
        approxQuestions: 'around 26 questions',
        approxMinutes: 'around 65 min',
        focus: '25 technical MCQs plus one coding problem.',
      ),
      TestSection(
        name: 'Communication (English)',
        approxQuestions: 'around 18 questions',
        approxMinutes: 'around 20 min',
        focus: 'English usage and comprehension.',
      ),
      TestSection(
        name: 'Psychometric',
        approxQuestions: 'untimed',
        approxMinutes: 'untimed',
        focus: 'Non-eliminatory personality questions — answer honestly, do not overthink.',
      ),
    ],
    tips: 'Some drives use a different round-wise format instead of ELQ, and negative marking is disputed — check your invite.',
  ),
  CompanyTestPattern(
    companyId: 'capgemini',
    companyName: 'Capgemini',
    sections: [
      TestSection(
        name: 'Technical MCQs + Pseudocode',
        approxQuestions: 'around 40 questions',
        approxMinutes: 'around 40 min',
        focus: 'Programming logic and pseudocode tracing.',
      ),
      TestSection(
        name: 'English Communication',
        approxQuestions: 'around 30 questions',
        approxMinutes: 'around 30 min',
        focus: 'Reading comprehension and English usage.',
      ),
      TestSection(
        name: 'Game-Based Cognitive Test',
        approxQuestions: '4–5 games',
        approxMinutes: 'around 30 min',
        focus: 'Short games testing memory, attention and problem-solving — not MCQs.',
      ),
      TestSection(
        name: 'Behavioural / Power Skills',
        approxQuestions: 'scenario-based',
        approxMinutes: 'around 20–25 min',
        focus: 'Workplace scenarios — no right or wrong answers, be consistent.',
      ),
      TestSection(
        name: 'Coding',
        approxQuestions: 'around 2 problems',
        approxMinutes: 'around 45 min',
        focus: 'Two programs — how many you solve decides your pay band.',
      ),
    ],
    tips: 'Coding may be for the Senior Analyst track only in some drives, and counts differ between sources — check your invite.',
  ),
  CompanyTestPattern(
    companyId: 'deloitte',
    companyName: 'Deloitte',
    sections: [
      TestSection(
        name: 'English / Language Skills',
        approxQuestions: 'around 13 questions',
        approxMinutes: 'shared 90-min clock',
        focus: '10 MCQs plus 3 fill-in-the-blanks.',
      ),
      TestSection(
        name: 'General Aptitude',
        approxQuestions: 'around 22 questions',
        approxMinutes: 'shared 90-min clock',
        focus: 'Quantitative (10) and logical reasoning (12).',
      ),
      TestSection(
        name: 'Computer Fundamentals',
        approxQuestions: 'around 30 questions',
        approxMinutes: 'shared 90-min clock',
        focus: 'Technical MCQs — OS, DBMS, networks and programming basics.',
      ),
      TestSection(
        name: 'Coding',
        approxQuestions: 'around 2 problems',
        approxMinutes: 'around 30 min',
        focus: 'One short problem and one full problem.',
      ),
    ],
    tips: 'The whole test is 90 minutes — per-section timers vary by drive, so watch the shared clock. GD and JAM rounds are dropped from the current process.',
  ),
  CompanyTestPattern(
    companyId: 'ibm',
    companyName: 'IBM',
    sections: [
      TestSection(
        name: 'Online Assessment (varies by role)',
        approxQuestions: 'varies by drive',
        approxMinutes: 'varies by drive',
        focus: 'Coding + English is the most-reported 2025–26 core; cognitive games may or may not appear. Check your test invite.',
      ),
    ],
    tips: 'IBM has no settled test pattern — sources describe three different variants, and the mix changes by role. Do not trust any single fixed pattern.',
  ),
  CompanyTestPattern(
    companyId: 'ltimindtree',
    companyName: 'LTIMindtree',
    sections: [
      TestSection(
        name: 'Quantitative Aptitude',
        approxQuestions: 'around 12 questions',
        approxMinutes: 'around 15 min',
        focus: 'Percentages, ratios, time-work, averages.',
      ),
      TestSection(
        name: 'Logical Reasoning',
        approxQuestions: 'around 12 questions',
        approxMinutes: 'around 15 min',
        focus: 'Series, puzzles, seating, direction sense.',
      ),
      TestSection(
        name: 'English Comprehension',
        approxQuestions: 'around 2–3 questions',
        approxMinutes: 'included in overall time',
        focus: 'Short passages and comprehension.',
      ),
      TestSection(
        name: 'Spoken English (Grammar)',
        approxQuestions: 'around 20 questions',
        approxMinutes: 'around 20 min',
        focus: 'Grammar and spoken-English basics.',
      ),
      TestSection(
        name: 'CS MCQs (Programming, OOP, DS, OS, CN, DBMS, Web)',
        approxQuestions: 'around 60 questions',
        approxMinutes: 'varies by drive',
        focus: 'Two CS sections — these carry the most shortlisting weight.',
      ),
      TestSection(
        name: 'Problem Solving / Critical Thinking',
        approxQuestions: 'around 6–8 questions',
        approxMinutes: 'varies by drive',
        focus: 'Short logic and critical-thinking questions.',
      ),
      TestSection(
        name: 'Coding',
        approxQuestions: 'varies by drive',
        approxMinutes: 'varies by drive',
        focus: 'Some drives include two coding problems; recent drives often do not — check your invite.',
      ),
    ],
    tips: 'Total test time is around 130 minutes. CS MCQs matter most — revise fundamentals before aptitude.',
  ),
  CompanyTestPattern(
    companyId: 'mphasis',
    companyName: 'Mphasis',
    sections: [
      TestSection(
        name: 'Quantitative Aptitude',
        approxQuestions: 'varies by drive',
        approxMinutes: 'varies by drive',
        focus: 'Number systems, HCF/LCM, permutations, probability, time-speed-distance, time and work.',
      ),
      TestSection(
        name: 'Verbal Ability',
        approxQuestions: 'varies by drive',
        approxMinutes: 'varies by drive',
        focus: 'Sentence correction, reading comprehension, fill-in-the-blanks, vocabulary.',
      ),
      TestSection(
        name: 'Logical Reasoning',
        approxQuestions: 'varies by drive',
        approxMinutes: 'varies by drive',
        focus: 'Blood relations, series, syllogisms, coding-decoding, arrangements.',
      ),
      TestSection(
        name: 'Programming Concepts',
        approxQuestions: 'varies by drive',
        approxMinutes: 'varies by drive',
        focus: 'Data structures, algorithms, OOP, output prediction, DBMS/SQL basics.',
      ),
      TestSection(
        name: 'Coding',
        approxQuestions: 'around 2 problems',
        approxMinutes: 'around 45 min',
        focus: 'Only in some drives — check your invite.',
      ),
    ],
    tips: 'AMCAT counts differ between the two main prep sources (about 48 vs 80–100 questions) — practise all four areas and check your invite.',
  ),
  CompanyTestPattern(
    companyId: 'hexaware',
    companyName: 'Hexaware',
    sections: [
      TestSection(
        name: 'Quantitative Aptitude',
        approxQuestions: 'around 20 questions',
        approxMinutes: 'shared 60 min',
        focus: 'Percentages, ratios, time-work, averages — shared clock with logical and verbal.',
      ),
      TestSection(
        name: 'Logical Reasoning',
        approxQuestions: 'around 20 questions',
        approxMinutes: 'shared 60 min',
        focus: 'Series, puzzles, seating, coding-decoding.',
      ),
      TestSection(
        name: 'Verbal Ability / English',
        approxQuestions: 'around 20 questions',
        approxMinutes: 'shared 60 min',
        focus: 'Comprehension, synonyms, error spotting.',
      ),
      TestSection(
        name: 'Pseudocode',
        approxQuestions: 'around 15 questions',
        approxMinutes: 'shared 30 min',
        focus: 'Tracing short code — shared clock with computer fundamentals.',
      ),
      TestSection(
        name: 'Computer Fundamentals',
        approxQuestions: 'around 15 questions',
        approxMinutes: 'shared 30 min',
        focus: 'OS, DBMS, networks and programming basics.',
      ),
      TestSection(
        name: 'Coding (PGET only)',
        approxQuestions: 'around 2–3 problems',
        approxMinutes: 'around 40–90 min',
        focus: 'Easy to medium DSA in C, C++, Java or Python — only for the premium track.',
      ),
    ],
    tips: 'The technical domain carries the highest weight. A SpeechX communication test follows the online test.',
  ),
  CompanyTestPattern(
    companyId: 'persistent',
    companyName: 'Persistent Systems',
    sections: [
      TestSection(
        name: 'CS Fundamentals',
        approxQuestions: 'around 20 questions',
        approxMinutes: 'around 20 min',
        focus: 'Data structures, DBMS, OS, networks, OOP, C/C++/Java.',
      ),
      TestSection(
        name: 'English / Verbal',
        approxQuestions: 'around 12 questions',
        approxMinutes: 'around 15 min',
        focus: 'Comprehension, synonyms, error spotting.',
      ),
      TestSection(
        name: 'Logical Reasoning',
        approxQuestions: 'around 12 questions',
        approxMinutes: 'around 15 min',
        focus: 'Series, puzzles, seating, coding-decoding.',
      ),
      TestSection(
        name: 'Coding (Automata)',
        approxQuestions: 'around 2 problems',
        approxMinutes: 'around 45 min',
        focus: 'Two coding problems — the main filter for the pay slab.',
      ),
      TestSection(
        name: 'Advanced Coding',
        approxQuestions: 'around 2 problems',
        approxMinutes: 'around 60 min',
        focus: 'Two harder problems — top scorers only; clearing this lifts your slab.',
      ),
    ],
    tips: 'A second source reports a 60-question objective test instead of 44 — check your invite. Whether there are one or two technical interviews also varies by drive.',
  ),
  CompanyTestPattern(
    companyId: 'zensar',
    companyName: 'Zensar',
    sections: [
      TestSection(
        name: 'Aptitude + Reasoning',
        approxQuestions: 'around 30 questions',
        approxMinutes: 'around 30 min',
        focus: 'Quant, logical and verbal in one block.',
      ),
      TestSection(
        name: 'Technical MCQ',
        approxQuestions: 'around 20 questions',
        approxMinutes: 'around 20 min',
        focus: 'C/C++, OOP, OS, DBMS, networks — no coding in this version.',
      ),
    ],
    tips: 'Another 2026 source reports a different HirePro test (about 110 minutes) with coding — the two versions conflict, so check your invite before preparing.',
  ),
  CompanyTestPattern(
    companyId: 'coforge',
    companyName: 'Coforge',
    sections: [
      TestSection(
        name: 'Communication (SpeechX)',
        approxQuestions: 'speaking tasks',
        approxMinutes: 'around 30 min',
        focus: 'Read aloud, listen-and-repeat, a one-minute speech and grammar questions.',
      ),
      TestSection(
        name: 'Aptitude',
        approxQuestions: 'varies by drive',
        approxMinutes: 'around 30 min',
        focus: 'Quant, logical, verbal and data interpretation.',
      ),
      TestSection(
        name: 'Technical MCQs',
        approxQuestions: 'varies by drive',
        approxMinutes: 'varies by drive',
        focus: 'OOP, OS, networks, SQL and Python.',
      ),
      TestSection(
        name: 'Coding',
        approxQuestions: 'around 1–2 problems',
        approxMinutes: 'around 25 min',
        focus: 'One problem per one source, two per another — prepare for two.',
      ),
    ],
    tips: 'SpeechX comes first in one source and around the online test in others — its position varies by drive.',
  ),
  CompanyTestPattern(
    companyId: 'virtusa',
    companyName: 'Virtusa',
    sections: [
      TestSection(
        name: 'Technical MCQs',
        approxQuestions: 'around 40–60 questions',
        approxMinutes: 'around 60–75 min',
        focus: 'CS fundamentals — OOP, DBMS, OS, networks, data structures.',
      ),
      TestSection(
        name: 'Coding',
        approxQuestions: 'around 2 problems',
        approxMinutes: 'around 60–90 min',
        focus: 'Two coding problems — the biggest filter.',
      ),
      TestSection(
        name: 'Aptitude (conditional)',
        approxQuestions: 'around 40 questions',
        approxMinutes: 'around 40 min',
        focus: 'Only for select profiles — quant, logical and verbal.',
      ),
    ],
    tips: 'One source reports a different structure with two separate coding rounds — the format varies by track, so check your invite.',
  ),
  CompanyTestPattern(
    companyId: 'birlasoft',
    companyName: 'Birlasoft',
    sections: [
      TestSection(
        name: 'Quantitative Aptitude',
        approxQuestions: 'varies by drive',
        approxMinutes: 'varies by drive',
        focus: 'Percentages, ratios, time-work, averages.',
      ),
      TestSection(
        name: 'Logical Reasoning',
        approxQuestions: 'varies by drive',
        approxMinutes: 'varies by drive',
        focus: 'Series, puzzles, seating, coding-decoding.',
      ),
      TestSection(
        name: 'English / Verbal',
        approxQuestions: 'varies by drive',
        approxMinutes: 'varies by drive',
        focus: 'Comprehension, synonyms, error spotting.',
      ),
      TestSection(
        name: 'Technical MCQs',
        approxQuestions: 'varies by drive',
        approxMinutes: 'varies by drive',
        focus: 'C/Java, OOP, DBMS, SQL, OS.',
      ),
      TestSection(
        name: 'Coding',
        approxQuestions: 'around 1–2 problems',
        approxMinutes: 'varies by drive',
        focus: 'Easy array and string problems — only in some drives.',
      ),
    ],
    tips: 'No source gives a settled question count for Birlasoft — total test time is around 90–120 minutes. One source also reports a flowchart section; treat that as unverified.',
  ),
  CompanyTestPattern(
    companyId: 'nagarro',
    companyName: 'Nagarro',
    sections: [
      TestSection(
        name: 'General Aptitude',
        approxQuestions: 'around 30 questions',
        approxMinutes: 'around 40 min',
        focus: 'Logical, verbal and mathematical reasoning.',
      ),
      TestSection(
        name: 'Technical Test',
        approxQuestions: 'around 20 questions',
        approxMinutes: 'around 20 min',
        focus: 'OS, DSA, SQL, Java, C and networking.',
      ),
      TestSection(
        name: 'Coding Test',
        approxQuestions: 'around 2–3 problems',
        approxMinutes: 'around 75 min',
        focus: 'Two or three coding problems — the biggest time block.',
      ),
      TestSection(
        name: 'Written Test 2 (Coding)',
        approxQuestions: 'around 3–4 problems',
        approxMinutes: 'around 40–90 min',
        focus: 'A second, pure-coding test — sources disagree on the time (40–50 vs 60–90 min).',
      ),
    ],
    tips: 'Two written tests is Nagarro\'s distinctive feature. One source also reports a separate communication round — unverified.',
  ),
  CompanyTestPattern(
    companyId: 'happiestminds',
    companyName: 'Happiest Minds',
    sections: [
      TestSection(
        name: 'Aptitude',
        approxQuestions: 'around 30 questions',
        approxMinutes: 'around 30 min',
        focus: 'Quant, logical and verbal.',
      ),
      TestSection(
        name: 'Technical',
        approxQuestions: 'around 10 questions',
        approxMinutes: 'varies by drive',
        focus: 'DSA and DBMS case-study questions.',
      ),
      TestSection(
        name: 'Coding',
        approxQuestions: 'around 2 problems',
        approxMinutes: 'around 50 min',
        focus: 'Arrays, strings and hashing — topological sort is repeatedly reported.',
      ),
    ],
    tips: 'No source gives a verified question count for Happiest Minds — treat these as reported, and check your invite.',
  ),
];
