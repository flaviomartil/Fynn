# Fynn Placement Prep

An offline-first Flutter app for B.Tech placement interview practice. Fynn opens directly to the home screen after a short black-and-silver logo animation; it has no login flow.

## Features

- 15 placement sections covering HR, projects, programming, OOP, DSA, coding, DBMS/SQL, operating systems, networks, web development, cybersecurity, system design, aptitude, behavioral questions, and questions to ask interviewers.
- 426 question prompts transcribed and organized from the supplied question-bank photos, with concise English and Hinglish sample answers.
- Search across the full question bank and filter by Easy, Medium, or Hard.
- Reveal/hide answers, switch answer language, bookmark questions, mark questions complete, and add questions to a revise list.
- Local progress storage; the bundled question bank works offline without an account or network connection.
- Black, graphite, and silver interface with animated splash, smooth screen transitions, and responsive layouts.
- Aptitude topics-to-revise list included with the puzzle questions.

Behavioral, HR, and project answers are anonymized sample frameworks. Adapt them to truthful personal experience before using them in an interview.

## Run

Install Flutter and the Android toolchain, then run:

```sh
flutter create --platforms=android .
flutter pub get
flutter run
```

The source is organized under `lib/`:

- `main.dart` initializes local progress and launches the app.
- `app.dart` contains the splash animation, home screen, sections, and settings.
- `data/question_bank.dart` contains the offline bilingual question bank.
- `screens/question_bank_screen.dart` contains search, filters, question details, and answer controls.
- `state/practice_store.dart` stores bookmarks and progress locally.

## Notes

- Login, cloud sync, and resume/project-based AI question generation are intentionally not included in this first app version.
- Progress is stored on the current device and is not synced between devices.

