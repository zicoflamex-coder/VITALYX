# Implementation status — VITALYX v1 starter

## Included and implemented in this bundle
- Flutter application entry point and branded Material 3 themes.
- Persian-first locale switch with English option.
- Five-tab navigation and initial screens.
- Supabase initialization hook and environment configuration.
- PostgreSQL schema, account bootstrap trigger, and owner-level RLS policies.
- AI backend client contract that refuses to expose provider keys in the APK.
- GitHub Actions workflow for debug APK artifact generation.
- Initial automated configuration tests.

## Integration work still required before calling this a complete production app
- Deploy Supabase and execute the migration.
- Implement and deploy authenticated `/coach/chat` backend/Edge Function.
- Add a real adaptive onboarding questionnaire and server-side safety rules.
- Implement and device-test step sensor and Health Connect synchronization.
- Implement persistent reminder scheduling, exact-alarm permission flow, reboot recovery.
- Add validated food/nutrition data and estimation logic.
- Commission or obtain licensed compatible GLB avatar assets; implement 3D renderer, rigging, morphs, clothing compatibility and animation.
- Implement avatar progression, XP validation and achievement rules server-side.
- Complete RLS integration tests, privacy review, accessibility and RTL/LTR QA.
- Configure release signing and build a signed release APK.

No dummy step count, calorie target, medical recommendation, or fake 3D model is presented as functional.
