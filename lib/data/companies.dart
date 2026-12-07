// Company-wise prep sets: curated question ids from the bank, matched to
// how each company actually interviews freshers. No company-specific
// questions were invented — every id below is a real question in
// lib/data/question_bank.dart.

class CompanyPrep {
  const CompanyPrep({required this.id, required this.name, required this.tagline, required this.questionIds});
  final String id;
  final String name;
  final String tagline;
  final List<String> questionIds;
}

const companyPreps = <CompanyPrep>[
  CompanyPrep(
    id: 'tcs',
    name: 'TCS',
    tagline: 'HR-heavy — clear basics in C and OOP, a few puzzles, honest HR answers.',
    questionIds: [
      'q1', // Tell me about yourself.
      'q4', // Why should we hire you?
      'q5', // Strengths and weaknesses.
      'q6', // Where do you see yourself in five years?
      'q7', // Why do you want to join our company?
      'q44', // C vs C++.
      'q61', // What is OOP?
      'q62', // Four pillars of OOP.
      'q132', // What is a data structure?
      'q175', // Reverse an array.
      'q176', // Check if a string is a palindrome.
      'q178', // Two Sum.
      'q235', // 8 balls, one heavier.
      'q237', // 3- and 5-litre jugs.
      'q427', // What do you know about our company?
    ],
  ),
  CompanyPrep(
    id: 'infosys',
    name: 'Infosys',
    tagline: 'Logical puzzles and reasoning matter here — plus clean OOP and Python basics.',
    questionIds: [
      'q1', // Tell me about yourself.
      'q3', // Why do you want to become a software developer?
      'q61', // What is OOP?
      'q83', // Python's key features.
      'q84', // List vs tuple vs set vs dictionary.
      'q132', // What is a data structure?
      'q133', // Big-O, Big-Theta, Big-Omega.
      'q235', // 8 balls, one heavier.
      'q236', // Two ropes, measure 45 minutes.
      'q238', // 100 doors puzzle.
      'q239', // Wolf, goat, and cabbage.
      'q240', // Clock hands overlap in 12 hours.
      'q241', // Mislabelled fruit boxes.
      'q242', // Handshakes among 10 people.
      'q427', // What do you know about our company?
    ],
  ),
  CompanyPrep(
    id: 'wipro',
    name: 'Wipro',
    tagline: 'HR-first interviews — know your resume, C basics, DBMS and OS fundamentals.',
    questionIds: [
      'q1', // Tell me about yourself.
      'q2', // Walk me through your resume.
      'q7', // Why do you want to join our company?
      'q21', // Explain your best project.
      'q44', // C vs C++.
      'q49', // Stack memory vs heap memory.
      'q61', // What is OOP?
      'q243', // DBMS vs RDBMS.
      'q245', // Normalization: 1NF, 2NF, 3NF, BCNF.
      'q276', // What is an operating system?
      'q278', // Process vs program vs thread.
      'q304', // OSI model, all seven layers.
      'q307', // TCP vs UDP.
      'q427', // What do you know about our company?
      'q452', // Why hire a fresher over someone experienced?
    ],
  ),
  CompanyPrep(
    id: 'accenture',
    name: 'Accenture',
    tagline: 'Communication and situational questions — STAR stories from your real experience.',
    questionIds: [
      'q1', // Tell me about yourself.
      'q4', // Why should we hire you?
      'q16', // Something about yourself not on your resume.
      'q401', // Tell me about a time you failed.
      'q402', // Conflict in your team.
      'q403', // Worked under a tight deadline.
      'q404', // Showed leadership.
      'q407', // Handle criticism or negative feedback.
      'q408', // Prioritize multiple tasks.
      'q412', // Handle stress and pressure.
      'q414', // What motivates you?
      'q436', // Time you worked in a team (has STAR diagram).
      'q437', // Worked under pressure.
      'q449', // What would you do in your first 30 days here?
      'q459', // Do you have any questions for us?
    ],
  ),
  CompanyPrep(
    id: 'cognizant',
    name: 'Cognizant',
    tagline: 'Aptitude-style thinking, easy coding and straightforward HR — basics done well.',
    questionIds: [
      'q1', // Tell me about yourself.
      'q5', // Strengths and weaknesses.
      'q6', // Where do you see yourself in five years?
      'q13', // Expectations from this job.
      'q61', // What is OOP?
      'q65', // Compile-time vs run-time polymorphism.
      'q132', // What is a data structure?
      'q133', // Big-O, Big-Theta, Big-Omega.
      'q175', // Reverse an array.
      'q176', // Check if a string is a palindrome.
      'q179', // Check if a number is prime.
      'q181', // Factorial: recursive and iterative.
      'q243', // DBMS vs RDBMS.
      'q266', // Second-highest salary from an Employee table.
      'q427', // What do you know about our company?
    ],
  ),
];
