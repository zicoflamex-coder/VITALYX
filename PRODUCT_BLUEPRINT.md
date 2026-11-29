# VITALYX product blueprint — reference audit

This blueprint is derived from the 156 reference screenshots supplied for this project. It records product patterns and visible capabilities, not source-code or asset reuse. VITALYX must keep its own visual identity, character design, copy, and interaction details.

## Product principles
- Free-first: core wellness tracking, plans, progress history, and companion customization remain free.
- Honest data: never fabricate steps, calories, sleep, sensor readings, food recognition, or AI results.
- Safety before automation: collect relevant context before recommending exercise or nutrition; flag uncertainty and contraindications.
- Privacy by design: local-first where practical, authenticated backend for cloud data, row-level security, explicit health permissions.
- Accessible Persian-first RTL with English LTR support, readable contrast, and low-friction forms.

## Reference capabilities observed in screenshots

### 1. First-run onboarding and profile
- Welcome and account/phone verification flow.
- Name, age, sex, height, current weight, and goal weight.
- Goal selection and desired pace.
- Activity level, exercise experience, preferred training location, available equipment, weekly frequency, and session duration.
- Food preferences, diet pattern, sensitivities, and foods to avoid.
- Body-area goals and exercise constraints.
- Explain why each sensitive field is requested and allow skipping nonessential fields.

### 2. Companion / avatar
- Character creation and customization.
- Body/character color, face/eye style, hair, clothing, accessories, and character variations.
- Character appears throughout the dashboard and onboarding as a guide.
- VITALYX implementation must use an original silhouette and original art direction; no copied character meshes, images, or branded assets.
- Any body-progress representation is illustrative, optional, and never presented as a scan or medical measurement.

### 3. Home dashboard and engagement
- Daily overview and quick access to current plan.
- Activity, hydration, training, nutrition, and progress summaries.
- Streaks, milestones, achievements, and gentle reminders.
- Contextual companion prompts and guided explanations.
- Dashboard values must come from a connected source or user-entered records.

### 4. Training
- Exercise library with muscle/body-area filters.
- Plans by goal, experience, location, equipment, and time available.
- Session details, sets/repetitions/rest, timers, completion tracking, and history.
- Exercise modifications and low-impact alternatives.
- Training plans remain free; recommendations require an intake and safety checks.

### 5. Nutrition
- Meal planning and meal history.
- Food search and manual portions.
- Photo-based meal analysis as an optional estimate, with uncertainty clearly stated and user confirmation required.
- Dietary preferences, allergies/sensitivities, and disliked foods.
- No false precision or unsupported calorie/macronutrient claims.

### 6. Measurements and progress
- Weight history and goal tracking.
- Body measurements and progress charts.
- Optional progress photos with explicit consent and private storage.
- Trends, milestones, and date-based comparisons.
- No automatic diagnosis or body-fat estimate from ordinary photos.

### 7. Daily wellness
- Water intake, editable personal goal, and history.
- Steps and activity through Health Connect / device sensors after permission.
- Sleep duration and related data only when a real source is connected.
- Reminders with user-controlled schedules and notification permissions.

### 8. AI coach
- Structured intake before personalized plans.
- Context-aware answers grounded in the user's confirmed profile and logs.
- Free access to core coaching with fair-use limits driven by actual inference cost.
- Backend-only provider secrets, authenticated requests, rate limiting, output validation, safety policy, and clear AI limitations.
- User approval before plans are saved or applied.

### 9. Settings, privacy, and accessibility
- Persian and English, light/dark/system themes.
- Export/delete controls, account controls, notification preferences, and permission management.
- RTL/LTR QA, accessible labels, text scaling, and reduced-motion support.

## Free-first product policy
Free by default:
- onboarding/profile, companion customization, exercise library and basic plans;
- nutrition logging and basic meal planning;
- hydration, measurements, progress history, reminders;
- connected activity/sleep data, subject to device permissions;
- core AI coach access with transparent fair-use limits.

Never put essential user data, historical records, or basic plans behind a subscription. If operating costs require limits, apply them transparently to expensive AI/photo-processing requests rather than blocking basic wellness functionality.

## Delivery sequence
1. Foundation and design system: navigation, localization, persistence, accessibility, automated tests.
2. Companion: original art direction, persistent customization, then licensed/commissioned 3D model and animation.
3. Onboarding: structured profile and safety questionnaire with validation.
4. Core tracking: weight, measurements, hydration, goals, history, and charts.
5. Training and nutrition: curated library, plans, logging, and user confirmation.
6. Health integration: Health Connect, steps, activity, and sleep with explicit permission.
7. AI coach: secure backend, authentication, quotas, evaluation, and safety checks.
8. Release readiness: RLS/integration tests, privacy review, device QA, signed APK.

## Current implementation boundary (after avatar customization update)
Implemented before this reference audit:
- Flutter app shell, Persian/English locale toggle, theme selection, local profile, local water logging, initial coach client contract, initial Supabase foundation, and CI APK workflow.
- Original VITALYX companion is now a custom-painted, rounded mascot with persisted body-color, outfit-color, and eye-style choices. Height/weight influence only illustrative proportions.

Not yet implemented:
- true 3D rigged avatar, hair/accessory/clothing mesh editor, and avatar progression animations;
- full onboarding, workout library/planner, nutrition database/photo analysis, body measurements/charts, sleep, reminders, and production Health Connect sync;
- authenticated production AI backend, account lifecycle, full cloud sync, and release signing.

A successful debug APK build is not a production release. Each feature must be implemented and tested before it is marked complete.
