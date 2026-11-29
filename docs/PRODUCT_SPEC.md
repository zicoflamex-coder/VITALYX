# VITALYX Product Specification

## Product principles
1. Persian is the default language; English is selectable.
2. Android first; Flutter implementation.
3. Default visual identity: white, sky blue, soft translucent/glass surfaces and restrained iOS-inspired motion.
4. Companion character direction: a friendly clay-style 2D character drawn in Flutter Canvas. Its stylized proportions respond to profile height and weight; it is not a body scan, body-fat estimator or medical representation. Appearance customization is planned as a separate feature.
5. AI is advisory; deterministic services own calculations and safety gates.
6. The app remains useful when AI/network is unavailable.
7. No fabricated sensor readings, calorie numbers, sleep stages or medical advice.
8. Local-first logging with explicit source labels; cloud sync must be added without silently overwriting newer data.
9. User consent, data minimization and privacy are first-class requirements.

## Product modules
- Account, onboarding, profile and preferences
- Dashboard and daily goals
- Activity, steps, workouts and Health Connect
- Nutrition and food diary
- Hydration logging and configurable personal goal
- Weight/body metrics and progress history
- Sleep and recovery
- AI Coach with server-side safety and user-approved plans
- Clay companion, customization and progression
- Reports, achievements and reminders
- Privacy, export, deletion and cloud synchronization

## Release gates
- Onboarding and safety eligibility tested.
- Auth/session recovery and account deletion tested.
- Local data persistence and cloud conflict handling tested.
- Step sensor tested across supported Android devices.
- Health Connect permissions and sync tested.
- Notifications tested after reboot and under battery optimization.
- AI output schema, rate limits and safety tests pass.
- RLS cross-account isolation tests pass for every user-owned table.
- Clay companion renders smoothly and profile-driven proportions are tested; customization must not imply medical accuracy.
- Persian RTL and English LTR visual QA completed.
- Signed release APK built with protected signing secrets.
