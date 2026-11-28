# VITALYX — Android Fitness Coach

Flutter Android starter repository with:
- Persian-first / English-ready localization structure
- Material 3 dark/light theme foundation
- Supabase authentication and profile bootstrap
- Safe AI provider abstraction (Gemini primary, Groq optional)
- Local step counter integration boundary
- Reminder model and notification scheduling boundary
- Avatar customization data model and 3D asset integration boundary
- Supabase SQL schema with Row Level Security
- GitHub Actions Android APK build workflow

## Important scope statement

This is a runnable **application foundation**, not a finished medical or fitness product. It deliberately does not fabricate calorie estimates, medical advice, 3D character assets, or AI plans. Those require validated algorithms, real assets, device testing, and product safety review.

The repository builds an Android APK through GitHub Actions after Flutter and Supabase configuration. A release APK is not included because this environment does not have the Android/Flutter toolchain or your signing credentials.

## Requirements
- Flutter stable (see https://docs.flutter.dev/get-started/install)
- Android SDK
- Supabase project (optional for local UI boot; required for auth/cloud data)

## Run locally
1. Install Flutter stable and Android SDK.
2. Copy `.env.example` to `.env`.
3. Fill `SUPABASE_URL` and `SUPABASE_ANON_KEY` if using Supabase.
4. Run:
   ```bash
   flutter pub get
   dart run build_runner build --delete-conflicting-outputs
   flutter run
   ```

The app can start without Supabase credentials; cloud features remain unavailable and the UI reports that state.

## Supabase setup
1. Create a Supabase project.
2. Open SQL Editor.
3. Execute `supabase/migrations/0001_initial_schema.sql`.
4. Enable Email auth.
5. Set app deep link scheme `vitalyx` in Supabase Auth URL configuration if using email links.
6. Never put a Supabase service-role key or AI provider secret in the mobile app.

## AI provider security
The mobile app must call your own backend/Edge Function. The sample `AiCoachRepository` uses a placeholder backend endpoint. Do not call Gemini/Groq directly from the APK with a private API key. Configure provider keys as server-side secrets.

The free tiers and model availability can change. Confirm current quotas and data-use terms before sending any personal or health-related information. This starter sends only a minimal anonymized context contract and leaves sensitive data filtering to the backend.

## GitHub Actions
Add repository secrets:
- `SUPABASE_URL` (optional at build time)
- `SUPABASE_ANON_KEY` (optional at build time)

Workflow: `.github/workflows/android-build.yml`
It uploads a debug APK as an Actions artifact. For Play Store / signed release distribution, configure Android signing secrets separately.

## Planned modules
- `features/onboarding`: adaptive intake questionnaire
- `features/activity`: step/activity dashboard
- `features/coach`: AI conversation
- `features/avatar`: customizable realistic 3D avatar
- `features/nutrition`: food/water logs
- `features/reminders`: local reminders and exact alarms
- `features/profile`: profile and preferences

## Safety rules
- AI outputs are proposals, never direct database mutations.
- No automatic weight-loss prescription for minors or users with relevant risk flags.
- No calorie target until the safety and eligibility policy is implemented and reviewed.
- User can edit/delete their data and revoke Health Connect permissions.
- Activity, step and calorie values are labeled with source and estimation quality.
