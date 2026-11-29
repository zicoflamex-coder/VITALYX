# VITALYX — Reference audit and implementation roadmap

## Scope reviewed

This audit is based on all 156 screenshots supplied in `Screenshottt.zip`. The screenshots include the reference app's onboarding, dashboard, settings, workout flow, nutrition flow, progress views, subscription gates and companion customization.

The mascot/avatar is intentionally deprioritized. It is not a dependency for the health, training, nutrition or progress systems.

## Feature inventory from the reference screenshots

| Screenshot range | Observed area | VITALYX equivalent |
| --- | --- | --- |
| 1–7 | Subscription presentation: food photo analysis, full nutrition plan, coach, personalized workouts, statistics | Free VITALYX equivalents; no copied paywall or third-party proprietary content |
| 8–16 | Goal selection, settings, account/support, nutrition preferences, workout preferences, activity level, goal metrics, body profile, weekly statistics | Adaptive onboarding, profile/settings, health goals, activity preferences, measurement history and weekly analytics |
| 17–24 | Workout streaks, rewards, avatar wardrobe/customization, profile | Workout adherence, streaks and achievements; avatar remains optional |
| 25–30 | Weight entry, fitness test, workout log, water entry, meal plan and nutrition summary | Weight/body measurements, fitness assessment, workout logging, hydration and meal/macronutrient diary |
| 31–50 | Dashboard walkthrough and feature education | Contextual first-run tour and feature explanations |
| 51–89 | Onboarding narrative: motivation, body goal, current body, measurements, prior attempts, training time, injury, progress history, food photo logging, diet pattern, meal frequency, motivation and barriers, age, display name, phone verification | Multi-stage onboarding, consent-aware personal profile, baseline assessment, barriers/motivation, measurement capture and account setup |
| 90–99 | Diet type, training focus, training location, occupation, target weight, current weight, height, food search and manual meal entry | Nutrition preferences, muscle-group goals, equipment/location, activity context, weight/height history and food search/logging |
| 100–103 | Body measurements and premium analytics for calories, fasting, workout duration, burned calories, fiber, water, protein and macro balance | Measurement charts, nutrition dashboard, optional fasting tracker, exercise duration and evidence-based nutrient tracking |
| 104–109 | Workout session builder, exercise list, warm-up, sets/reps, movement instructions, coach and daily plan | Exercise catalogue, session builder, warm-up/cool-down, set/repetition/rest timer, workout execution and coach |
| 110–121 | Activity intensity, weight-change pace, weekly adherence, body-shape views and target progress | Activity profile, safe goal pacing, adherence analytics and weight trend |
| 122–149 | Motivation barriers, warm-up timer, training intensity, body-shape changes, injuries, workout history, body-part focus, weekly schedule, food preferences, allergies, first-week guidance, blockers, sign-up and exercise search | Behavioural onboarding, configurable training plan, body measurements, injury-aware substitutions, schedule, food restrictions, account flow and searchable exercise library |
| 150–153 | Premium nutrition insights: diet diversity, weight tracking, fiber, water, protein and nutrient balance | Equivalent tracking and insights without requiring a paid VITALYX tier |
| 154–156 | Weekly training goal, workout detail, warm-up, exercise list and start session | Weekly schedule, workout detail, timers, exercise execution and completion history |

## Product requirements

### 1. Account, onboarding and profile
- Persian-first RTL interface with English localization.
- Resumeable onboarding; optional questions can be skipped.
- Collect goal, age, sex (optional), height, current/target weight, activity level, training location, experience, weekly frequency, session duration, injuries/limitations, diet style, allergies, food exclusions, motivation and barriers.
- Consent and privacy controls before health-data access.
- Profile edit, data export and account deletion once cloud auth is deployed.

### 2. Body and progress
- Dated weight entries with source (manual/device), edit and delete.
- Measurements: waist, hips, chest, arm, thigh and body-fat percentage when user supplies a measurement.
- Trend charts for 7 days, 30 days, 90 days and all time.
- BMI only as a limited screening metric for adults; no diagnosis or body-shape inference from height/weight alone.
- No invented body-fat percentage, body scan or shape transformation.

### 3. Activity and health data
- Android Health Connect read permissions requested only for the metrics used.
- Steps and weight first; active calories, exercise sessions, heart rate and sleep in later verified increments.
- Show source, last sync time and permission state.
- Distinguish zero from unavailable or denied.
- Do not claim background sync until background-read permission and scheduled sync are implemented and device-tested.

### 4. Training
- Searchable exercise catalogue with category, target muscles, equipment and instructions.
- User-generated plans by days, place, equipment, focus and experience.
- Sets, reps, load, rest, warm-up, cool-down, session timer and completion logs.
- Progression recommendations based on recorded sessions, with user approval.
- Injury-aware exclusions and alternatives; no diagnosis.
- Public exercise catalogue may use wger API and must retain attribution/license notices. Public endpoints do not require authentication; user-owned routines require authentication.

### 5. Nutrition
- Meal diary by breakfast/lunch/dinner/snack.
- Food search and barcode/product lookup where reliable product data exists.
- Portion size in grams/servings and daily calorie/protein/carbohydrate/fat/fiber totals.
- Food photo analysis only through a deployed secure backend and only as an estimate requiring user confirmation.
- Show data source and confidence. Open Food Facts is community-contributed and may contain missing or inaccurate data; never silently treat missing values as zero.
- Hydration log, personal goal and history.
- Diet pattern, allergies and exclusions inform suggestions.
- No crash diet, unsafe weight-loss target or unsupported medical nutrition advice.

### 6. Coach and personalization
- Coach uses the saved profile, restrictions, recent logs and goals.
- No provider secret in the APK. Calls go through an authenticated backend.
- Plans are proposals, not automatically applied prescriptions.
- Backend validates user identity, rate limits, output structure and safety.

### 7. Analytics and motivation
- Daily/weekly adherence, workouts completed, activity and nutrition trends.
- Streaks and achievements calculated from actual logged events.
- Optional reminders and notification preferences.
- Avoid gamification that rewards unsafe weight loss or overtraining.

### 8. Visual design
- Bright, premium iOS-inspired visual language: white/ice-blue canvas, soft gradients, clear typography, generous spacing and rounded surfaces.
- Frosted glass reserved for navigation, transient controls and selected summary panels.
- Main content cards remain sufficiently opaque for legibility.
- Native-feeling bottom navigation, haptics and bottom sheets.
- Respect reduced motion, text scaling, contrast and low-end Android GPU performance.

## Free-access policy

VITALYX should not create an artificial paywall around its own core features. Equivalent capabilities visible behind the reference app's subscription gate should be available in VITALYX without a subscription. This does not authorize copying the reference app's proprietary assets, videos, database exports or paid account content. Use open datasets, original content, user-entered data and properly licensed services.

## Verified current implementation boundary

- Implemented: Flutter app shell, Persian/English locale selector, local profile onboarding, local water diary, simple local meal diary, sample workout checklist, profile screen, basic coach client contract, Supabase schema foundation and GitHub Actions APK build.
- Added in this development phase: reusable frosted-glass surface, glass-style bottom navigation, dashboard with reduced mascot emphasis, Health Connect read integration for steps and weight, Android permission declarations and FlutterFragmentActivity setup.
- Still requires device validation: Health Connect permissions and data reads on a real Android phone.
- Not yet production-ready: cloud account/sync, secure AI coach deployment, food database and barcode flow, meal photo analysis, complete exercise library and routine builder, weight/body-measurement charts, sleep/calorie integration, notifications, background sync, release signing and store compliance.

## External technical references

- Android Health Connect data types and permissions: https://developer.android.com/health-and-fitness/health-connect/data-types
- Flutter health package API: https://pub.dev/packages/health
- wger public exercise API and routine API: https://wger.readthedocs.io/en/stable/api/api.html and https://wger.readthedocs.io/en/stable/api/routines.html
- Open Food Facts API and data-quality/rate-limit notes: https://openfoodfacts.github.io/documentation/docs/Product-Opener/api/
- Apple materials guidance: https://developer.apple.com/design/human-interface-guidelines/materials
