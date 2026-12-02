# CodeLog

Offline-first coding practice tracker built with Flutter, Material 3, and local SQLite.

## Features

- **Problem Log:** Track solved problems with title, platform (LeetCode, Codeforces, HackerRank, CodeChef, GeeksforGeeks, or custom), DSA topic, difficulty (Easy / Medium / Hard), language, time taken, local solve date, and approach notes.
- **Search, Filter & Sort:** Search by title, filter by topic, difficulty, platform, and language, and sort by date, difficulty, or solve time.
- **Topics:** Track 15 built-in DSA topics plus custom topics with Easy/Medium/Hard breakdowns, time spent, and weakest-topic recommendations.
- **Streaks & Daily Goal:** Local calendar-day practice streak tracking, 4-week heatmap grid, and configurable daily goal with a "Goal reached today" state.
- **Analytics:** Total solved, breakdowns by difficulty/topic/platform, 7-day and 30-day activity charts, 30-day daily average, total & average coding time (excluding untimed entries), top language, and best day.
- **Daily Reminders:** Configurable local notifications using `flutter_local_notifications` and `timezone`.

## Development

```bash
flutter pub get
flutter analyze
flutter test
flutter build apk --release
```
