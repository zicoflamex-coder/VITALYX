# VITALYX — Personal Fitness & Wellness App

Flutter-first Android application. Persian is the default language; English is available.

## Current implementation

- Light-first white / sky-blue visual system with dark and system theme options.
- Local profile storage for display name, height, current weight and optional goal weight.
- Clay-style 2D companion drawn with Flutter Canvas; its illustrative proportions react to profile height and weight.
- Local water intake logging, user-defined daily goal and history.
- Supabase schema foundation and Row Level Security migrations.
- AI coach client contract that keeps provider secrets out of the mobile app.
- GitHub Actions workflow for Flutter analysis, tests and debug APK artifact generation.

This is an actively developed product foundation, not yet a complete production health application. See [IMPLEMENTATION_STATUS.md](IMPLEMENTATION_STATUS.md) for the exact implemented/pending boundary.

## Run locally

Requirements: Flutter stable, Android SDK and Java 17.

1. Copy `.env.example` to `.env`.
2. Add Supabase URL and anon key only if using cloud services.
3. Run:

```bash
flutter pub get
flutter analyze
flutter test
flutter run
```

The app can start without Supabase credentials. Cloud account and AI features remain unavailable until their backend is deployed.

## Supabase setup

1. Create a Supabase project.
2. Run migrations in order from `supabase/migrations`.
3. Configure email authentication and redirect URLs.
4. Add only the Supabase project URL and anon/public key to the mobile build.
5. Never place a service-role key or AI provider secret in the APK.

## AI coach security

The mobile app must call a trusted backend/Edge Function. The backend must verify the Supabase JWT, derive the user identity from the token, enforce rate limits, minimize personal data sent to providers, validate model output and apply safety rules. Provider secrets belong only in server-side secrets.

## GitHub Actions

The Android workflow runs for pull requests targeting main/master and pushes to those branches. It runs Flutter dependency installation, analysis, tests and a debug APK build, then uploads the APK as an Actions artifact.

## Product safety

- No fabricated steps, calories, sleep stages or sensor readings.
- Hydration goal is user-defined; no universal target is prescribed.
- Clay avatar is illustrative only and is not a body scan or health assessment.
- AI-generated plans are proposals and must pass server-side checks and user approval.
- Health Connect access requires explicit user permission.
