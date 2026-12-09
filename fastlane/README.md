# Fastlane + CI notes

Lanes live in `android/fastlane/Fastfile` and `ios/fastlane/Fastfile`
(build / beta / release). All secrets come from environment variables or
GitHub Actions secrets — never from this repo:

- `FIREBASE_ANDROID_APP_ID`, `FIREBASE_CLI_TOKEN` (App Distribution)
- `WEB_CLIENT_ID`, `IOS_CLIENT_ID` (Google sign-in, via --dart-define)
- `SENTRY_DSN` (optional, via --dart-define)

Existing workflows (already in the repo, verified 2026-12-09):

- `.github/workflows/ci.yml` — analyze + test on PR/push to `development`,
  docs-only changes ignored, concurrency cancel-in-progress.
- `.github/workflows/android_fastlane_firebase_app_distribution_workflow.yml`
  — manual (`workflow_dispatch`) App Distribution. It currently passes
  `FIREBASE_CLI_TOKEN`, `WEB_CLIENT_ID`, `IOS_CLIENT_ID` from secrets.
  **Action for the owner (web UI, since the GitHub App cannot edit
  workflows):** add `FIREBASE_ANDROID_APP_ID: ${{ secrets.FIREBASE_ANDROID_APP_ID }}`
  to that workflow's `env:` block and create the matching repository secret
  after registering the app in the new Firebase project. The beta lane now
  refuses to run without it instead of using the old project's app id.
