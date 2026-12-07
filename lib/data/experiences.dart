// Company-wise interview process guides.
//
// Honesty note: these describe how each company's fresher hiring process
// USUALLY works, based on widely-known public process structure. They are
// guides, not guarantees — the exact round order and count can vary by
// hiring drive and role (for example TCS Ninja vs Digital, or Infosys SP
// vs DSE). No named people, quotes, salaries or cutoffs are used here.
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
        description: 'Aptitude, reasoning, verbal ability and basic coding — the screening round, usually split into timed sections.',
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
        description: 'Scenario and past-experience questions — how you handle deadlines, conflicts and unfamiliar work.',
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
        description: 'Aptitude and reasoning plus technical MCQs and a coding question or two, depending on the role.',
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
        description: 'Aptitude, verbal ability and coding, sometimes with a short written essay section.',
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
        name: 'Cognitive & coding test',
        description: 'Aptitude, logical reasoning and verbal ability, followed by coding questions.',
        questionIds: ['q179', 'q190', 'q238'],
        tips: 'Practise with a timer — the cognitive section is usually the tightest on time.',
      ),
      InterviewRound(
        name: 'Communication assessment',
        description: 'Spoken English — short prompts you answer on the spot, sometimes recorded.',
        questionIds: ['q1', 'q14', 'q416'],
        tips: 'Speak slowly and finish your sentences — clarity matters more than fancy words.',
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
        name: 'Online assessment',
        description: 'Aptitude and coding questions — the first filter for most fresher drives.',
        questionIds: ['q182', 'q193', 'q241'],
        tips: 'Start with the questions you know — do not get stuck on one puzzle early.',
      ),
      InterviewRound(
        name: 'Technical interview',
        description: 'C/C++ or Java basics, data structures and your project, with a small coding task sometimes.',
        questionIds: ['q44', 'q51', 'q146', 'q25'],
        tips: 'Revise pointers and collections the morning of the interview — they come up in almost every round.',
      ),
      InterviewRound(
        name: 'HR round',
        description: 'Resume walkthrough, fit questions, your first-30-days plan and joining details.',
        questionIds: ['q2', 'q12', 'q435', 'q449'],
        tips: 'Walk through your resume in 60 seconds — practise it out loud once before the round.',
      ),
    ],
  ),
];
