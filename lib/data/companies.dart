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
  CompanyPrep(
    id: 'hcltech',
    name: 'HCLTech',
    tagline: 'AMP rounds — cognitive, coding, Versant English, then technical and HR.',
    questionIds: [
      'q1', // Tell me about yourself.
      'q4', // Why should we hire you?
      'q5', // Strengths and weaknesses.
      'q7', // Why do you want to join our company?
      'q61', // What is OOP?
      'q62', // Four pillars of OOP.
      'q132', // What is a data structure?
      'q175', // Reverse an array.
      'q176', // Check if a string is a palindrome.
      'q179', // Check if a number is prime.
      'q181', // Factorial: recursive and iterative.
      'q235', // 8 balls, one heavier.
      'q237', // 3- and 5-litre jugs.
      'q243', // DBMS vs RDBMS.
      'q427', // What do you know about our company?
    ],
  ),
  CompanyPrep(
    id: 'techmahindra',
    name: 'Tech Mahindra',
    tagline: 'ELQ test plus story-writing — aptitude, technical and clear communication.',
    questionIds: [
      'q1', // Tell me about yourself.
      'q7', // Why do you want to join our company?
      'q21', // Explain your best project.
      'q44', // C vs C++.
      'q61', // What is OOP?
      'q132', // What is a data structure?
      'q175', // Reverse an array.
      'q176', // Check if a string is a palindrome.
      'q235', // 8 balls, one heavier.
      'q236', // Two ropes, measure 45 minutes.
      'q239', // Wolf, goat, and cabbage.
      'q243', // DBMS vs RDBMS.
      'q276', // What is an operating system?
      'q304', // OSI model, all seven layers.
      'q427', // What do you know about our company?
    ],
  ),
  CompanyPrep(
    id: 'capgemini',
    name: 'Capgemini',
    tagline: 'Exceller test — pseudocode, English, game-based thinking, and coding that sets your band.',
    questionIds: [
      'q1', // Tell me about yourself.
      'q61', // What is OOP?
      'q62', // Four pillars of OOP.
      'q83', // Python's key features.
      'q132', // What is a data structure?
      'q133', // Big-O, Big-Theta, Big-Omega.
      'q175', // Reverse an array.
      'q176', // Check if a string is a palindrome.
      'q178', // Two Sum.
      'q182', // Find duplicates in an array.
      'q235', // 8 balls, one heavier.
      'q238', // 100 doors puzzle.
      'q401', // Tell me about a time you failed.
      'q427', // What do you know about our company?
      'q436', // Time you worked in a team (has STAR diagram).
    ],
  ),
  CompanyPrep(
    id: 'deloitte',
    name: 'Deloitte',
    tagline: 'NLA online test — English, aptitude, computer fundamentals and coding, then one combined interview.',
    questionIds: [
      'q1', // Tell me about yourself.
      'q2', // Walk me through your resume.
      'q21', // Explain your best project.
      'q61', // What is OOP?
      'q97', // How does garbage collection work in Java?
      'q175', // Reverse an array.
      'q178', // Two Sum.
      'q243', // DBMS vs RDBMS.
      'q245', // Normalization: 1NF, 2NF, 3NF, BCNF.
      'q266', // Second-highest salary from an Employee table.
      'q276', // What is an operating system?
      'q304', // OSI model, all seven layers.
      'q335', // Frontend vs backend.
      'q427', // What do you know about our company?
      'q449', // What would you do in your first 30 days here?
    ],
  ),
  CompanyPrep(
    id: 'ibm',
    name: 'IBM',
    tagline: 'Coding and English first — then a combined technical and HR interview.',
    questionIds: [
      'q1', // Tell me about yourself.
      'q61', // What is OOP?
      'q65', // Compile-time vs run-time polymorphism.
      'q132', // What is a data structure?
      'q133', // Big-O, Big-Theta, Big-Omega.
      'q138', // Array vs linked list.
      'q175', // Reverse an array.
      'q178', // Two Sum.
      'q179', // Check if a number is prime.
      'q184', // Check valid parentheses using a stack.
      'q200', // Maximum subarray sum (Kadane's algorithm).
      'q243', // DBMS vs RDBMS.
      'q276', // What is an operating system?
      'q304', // OSI model, all seven layers.
      'q427', // What do you know about our company?
    ],
  ),
  CompanyPrep(
    id: 'ltimindtree',
    name: 'LTIMindtree',
    tagline: 'CS-heavy WeCP test — OOP, data structures, OS, networks and DBMS matter most.',
    questionIds: [
      'q1', // Tell me about yourself.
      'q61', // What is OOP?
      'q62', // Four pillars of OOP.
      'q63', // Difference between class and object.
      'q132', // What is a data structure?
      'q138', // Array vs linked list.
      'q175', // Reverse an array.
      'q243', // DBMS vs RDBMS.
      'q245', // Normalization: 1NF, 2NF, 3NF, BCNF.
      'q266', // Second-highest salary from an Employee table.
      'q276', // What is an operating system?
      'q278', // Process vs program vs thread.
      'q304', // OSI model, all seven layers.
      'q307', // TCP vs UDP.
      'q427', // What do you know about our company?
    ],
  ),
  CompanyPrep(
    id: 'mphasis',
    name: 'Mphasis',
    tagline: 'AMCAT test — aptitude and programming, plus a spoken-English check.',
    questionIds: [
      'q1', // Tell me about yourself.
      'q5', // Strengths and weaknesses.
      'q61', // What is OOP?
      'q83', // Python's key features.
      'q84', // List vs tuple vs set vs dictionary.
      'q132', // What is a data structure?
      'q175', // Reverse an array.
      'q176', // Check if a string is a palindrome.
      'q182', // Find duplicates in an array.
      'q235', // 8 balls, one heavier.
      'q238', // 100 doors puzzle.
      'q240', // Clock hands overlap in 12 hours.
      'q243', // DBMS vs RDBMS.
      'q427', // What do you know about our company?
      'q449', // What would you do in your first 30 days here?
    ],
  ),
  CompanyPrep(
    id: 'hexaware',
    name: 'Hexaware',
    tagline: 'Aptitude plus domain test, SpeechX English, and coding for the premium track.',
    questionIds: [
      'q1', // Tell me about yourself.
      'q61', // What is OOP?
      'q62', // Four pillars of OOP.
      'q83', // Python's key features.
      'q132', // What is a data structure?
      'q175', // Reverse an array.
      'q176', // Check if a string is a palindrome.
      'q178', // Two Sum.
      'q183', // Check whether two strings are anagrams.
      'q235', // 8 balls, one heavier.
      'q237', // 3- and 5-litre jugs.
      'q243', // DBMS vs RDBMS.
      'q276', // What is an operating system?
      'q427', // What do you know about our company?
      'q436', // Time you worked in a team (has STAR diagram).
    ],
  ),
  CompanyPrep(
    id: 'persistent',
    name: 'Persistent Systems',
    tagline: 'Objective test and coding first — coding performance sets your pay slab.',
    questionIds: [
      'q1', // Tell me about yourself.
      'q61', // What is OOP?
      'q62', // Four pillars of OOP.
      'q65', // Compile-time vs run-time polymorphism.
      'q97', // How does garbage collection work in Java?
      'q99', // ArrayList vs LinkedList.
      'q132', // What is a data structure?
      'q133', // Big-O, Big-Theta, Big-Omega.
      'q175', // Reverse an array.
      'q178', // Two Sum.
      'q195', // Reverse a linked list.
      'q200', // Maximum subarray sum (Kadane's algorithm).
      'q243', // DBMS vs RDBMS.
      'q276', // What is an operating system?
      'q427', // What do you know about our company?
    ],
  ),
  CompanyPrep(
    id: 'zensar',
    name: 'Zensar',
    tagline: 'Online test, then technical and HR — aptitude and CS basics done well.',
    questionIds: [
      'q1', // Tell me about yourself.
      'q7', // Why do you want to join our company?
      'q44', // C vs C++.
      'q61', // What is OOP?
      'q83', // Python's key features.
      'q132', // What is a data structure?
      'q175', // Reverse an array.
      'q176', // Check if a string is a palindrome.
      'q235', // 8 balls, one heavier.
      'q243', // DBMS vs RDBMS.
      'q276', // What is an operating system?
      'q304', // OSI model, all seven layers.
      'q335', // Frontend vs backend.
      'q427', // What do you know about our company?
      'q452', // Why hire a fresher over someone experienced?
    ],
  ),
  CompanyPrep(
    id: 'coforge',
    name: 'Coforge',
    tagline: 'SpeechX English first, then aptitude, technical and coding.',
    questionIds: [
      'q1', // Tell me about yourself.
      'q4', // Why should we hire you?
      'q14', // What are your hobbies and how do they help you professionally?
      'q16', // Something about yourself not on your resume.
      'q61', // What is OOP?
      'q132', // What is a data structure?
      'q175', // Reverse an array.
      'q178', // Two Sum.
      'q243', // DBMS vs RDBMS.
      'q266', // Second-highest salary from an Employee table.
      'q276', // What is an operating system?
      'q304', // OSI model, all seven layers.
      'q401', // Tell me about a time you failed.
      'q427', // What do you know about our company?
      'q436', // Time you worked in a team (has STAR diagram).
    ],
  ),
  CompanyPrep(
    id: 'virtusa',
    name: 'Virtusa',
    tagline: 'Technical MCQs and coding — two technical interviews in some drives.',
    questionIds: [
      'q1', // Tell me about yourself.
      'q61', // What is OOP?
      'q62', // Four pillars of OOP.
      'q65', // Compile-time vs run-time polymorphism.
      'q132', // What is a data structure?
      'q133', // Big-O, Big-Theta, Big-Omega.
      'q140', // How do you detect a cycle in a linked list?
      'q175', // Reverse an array.
      'q178', // Two Sum.
      'q184', // Check valid parentheses using a stack.
      'q195', // Reverse a linked list.
      'q200', // Maximum subarray sum (Kadane's algorithm).
      'q243', // DBMS vs RDBMS.
      'q427', // What do you know about our company?
      'q449', // What would you do in your first 30 days here?
    ],
  ),
  CompanyPrep(
    id: 'birlasoft',
    name: 'Birlasoft',
    tagline: 'Aptitude, technical MCQs and easy coding — basics done well.',
    questionIds: [
      'q1', // Tell me about yourself.
      'q5', // Strengths and weaknesses.
      'q61', // What is OOP?
      'q63', // Difference between class and object.
      'q83', // Python's key features.
      'q132', // What is a data structure?
      'q175', // Reverse an array.
      'q176', // Check if a string is a palindrome.
      'q177', // Find the largest and second-largest element in an array.
      'q179', // Check if a number is prime.
      'q235', // 8 balls, one heavier.
      'q243', // DBMS vs RDBMS.
      'q276', // What is an operating system?
      'q427', // What do you know about our company?
      'q449', // What would you do in your first 30 days here?
    ],
  ),
  CompanyPrep(
    id: 'nagarro',
    name: 'Nagarro',
    tagline: 'Two written tests — the second is pure coding — then technical and HR.',
    questionIds: [
      'q1', // Tell me about yourself.
      'q61', // What is OOP?
      'q132', // What is a data structure?
      'q133', // Big-O, Big-Theta, Big-Omega.
      'q138', // Array vs linked list.
      'q175', // Reverse an array.
      'q176', // Check if a string is a palindrome.
      'q178', // Two Sum.
      'q179', // Check if a number is prime.
      'q181', // Factorial: recursive and iterative.
      'q189', // Merge two sorted arrays.
      'q195', // Reverse a linked list.
      'q200', // Maximum subarray sum (Kadane's algorithm).
      'q201', // Longest substring without repeating characters.
      'q427', // What do you know about our company?
    ],
  ),
  CompanyPrep(
    id: 'happiestminds',
    name: 'Happiest Minds',
    tagline: 'Online test with aptitude and coding, then technical and HR.',
    questionIds: [
      'q1', // Tell me about yourself.
      'q61', // What is OOP?
      'q62', // Four pillars of OOP.
      'q132', // What is a data structure?
      'q138', // Array vs linked list.
      'q175', // Reverse an array.
      'q176', // Check if a string is a palindrome.
      'q178', // Two Sum.
      'q235', // 8 balls, one heavier.
      'q243', // DBMS vs RDBMS.
      'q245', // Normalization: 1NF, 2NF, 3NF, BCNF.
      'q266', // Second-highest salary from an Employee table.
      'q276', // What is an operating system?
      'q278', // Process vs program vs thread.
      'q427', // What do you know about our company?
    ],
  ),
];
