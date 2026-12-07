# Fynn

Placement interview prep for B.Tech freshers — offline-first, no login.

464 questions across 15 sections (HR, DSA, DBMS, OS, CN, Web, System Design,
Aptitude and more), with English + Hinglish answers and hand-drawn diagrams.

## What is inside

- **Questions** — search the full bank, filter by section and difficulty,
  bookmark questions, keep a revise list.
- **Company** — company-wise prep sets for TCS, Infosys, Wipro, Accenture
  and Cognizant (15 curated questions each), plus interview-round guides.
- **Tools** — full timed mock interview (10 questions, 90 seconds each),
  aptitude quizzes (quants, logical, verbal), company test patterns, resume
  checklist with a score, interview experiences, and a shareable progress card.
- **Your level** — XP, 5 levels (Beginner to Interview Ready) and 6 badges,
  earned from questions done, quizzes finished and mocks completed.
- **Question of the day** — one interview question every morning at 09:00,
  also as a notification.
- **Daily activity** — GitHub-style calendar of days the app was opened,
  plus a streak counter and a reminder notification.

## Build

Flutter 3.50.2. The GitHub Actions workflow (`.github/workflows/flutter-build.yml`)
runs `flutter analyze`, `flutter test`, then builds the release APK
(`app-arm64-v8a-release.apk`) on every push to main and updates the
`apk-1` release.

Local check:

```sh
flutter analyze lib
flutter test
```

## Notes

- The app works fully offline. Progress (bookmarks, done, streaks, XP) stays
  on the device in SharedPreferences.
- Question counts and company rounds are kept current from public hiring
  information; patterns change by drive and role, so treat them as typical,
  not guaranteed.
