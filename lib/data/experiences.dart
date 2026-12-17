// Company-wise interview process guides.
//
// Honesty note: these describe how each company's fresher hiring process
// USUALLY works, based on widely-known public process structure. They are
// guides, not guarantees — the exact round order and count can vary by
// hiring drive and role (for example TCS Ninja vs Digital, or Infosys SP
// vs DSE). // No named people, quotes, salaries or cutoffs are used here.
// Round data verified against 2024–2026 sources (Dec 2026); where sources
// disagreed, the app shows the conditional note instead of a single total.
// Every questionId refers to a real question in lib/data/question_bank.dart.

class InterviewRound {
  const InterviewRound({required this.name, required this.description, required this.questionIds, required this.tips});
  final String name;
  final String description;
  final List<String> questionIds;
  final String tips;
}

class CompanyExperience {
  const CompanyExperience({required this.companyId, required this.companyName, required this.role, required this.rounds});
  final String companyId;
  final String companyName;
  final String role;
  final List<InterviewRound> rounds;
}

const companyExperiences = <CompanyExperience>[
  CompanyExperience(
    companyId: 'tcs',
    companyName: 'TCS',
    role: 'Software Engineer / Fresher',
    rounds: [
      InterviewRound(
        name: 'Online test (NQT)',
        description: 'Aptitude, reasoning, verbal ability and coding in timed sections — your score decides the Ninja, Digital or Prime track.',
        questionIds: ['q175', 'q178', 'q235', 'q242'],
        tips: 'Practise easy coding problems first — the test rewards speed on simple questions more than one hard solution.',
      ),
      InterviewRound(
        name: 'Technical interview',
        description: 'CS fundamentals — OOP, DBMS, OS, networks — plus your project and one or two coding questions on the spot.',
        questionIds: ['q61', 'q62', 'q132', 'q245'],
        tips: 'Know your resume project end to end — most questions start from what you wrote there.',
      ),
      InterviewRound(
        name: 'Managerial round',
        description: 'Scenario and past-experience questions — how you handle deadlines, conflicts and unfamiliar work. Only for some candidates and tracks.',
        questionIds: ['q24', 'q31', 'q403'],
        tips: 'Answer with a real example from college or a project, not a textbook definition.',
      ),
      InterviewRound(
        name: 'HR round',
        description: 'Fit, relocation, shift flexibility and the service agreement — short, but it decides the offer.',
        questionIds: ['q1', 'q7', 'q10', 'q11'],
        tips: 'Read the offer terms before agreeing to anything in the room — especially a bond.',
      ),
    ],
  ),
  CompanyExperience(
    companyId: 'infosys',
    companyName: 'Infosys',
    role: 'Software Engineer / Fresher',
    rounds: [
      InterviewRound(
        name: 'Online assessment',
        description: 'Aptitude, reasoning, verbal, pseudocode and puzzles for SE; a coding test of three problems for SP/DSE.',
        questionIds: ['q178', 'q201', 'q237'],
        tips: 'Keep one easy coding pattern (arrays, strings) fully ready — it shows up often.',
      ),
      InterviewRound(
        name: 'Technical interview',
        description: 'Core subjects and your project, with follow-ups on whatever you claim on your resume.',
        questionIds: ['q21', 'q97', 'q101', 'q160'],
        tips: 'If you mention a language on your resume, be ready for its hardest basic question.',
      ),
      InterviewRound(
        name: 'HR round',
        description: 'Why Infosys, your strengths, salary expectations and joining details.',
        questionIds: ['q4', 'q5', 'q427', 'q454'],
        tips: 'Research the company before this round — "what do you know about us" is almost always asked.',
      ),
    ],
  ),
  CompanyExperience(
    companyId: 'wipro',
    companyName: 'Wipro',
    role: 'Software Engineer / Fresher',
    rounds: [
      InterviewRound(
        name: 'Online assessment',
        description: 'Aptitude, verbal ability, a short essay and coding — the essay is a real section, do not skip it.',
        questionIds: ['q176', 'q189', 'q240'],
        tips: 'Do not leave the essay blank — a clear short paragraph beats a long messy one.',
      ),
      InterviewRound(
        name: 'Technical interview',
        description: 'Programming basics, data structures and OS, plus questions on your project.',
        questionIds: ['q63', 'q83', 'q138', 'q276'],
        tips: 'Explain your code out loud while you write it — interviewers grade thinking, not just the answer.',
      ),
      InterviewRound(
        name: 'HR round',
        description: 'Career goals, expectations, relocation and the bond — the final check before the offer.',
        questionIds: ['q6', 'q13', 'q418', 'q456'],
        tips: 'Have one honest question ready to ask them — it shows you are serious about the role.',
      ),
    ],
  ),
  CompanyExperience(
    companyId: 'accenture',
    companyName: 'Accenture',
    role: 'Software Engineer / Fresher',
    rounds: [
      InterviewRound(
        name: 'Communication + cognitive assessments',
        description: 'Spoken English, then cognitive ability — or the other way round; the order varies by drive. A short technical MCQ section sits in the same sitting.',
        questionIds: ['q1', 'q14', 'q238'],
        tips: 'Speak clearly, not fast — the communication round is eliminatory. In the cognitive section, accuracy beats attempts.',
      ),
      InterviewRound(
        name: 'Coding round',
        description: 'Two coding problems in 45 minutes — how well you do decides the ASE or Advanced ASE track.',
        questionIds: ['q175', 'q178', 'q182'],
        tips: 'Two problems, one sitting — solve the easy one fully first, then attempt the second.',
      ),
      InterviewRound(
        name: 'Technical interview',
        description: 'OOP, Java or Python, DBMS and SQL, plus your project and how you would approach a problem.',
        questionIds: ['q65', 'q99', 'q266', 'q306'],
        tips: 'Revise one SQL pattern (second-highest salary, joins) from memory before the interview.',
      ),
      InterviewRound(
        name: 'HR round',
        description: 'Why Accenture, why this role, and whether you would pick a fresher over someone experienced.',
        questionIds: ['q7', 'q19', 'q430', 'q452'],
        tips: 'Keep your "why this company" answer specific — mention something real about their work, not generic praise.',
      ),
    ],
  ),
  CompanyExperience(
    companyId: 'cognizant',
    companyName: 'Cognizant',
    role: 'Software Engineer / Fresher',
    rounds: [
      InterviewRound(
        name: 'Communication assessment',
        description: 'Spoken and written English — the first round of the 2026 campus process.',
        questionIds: ['q1', 'q14', 'q416'],
        tips: 'Practise reading aloud and answering short spoken questions clearly.',
      ),
      InterviewRound(
        name: 'Aptitude assessment',
        description: 'Numerical, logical and verbal questions — the second online round.',
        questionIds: ['q235', 'q238', 'q242'],
        tips: 'Quant and logical carry the most questions — build speed there first.',
      ),
      InterviewRound(
        name: 'Technical assessment',
        description: 'Cluster-based coding and SQL — your category (GenC, GenC Pro or GenC Next) is decided after this.',
        questionIds: ['q175', 'q178', 'q266'],
        tips: 'Three cluster-based questions — practise SQL and your main language together.',
      ),
      InterviewRound(
        name: 'Technical interview',
        description: 'Projects, programming and fundamentals, in person — the 2026 brochure has no separate HR round after this.',
        questionIds: ['q44', 'q51', 'q146', 'q25'],
        tips: 'Revise pointers and collections the morning of the interview — they come up in almost every round.',
      ),
    ],
  ),
  CompanyExperience(
    companyId: 'hcltech',
    companyName: 'HCLTech',
    role: 'Software Engineer / Fresher',
    rounds: [
      InterviewRound(
        name: 'Cognitive test',
        description: 'Numerical, verbal and reasoning questions under a timer — the first filter.',
        questionIds: ['q235', 'q238', 'q240'],
        tips: 'Practise timed aptitude sets — the cognitive test is mostly about speed, not hard maths.',
      ),
      InterviewRound(
        name: 'Coding / Technical test',
        description: 'One or two coding problems plus technical MCQs, depending on the drive.',
        questionIds: ['q175', 'q178', 'q181'],
        tips: 'Write code that compiles — a working easy solution beats a half-written hard one.',
      ),
      InterviewRound(
        name: 'Versant test',
        description: 'Spoken and listening English, scored automatically — you need a B1-level score to pass.',
        questionIds: ['q1', 'q14', 'q416'],
        tips: 'Speak slowly and clearly; the test grades pronunciation and fluency, not fancy words.',
      ),
      InterviewRound(
        name: 'Technical interview',
        description: 'CS fundamentals, data structures and your project, with follow-ups on what you claim.',
        questionIds: ['q61', 'q132', 'q21'],
        tips: 'Know your project end to end — most questions start from what you wrote there.',
      ),
      InterviewRound(
        name: 'HR interview',
        description: 'Fit, motivation, relocation and shift flexibility — the final check.',
        questionIds: ['q4', 'q7', 'q10'],
        tips: 'Be clear about relocation and shifts — hesitating here can cost the offer.',
      ),
    ],
  ),
  CompanyExperience(
    companyId: 'techmahindra',
    companyName: 'Tech Mahindra',
    role: 'Software Engineer / Fresher',
    rounds: [
      InterviewRound(
        name: 'ELQ online test',
        description: 'Aptitude, technical MCQs and a coding problem, plus an English section — the heaviest elimination round.',
        questionIds: ['q178', 'q201', 'q237'],
        tips: 'Aptitude is the biggest section — do it first in practice, coding second.',
      ),
      InterviewRound(
        name: 'Story-writing exercise',
        description: 'A short picture-based story, written right after the test — it checks written communication.',
        questionIds: ['q416', 'q1', 'q14'],
        tips: 'Keep it simple: a clear beginning, middle and end beats fancy vocabulary.',
      ),
      InterviewRound(
        name: 'Technical interview',
        description: 'Data structures, OS, DBMS, networks and C/C++/Java output tracing, plus your project.',
        questionIds: ['q63', 'q97', 'q276'],
        tips: 'Practise tracing short code snippets by hand — output questions come up a lot here.',
      ),
      InterviewRound(
        name: 'HR interview',
        description: 'Communication, fit, relocation and shifts.',
        questionIds: ['q7', 'q13', 'q418'],
        tips: 'Have one honest question ready to ask them.',
      ),
    ],
  ),
  CompanyExperience(
    companyId: 'capgemini',
    companyName: 'Capgemini',
    role: 'Software Engineer / Fresher',
    rounds: [
      InterviewRound(
        name: 'Exceller online assessment',
        description: 'Technical MCQs and pseudocode, English, game-based cognitive tests and behavioural questions.',
        questionIds: ['q61', 'q83', 'q238'],
        tips: 'The games test quick thinking, not knowledge — stay calm and keep moving.',
      ),
      InterviewRound(
        name: 'Coding assessment',
        description: 'Two coding problems — how many you solve decides your pay band, so both matter.',
        questionIds: ['q175', 'q178', 'q182'],
        tips: 'Aim to solve both — even a partial second solution can lift your band.',
      ),
      InterviewRound(
        name: 'Technical interview',
        description: 'OOP, your chosen language, DBMS/SQL, OS and DSA, plus your project.',
        questionIds: ['q62', 'q99', 'q266'],
        tips: 'Revise one SQL pattern and one OOP concept from memory before the interview.',
      ),
      InterviewRound(
        name: 'HR interview',
        description: 'Fit, relocation, goals and the offer.',
        questionIds: ['q4', 'q7', 'q456'],
        tips: 'Keep your "why this company" answer specific.',
      ),
    ],
  ),
  CompanyExperience(
    companyId: 'deloitte',
    companyName: 'Deloitte',
    role: 'Software Engineer / Fresher',
    rounds: [
      InterviewRound(
        name: 'Online assessment (NLA)',
        description: 'English, aptitude, computer fundamentals and two coding problems in about 90 minutes.',
        questionIds: ['q178', 'q201', 'q237'],
        tips: 'Coding is only two problems — do the MCQs first, then give coding its full time.',
      ),
      InterviewRound(
        name: 'Versant test (some drives)',
        description: 'Spoken English, automated scoring — only on some drives.',
        questionIds: ['q1', 'q14', 'q416'],
        tips: 'Speak slowly and finish your sentences.',
      ),
      InterviewRound(
        name: 'Technical + HR interview',
        description: 'Usually one combined round: your project, CS basics and SQL, plus fit and relocation.',
        questionIds: ['q21', 'q97', 'q427'],
        tips: 'Project first, then basics — know one project story cold.',
      ),
    ],
  ),
  CompanyExperience(
    companyId: 'ibm',
    companyName: 'IBM',
    role: 'Software Engineer / Fresher',
    rounds: [
      InterviewRound(
        name: 'Online assessment',
        description: 'Coding and English are the most-reported core; the exact mix changes by role and drive.',
        questionIds: ['q178', 'q184', 'q200'],
        tips: 'Practise two medium coding problems and short English passages — check your invite for the exact format.',
      ),
      InterviewRound(
        name: 'Technical interview',
        description: 'Project, DSA, OS and networking, with short coding for technology roles.',
        questionIds: ['q61', 'q132', 'q160'],
        tips: 'Be ready to code on the spot — even a small problem, explained out loud.',
      ),
      InterviewRound(
        name: 'HR interview',
        description: 'Fit, communication, motivation and joining details.',
        questionIds: ['q4', 'q7', 'q13'],
        tips: 'Keep answers short and specific.',
      ),
    ],
  ),
  CompanyExperience(
    companyId: 'ltimindtree',
    companyName: 'LTIMindtree',
    role: 'Software Engineer / Fresher',
    rounds: [
      InterviewRound(
        name: 'Online assessment (WeCP)',
        description: 'CS-heavy: programming, OOP, data structures, OS, networks and DBMS, plus aptitude and spoken English.',
        questionIds: ['q61', 'q132', 'q243'],
        tips: 'CS MCQs carry the most shortlisting weight — revise fundamentals before aptitude.',
      ),
      InterviewRound(
        name: 'Technical interview',
        description: 'OOP, DBMS, OS, DSA and your project, with one simple coding or SQL question.',
        questionIds: ['q62', 'q99', 'q266'],
        tips: 'One clean SQL query and one OOP answer, done well, is usually enough.',
      ),
      InterviewRound(
        name: 'HR interview',
        description: 'Communication, why LTIMindtree, relocation and shifts.',
        questionIds: ['q1', 'q7', 'q10'],
        tips: 'Short, honest answers work best here.',
      ),
    ],
  ),
  CompanyExperience(
    companyId: 'mphasis',
    companyName: 'Mphasis',
    role: 'Software Engineer / Fresher',
    rounds: [
      InterviewRound(
        name: 'AMCAT online test',
        description: 'Aptitude, verbal, logical reasoning and programming concepts — sometimes with a coding section.',
        questionIds: ['q178', 'q193', 'q237'],
        tips: 'Programming concepts matter as much as aptitude here — revise DS and OOP basics too. Some drives add a group discussion or a Versant spoken-English check — check your invite.',
      ),
      InterviewRound(
        name: 'Technical interview',
        description: 'Programming, OOP, DBMS and your project.',
        questionIds: ['q61', 'q83', 'q243'],
        tips: 'Explain your code out loud while you write it.',
      ),
      InterviewRound(
        name: 'HR interview',
        description: 'Fit, the training agreement, relocation and joining details.',
        questionIds: ['q6', 'q13', 'q11'],
        tips: 'Read the bond terms before agreeing to anything in the room.',
      ),
    ],
  ),
  CompanyExperience(
    companyId: 'hexaware',
    companyName: 'Hexaware',
    role: 'Software Engineer / Fresher',
    rounds: [
      InterviewRound(
        name: 'Online aptitude + domain test',
        description: 'Quant, logical, verbal plus pseudocode and computer fundamentals — the domain part carries the most weight.',
        questionIds: ['q61', 'q132', 'q243'],
        tips: 'Do not neglect the technical domain section — it decides shortlisting.',
      ),
      InterviewRound(
        name: 'Coding assessment (PGET only)',
        description: 'Two or three coding problems for the premium track.',
        questionIds: ['q175', 'q178', 'q182'],
        tips: 'Only for PGET — but if you clear it, the offer band is higher.',
      ),
      InterviewRound(
        name: 'Communication assessment (SpeechX)',
        description: 'AI-graded spoken English.',
        questionIds: ['q1', 'q14', 'q416'],
        tips: 'Practise reading aloud and speaking for a minute on a topic.',
      ),
      InterviewRound(
        name: 'Technical interview',
        description: 'Programming fundamentals, OOP, DBMS and your project.',
        questionIds: ['q62', 'q99', 'q21'],
        tips: 'Know one language deeply rather than three shallowly.',
      ),
      InterviewRound(
        name: 'HR interview',
        description: 'Fit, relocation and background.',
        questionIds: ['q4', 'q7', 'q418'],
        tips: 'Short, honest answers.',
      ),
    ],
  ),
  CompanyExperience(
    companyId: 'persistent',
    companyName: 'Persistent Systems',
    role: 'Software Engineer / Fresher',
    rounds: [
      InterviewRound(
        name: 'Objective online test',
        description: 'CS fundamentals, English and logical reasoning — short and timed.',
        questionIds: ['q61', 'q132', 'q243'],
        tips: 'CS fundamentals are the biggest section — revise DS, DBMS, OS and OOP first.',
      ),
      InterviewRound(
        name: 'Coding (Automata)',
        description: 'Two coding problems in 45 minutes.',
        questionIds: ['q175', 'q178', 'q200'],
        tips: 'Practise two medium array/string problems under a timer.',
      ),
      InterviewRound(
        name: 'Advanced coding (top scorers only)',
        description: 'Two harder problems — clearing this lifts your pay slab.',
        questionIds: ['q195', 'q201', 'q203'],
        tips: 'Only the top scorers reach this round — treat the first coding round as the qualifier.',
      ),
      InterviewRound(
        name: 'Technical interview 1',
        description: 'Core subjects and your project.',
        questionIds: ['q62', 'q99', 'q266'],
        tips: 'Expect follow-ups on whatever you claim on your resume.',
      ),
      InterviewRound(
        name: 'Technical interview 2',
        description: 'A second, deeper technical round in the tiered process.',
        questionIds: ['q97', 'q101', 'q160'],
        tips: 'Deeper DSA and system basics — revise trees, graphs and SQL joins.',
      ),
      InterviewRound(
        name: 'HR interview',
        description: 'Fit, motivation and joining details.',
        questionIds: ['q4', 'q7', 'q13'],
        tips: 'Keep it short and specific.',
      ),
    ],
  ),
  CompanyExperience(
    companyId: 'zensar',
    companyName: 'Zensar',
    role: 'Software Engineer / Fresher',
    rounds: [
      InterviewRound(
        name: 'Online test',
        description: 'Aptitude, reasoning and technical MCQs — some drives include coding instead.',
        questionIds: ['q61', 'q132', 'q238'],
        tips: 'Two 2026 sources describe different tests, so check your invite — one has coding, the other does not.',
      ),
      InterviewRound(
        name: 'Technical interview',
        description: 'C/C++/Java/Python, OOP, DBMS/SQL, OS and your project.',
        questionIds: ['q62', 'q99', 'q245'],
        tips: 'Know your project and one language well.',
      ),
      InterviewRound(
        name: 'HR interview',
        description: 'Fit, relocation, shifts and bond or training terms.',
        questionIds: ['q6', 'q10', 'q11'],
        tips: 'Ask about the training terms before you agree.',
      ),
    ],
  ),
  CompanyExperience(
    companyId: 'coforge',
    companyName: 'Coforge',
    role: 'Software Engineer / Fresher',
    rounds: [
      InterviewRound(
        name: 'Communication assessment (SpeechX)',
        description: 'Read aloud, listen-and-repeat, a one-minute speech and grammar questions.',
        questionIds: ['q1', 'q14', 'q416'],
        tips: 'Its position in the process varies by drive — practise speaking early anyway.',
      ),
      InterviewRound(
        name: 'Online assessment',
        description: 'Aptitude, technical MCQs and one or two coding questions.',
        questionIds: ['q178', 'q182', 'q237'],
        tips: 'Coding count differs between sources — prepare for two, hope for one.',
      ),
      InterviewRound(
        name: 'Technical interview',
        description: 'Projects, DBMS/SQL, OOP, data structures and a small coding task.',
        questionIds: ['q21', 'q99', 'q266'],
        tips: 'Revise joins and one data structure deeply.',
      ),
      InterviewRound(
        name: 'Managerial / HR interview',
        description: 'Managerial and HR are sometimes one round, sometimes two.',
        questionIds: ['q403', 'q7', 'q13'],
        tips: 'Situational answers with a real example work in both.',
      ),
    ],
  ),
  CompanyExperience(
    companyId: 'virtusa',
    companyName: 'Virtusa',
    role: 'Software Engineer / Fresher',
    rounds: [
      InterviewRound(
        name: 'Online test',
        description: 'Technical MCQs, two coding problems and, for some profiles, an aptitude section.',
        questionIds: ['q175', 'q178', 'q200'],
        tips: 'Coding is the biggest filter — two problems, so manage your time across both.',
      ),
      InterviewRound(
        name: 'Technical interview 1',
        description: 'Projects, OOP, SQL and DSA.',
        questionIds: ['q21', 'q62', 'q132'],
        tips: 'Explain your project choices — why you built it that way.',
      ),
      InterviewRound(
        name: 'Technical interview 2 / Group discussion',
        description: 'A second technical round or a group discussion, only in some drives.',
        questionIds: ['q97', 'q160', 'q403'],
        tips: 'Not every drive has this round — check your invite.',
      ),
      InterviewRound(
        name: 'HR interview',
        description: 'Cultural fit, career goals, relocation and the service agreement.',
        questionIds: ['q4', 'q6', 'q11'],
        tips: 'Read the agreement terms before agreeing.',
      ),
    ],
  ),
  CompanyExperience(
    companyId: 'birlasoft',
    companyName: 'Birlasoft',
    role: 'Software Engineer / Fresher',
    rounds: [
      InterviewRound(
        name: 'Online assessment',
        description: 'Aptitude, logical reasoning, English, technical MCQs and sometimes easy coding.',
        questionIds: ['q175', 'q179', 'q237'],
        tips: 'No source gives a settled question count — cover all five areas lightly.',
      ),
      InterviewRound(
        name: 'Technical interview',
        description: 'OOP, DBMS/SQL, OS and networks, your project, and one or two easy coding or logic questions.',
        questionIds: ['q61', 'q243', 'q276'],
        tips: 'Easy coding means arrays and strings — keep those sharp.',
      ),
      InterviewRound(
        name: 'HR / Managerial round',
        description: 'Communication, relocation and shift flexibility, five-year plan and values.',
        questionIds: ['q1', 'q6', 'q10'],
        tips: 'Short, honest answers.',
      ),
    ],
  ),
  CompanyExperience(
    companyId: 'nagarro',
    companyName: 'Nagarro',
    role: 'Software Engineer / Fresher',
    rounds: [
      InterviewRound(
        name: 'Written test 1',
        description: 'General aptitude, technical MCQs and two or three coding problems.',
        questionIds: ['q178', 'q182', 'q237'],
        tips: 'Coding carries the most time — do aptitude fast, then focus on code.',
      ),
      InterviewRound(
        name: 'Written test 2 (coding)',
        description: 'Three or four medium coding problems, sometimes on-site.',
        questionIds: ['q195', 'q200', 'q201'],
        tips: 'Practise medium array/string problems — and be ready to optimise them later in the interview.',
      ),
      InterviewRound(
        name: 'Technical interview',
        description: 'Optimise your earlier code, live DSA, Java/OOP, DBMS/SQL and projects.',
        questionIds: ['q132', 'q160', 'q266'],
        tips: 'They will ask you to improve the code you wrote in the test — remember your approach.',
      ),
      InterviewRound(
        name: 'HR interview',
        description: 'Background, why Nagarro, relocation and five-year plan.',
        questionIds: ['q1', 'q6', 'q7'],
        tips: 'Know one real reason you want Nagarro, not a generic line.',
      ),
    ],
  ),
  CompanyExperience(
    companyId: 'happiestminds',
    companyName: 'Happiest Minds',
    role: 'Software Engineer / Fresher',
    rounds: [
      InterviewRound(
        name: 'Online assessment',
        description: 'Aptitude, reasoning and verbal, plus technical MCQs and two coding problems.',
        questionIds: ['q175', 'q178', 'q237'],
        tips: 'No source gives a verified question count — cover aptitude and coding evenly.',
      ),
      InterviewRound(
        name: 'Technical interview',
        description: 'DSA basics, DBMS, OS, OOP and a project deep-dive, with live coding.',
        questionIds: ['q61', 'q132', 'q245'],
        tips: 'Arrays, strings, linked lists and SQL joins — the usual four.',
      ),
      InterviewRound(
        name: 'Managerial interview (some drives)',
        description: 'Situational questions and career goals — only on some drives.',
        questionIds: ['q403', 'q412', 'q449'],
        tips: 'STAR stories from real experience work best here.',
      ),
      InterviewRound(
        name: 'HR interview',
        description: 'Fit, communication, relocation and motivation.',
        questionIds: ['q4', 'q7', 'q13'],
        tips: 'Short, honest answers.',
      ),
    ],
  ),
];
