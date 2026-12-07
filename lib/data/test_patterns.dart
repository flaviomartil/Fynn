// Company written-test patterns: the typical structure of each company's
// fresher online test, in section order. Every figure is APPROXIMATE —
// section counts and timings change by drive, role and year, and no cutoffs
// or marks are stated anywhere. Disclaimer (also shown on screen):
// "Typical pattern — it changes by drive and role, check the official test invite."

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
        approxMinutes: 'around 25 min',
        focus: 'Percentages, ratios, time-speed-distance, profit-loss, averages. TCS publishes only the time split, not the question count.',
      ),
      TestSection(
        name: 'Verbal Ability',
        approxQuestions: 'varies by drive',
        approxMinutes: 'around 25 min',
        focus: 'Reading comprehension, synonyms, sentence completion, error spotting.',
      ),
      TestSection(
        name: 'Reasoning Ability',
        approxQuestions: 'varies by drive',
        approxMinutes: 'around 25 min',
        focus: 'Series, blood relations, seating, coding-decoding, syllogisms.',
      ),
      TestSection(
        name: 'Coding',
        approxQuestions: 'around 2 problems',
        approxMinutes: 'around 90 min',
        focus: 'Two programs — usually one easy, one medium. Any language you are comfortable in.',
      ),
    ],
    tips: 'For coding, write clean code that compiles; partial logic still scores. A strong coding score can move you to the Digital track.',
  ),
  CompanyTestPattern(
    companyId: 'infosys',
    companyName: 'Infosys',
    sections: [
      TestSection(
        name: 'Reasoning',
        approxQuestions: 'around 15 questions',
        approxMinutes: 'around 25 min',
        focus: 'Puzzles, series, seating, direction sense, syllogisms.',
      ),
      TestSection(
        name: 'Mathematical Ability',
        approxQuestions: 'around 10 questions',
        approxMinutes: 'around 35 min',
        focus: 'Percentages, time-work, probability, permutations, data interpretation.',
      ),
      TestSection(
        name: 'Verbal Ability',
        approxQuestions: 'around 20 questions',
        approxMinutes: 'around 20 min',
        focus: 'Reading comprehension, synonyms, sentence correction, one-word substitution.',
      ),
    ],
    tips: 'SP/DSE candidates take a coding test instead — three problems in about three hours.',
  ),
  CompanyTestPattern(
    companyId: 'wipro',
    companyName: 'Wipro',
    sections: [
      TestSection(
        name: 'Verbal Ability',
        approxQuestions: 'around 16 questions',
        approxMinutes: 'part of a 48 min block',
        focus: 'Reading comprehension, synonyms, sentence correction, error spotting.',
      ),
      TestSection(
        name: 'Quantitative Aptitude',
        approxQuestions: 'around 16 questions',
        approxMinutes: 'part of a 48 min block',
        focus: 'Percentages, time-work, series, probability, averages.',
      ),
      TestSection(
        name: 'Logical Reasoning',
        approxQuestions: 'around 14 questions',
        approxMinutes: 'part of a 48 min block',
        focus: 'Series, seating, coding-decoding, blood relations, syllogisms.',
      ),
      TestSection(
        name: 'Coding',
        approxQuestions: 'around 2 problems',
        approxMinutes: 'around 60 min',
        focus: 'Two programs — arrays, strings and basic logic. Write code that runs.',
      ),
    ],
    tips: 'Turbo is the same test with a higher cut-off and harder coding. Some drives add a short essay round.',
  ),
  CompanyTestPattern(
    companyId: 'accenture',
    companyName: 'Accenture',
    sections: [
      TestSection(
        name: 'Cognitive Ability',
        approxQuestions: 'around 50 questions',
        approxMinutes: 'around 35–45 min',
        focus: 'Critical reasoning, abstract reasoning, verbal ability — quick thinking, not deep maths.',
      ),
      TestSection(
        name: 'Coding',
        approxQuestions: 'around 2 problems',
        approxMinutes: 'around 45 min',
        focus: 'Two programs — usually strings, arrays and simple logic. Difficulty decides ASE vs Advanced ASE.',
      ),
      TestSection(
        name: 'Communication Assessment',
        approxQuestions: 'around 63 questions',
        approxMinutes: 'around 25–35 min',
        focus: 'Spoken English — pronunciation, fluency, listening. The biggest elimination gate.',
      ),
    ],
    tips: 'The communication round is eliminatory — practise speaking clearly, not just fast. The order of communication and cognitive varies by drive.',
  ),
  CompanyTestPattern(
    companyId: 'cognizant',
    companyName: 'Cognizant',
    sections: [
      TestSection(
        name: 'Quantitative Aptitude',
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
        name: 'English',
        approxQuestions: 'around 20 questions',
        approxMinutes: 'around 20 min',
        focus: 'Comprehension, synonyms, error spotting, sentence completion.',
      ),
      TestSection(
        name: 'Coding',
        approxQuestions: 'around 3 questions',
        approxMinutes: 'around 105–120 min',
        focus: 'Cluster-based coding and SQL — Java, Python or C# plus SQL, depending on your cluster.',
      ),
    ],
    tips: 'Your GenC, GenC Pro or GenC Next category is decided after the technical assessment.',
  ),
];
