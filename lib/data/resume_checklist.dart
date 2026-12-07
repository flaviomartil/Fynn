class ResumeChecklistItem {
  const ResumeChecklistItem({required this.id, required this.title, required this.why});
  final String id;
  final String title;
  final String why;
}

/// Resume must-haves for a B.Tech fresher. Generic guidance only — no stats,
/// no company claims, no fake numbers. Check an item when your resume has it.
const resumeChecklistItems = <ResumeChecklistItem>[
  ResumeChecklistItem(
    id: 'r1',
    title: 'Contact info at the top',
    why: 'Name, phone, email and city — the recruiter should reach you in seconds.',
  ),
  ResumeChecklistItem(
    id: 'r2',
    title: 'LinkedIn + GitHub links',
    why: 'Links let the interviewer verify your work instead of taking your word for it.',
  ),
  ResumeChecklistItem(
    id: 'r3',
    title: '3–4 projects with impact',
    why: 'Each project should say what you built and what changed because of it.',
  ),
  ResumeChecklistItem(
    id: 'r4',
    title: 'Skills match the job',
    why: 'List the skills the job actually asks for, not every tool you once touched.',
  ),
  ResumeChecklistItem(
    id: 'r5',
    title: 'Education is clear',
    why: 'Degree, college and year should be findable in one glance.',
  ),
  ResumeChecklistItem(
    id: 'r6',
    title: 'Fits on one page',
    why: 'A fresher resume longer than a page usually means filler, not depth.',
  ),
  ResumeChecklistItem(
    id: 'r7',
    title: 'Action verbs, not duties',
    why: '"Built" and "shipped" say more than "was responsible for".',
  ),
  ResumeChecklistItem(
    id: 'r8',
    title: 'Numbers where possible',
    why: 'Users, speed, marks — a number makes a claim believable.',
  ),
  ResumeChecklistItem(
    id: 'r9',
    title: 'No typos or grammar slips',
    why: 'One typo makes the reader doubt the rest of the resume.',
  ),
  ResumeChecklistItem(
    id: 'r10',
    title: 'No photo or personal details',
    why: 'Photo, age and address add nothing and invite bias.',
  ),
  ResumeChecklistItem(
    id: 'r11',
    title: 'Simple, ATS-friendly format',
    why: 'Plain headings and standard fonts survive resume scanners; fancy layouts often do not.',
  ),
  ResumeChecklistItem(
    id: 'r12',
    title: 'Tailored per job',
    why: 'A resume tweaked for the role beats the same generic one sent everywhere.',
  ),
];
