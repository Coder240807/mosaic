<div align="center">
  <img src="assets/brand/mosaic_logo.png" width="96" alt="MOSAIC logo"/>
  <h1>MOSAIC</h1>
  <p>A cross-platform Flutter chess app for rated games, bots, puzzles, tournaments, clubs and community.</p>
  <p>
    <a href="https://flutter.dev/">Flutter</a> ·
    <a href="https://dart.dev/">Dart</a> ·
    <a href="#features">Features</a> ·
    <a href="#getting-started">Getting started</a>
  </p>
</div>

## Overview

MOSAIC is a chess app for rated online games, bots, daily puzzles, tournaments, clubs and friendly competition.

- **Play:** ranked matchmaking, time controls, pass-and-play, friend challenges and game spectating.
- **Train:** daily puzzles, Puzzle Rush, Survival, Mini Mates, custom tactics and game analysis.
- **Belong:** friends, direct messages, clubs, tournaments, a community feed and nearby players.
- **Customize:** board themes, piece sets, move settings and mascot reactions.

Current feature implementation details are listed in [feature status](docs/feature_status.md).

## Screenshots

### Home and play

| Home | New game | Time controls | Matchmaking |
|---|---|---|---|
| <img src="docs/screenshots/home.jpeg" width="240" alt="Home"/> | <img src="docs/screenshots/new_game.jpeg" width="240" alt="New game"/> | <img src="docs/screenshots/time_controls.jpeg" width="240" alt="Time controls"/> | <img src="docs/screenshots/matchmaking.jpeg" width="240" alt="Matchmaking"/> |

### Puzzles and training

| Puzzles | Daily puzzle | Solved | Puzzle Rush | Custom tactics |
|---|---|---|---|---|
| <img src="docs/screenshots/puzzles.jpeg" width="240" alt="Puzzles"/> | <img src="docs/screenshots/daily_puzzle.jpeg" width="240" alt="Daily puzzle"/> | <img src="docs/screenshots/puzzle_solved.jpeg" width="240" alt="Puzzle solved"/> | <img src="docs/screenshots/rush.jpeg" width="240" alt="Puzzle Rush"/> | <img src="docs/screenshots/custom_tactics.jpeg" width="240" alt="Custom tactics"/> |

### Community

| Friends | Clubs | Tournaments | Community |
|---|---|---|---|
| <img src="docs/screenshots/friends.jpeg" width="240" alt="Friends"/> | <img src="docs/screenshots/clubs.jpeg" width="240" alt="Clubs"/> | <img src="docs/screenshots/tournaments.jpeg" width="240" alt="Tournaments"/> | <img src="docs/screenshots/community.jpeg" width="240" alt="Community"/> |

## Features

| Area | Function |
|---|---|
| Online play | Matchmaking, Bullet/Blitz/Rapid/Classical controls, custom clocks and game actions. |
| Daily games | Long-form games and turns waiting for a move. |
| Bots | Rated bot opponents and custom bot strength. |
| Pass and play | Local two-player chess on one device. |
| Puzzles | Daily puzzle, Rush, Survival, custom tactics and Mini Mates. |
| Social | Friends, challenges, direct messages and nearby players. |
| Tournaments | Swiss, Round Robin and knockout events. |
| Clubs | Club discovery, membership, chat and leaderboards. |
| Profile | Ratings, statistics, avatars and game history. |
| Customization | Board themes, piece sets and gameplay preferences. |

## Architecture

- `lib/main.dart`: application entry point.
- `lib/src/app.dart`: session handling and the five-tab app shell.
- `lib/src/api_client.dart`: MOSAIC REST requests and secure authentication.
- `lib/src/screens.dart`: chessboard, matchmaking and training screens.
- `lib/src/feature_catalog.dart`: feature entry catalog.
- `lib/src/theme.dart` and `lib/src/widgets.dart`: visual system and shared components.
- `android/` and `ios/`: standard Flutter platform runners.

## Tech stack

| Layer | Technology |
|---|---|
| Language and UI | Dart 3 and Flutter Material 3 |
| State and navigation | Stateful widgets and Navigator |
| Networking | `http` REST client |
| Secure storage | `flutter_secure_storage` |
| Chess engine | `chess` package |
| Assets | `assets/` and `docs/screenshots/` |

## Getting started

### Prerequisites

- Flutter stable SDK
- Android Studio and Android SDK for Android
- Xcode on macOS for iOS
- An emulator or physical device

### Run

```bash
flutter pub get
flutter run
```

### Android APK Release 

```bash
flutter build apk --debug
```

### Backend

The API base URL is `https://caisaara.app`, configured in `lib/src/api_client.dart`. Change `ApiClient.baseUri` to use another MOSAIC-compatible server.

## Links

- Website: [caisaara.app](https://caisaara.app/)
- Authors: Vigya Verma & Shubham Prajapati
