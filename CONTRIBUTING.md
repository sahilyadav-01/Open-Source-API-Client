# Contributing to Advanced GitHub API Client

We welcome contributions! Please follow these guidelines to ensure a smooth collaboration.

## Prerequisites

- Flutter SDK with Dart `^3.11.5`
- Java 17 and Android SDK (for Android builds: Gradle `9.3.1+`, AGP `9.1.1+`)
- On Windows, enable Developer Mode (`start ms-settings:developers`) for plugin symlink support

## Local Setup

1. Fork and clone the repository:
   ```bash
   git clone https://github.com/sahilyadav-01/Open-Source-API-Client.git
   cd Open-Source-API-Client
   ```
2. Create a `.env` file in the project root (gitignored; required at startup by `flutter_dotenv`):
   ```env
   GITHUB_TOKEN=
   ```
   Leave it empty to authenticate through the in-app login screen. **Never commit real tokens or secrets.**
3. Install dependencies and run code generation:
   ```bash
   flutter pub get
   dart run build_runner build --delete-conflicting-outputs
   ```

## Branching & Commits

- Create a focused branch from `main` (e.g., `feature/awesome-new-view` or `bugfix/issue-12`).
- Use clear, concise commit messages (e.g., `feat: ...`, `fix: ...`, `docs: ...`).

## Before Opening a Pull Request

Run the same checks configured in [.github/workflows/verify.yml](.github/workflows/verify.yml):

```bash
flutter format --set-exit-if-changed .
flutter analyze
flutter test --coverage
```

We aim for zero analyzer errors and warnings, and all tests passing.

## Pull Requests

- Keep each PR focused on a single issue or feature.
- Reference the related issue number in the PR description.
- Do not commit `.env`, `android/local.properties`, or unrelated generated files.
