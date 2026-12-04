---
name: sapid-app
description: Scaffold a new Sapid Labs app from the Flutter template INTO the sapid_labs monorepo (apps/<name>), wired into the Melos/pub workspace. Renames everything, sets up a Lucide launcher icon, and reminds about backend config.
---

# /sapid-app — Add a New App to the Sapid Labs Monorepo

Sapid Labs apps live in a single **monorepo** (`sapid_labs`) managed with **Melos 7**
on top of **Dart pub workspaces**. New apps are scaffolded into `apps/<name>` and
wired into the workspace — they do **not** get their own git repo. Shared code lives
in `packages/` (e.g. `packages/sapid_ui`).

```
sapid_labs/
├── pubspec.yaml          # workspace root: `workspace:` members + `melos:` config
├── apps/
│   ├── fitjo/
│   └── <new app goes here>
└── packages/
    └── sapid_ui/         # shared UI primitives
```

## Preconditions

- Run from the **monorepo root** (the dir whose `pubspec.yaml` contains a `workspace:`
  list). Bail out with a clear message if `pubspec.yaml` has no `workspace:` key.
- The `template` remote may exist at the monorepo level already; that's fine and
  unrelated to scaffolding a new app.

## Inputs

Prompt the user for any missing inputs:

| Input | Required | Default |
|-------|----------|---------|
| **App name** (human-readable, e.g. "Habit Tracker") | Yes | — |
| **Backend** (`supabase`, `firebase`, `pocketbase`, or `neon`) | Yes | Ask user |
| **Lucide icon name** (e.g. `target`, `brain`, `heart`) | No | Pick a sensible one based on app name |
| **Icon background color** (hex, e.g. `#4F46E5`) | No | Pick a nice color that fits the app |
| **Depend on `sapid_ui`?** | No | Yes (recommended) |

## Derived Values

From the app name, derive:

| Derived | Rule | Example ("Habit Tracker") |
|---------|------|---------------------------|
| `snake_name` | lowercase, underscores | `habit_tracker` |
| `app_dir` | `apps/<snake_name>` | `apps/habit_tracker` |
| `bundle_id` | `com.sapidlabs.<snake_name>` | `com.sapidlabs.habit_tracker` |
| `display_name` | Original app name | `Habit Tracker` |
| `kotlin_dir` | `com/sapidlabs/<snake_name>/` | `com/sapidlabs/habit_tracker/` |

> Note: existing apps in the monorepo (`fitjo`) use `com.sapid.*`. New apps follow the
> template's `com.sapidlabs.*` convention unless the user asks otherwise; bundle IDs only
> need to be unique and stable, so don't retro-change existing apps.

## Steps

### 1. Verify monorepo root

```bash
grep -q "^workspace:" pubspec.yaml || { echo "Not at monorepo root (no workspace: in pubspec.yaml)"; exit 1; }
```

### 2. Clone the template into apps/<snake_name> (no history)

```bash
git clone --depth 1 https://github.com/Sapid-Labs/sapid_labs_full_template.git apps/<snake_name>
rm -rf apps/<snake_name>/.git
# The template ships its own template-update script / standalone tooling; the
# monorepo's root update-from-template.sh supersedes it:
rm -f apps/<snake_name>/update-from-template.sh
```

### 3. Rename all references (scoped to apps/<snake_name>)

Do find-and-replace across **`apps/<snake_name>` only**. Order matters — more-specific patterns first:

1. `com.sapidlabs.slapp` → `com.sapidlabs.<snake_name>` (bundle IDs in gradle, plist, pbxproj, Appfile)
2. `package:slapp/` → `package:<snake_name>/` (all Dart imports)
3. `SLApp` → `<display_name>` (iOS CFBundleDisplayName)
4. `sapid_labs_flutter_template` → `<snake_name>` (pubspec name if present)
5. `slapp` → `<snake_name>` (package name, remaining refs) — **not the URL scheme**, see step 9
6. `Sapid Labs` → `<display_name>` (config.dart, manifests, titles)
7. `sapidlabs` → `<snake_name>` (android label, web manifest, Info.plist CFBundleName) — **don't break bundle IDs** (`com.sapidlabs` stays)
8. `sapid_labs` → `<snake_name>` (social handles in config.dart)
9. The URL scheme takes `<scheme_name>`, which is `<snake_name>` with the
   underscores removed. A URI scheme is `ALPHA *( ALPHA / DIGIT / "+" / "-" /
   "." )` (RFC 3986), so an underscore is illegal in it, and steps 5–8 above
   would otherwise write `vault_messages://` — a scheme no platform can
   register. Set three places and keep them identical:
   - `AppConfig.urlScheme` and `AppConfig.urlHost` in `lib/app/config.dart`
   - `android:scheme` and `android:host` in the custom-scheme intent filter
   - `CFBundleURLSchemes` in `ios/Runner/Info.plist`

   Every failure in that chain is silent: no platform errors on a scheme it
   never claimed, and Supabase substitutes its Site URL for a redirect that is
   not on its allow-list. `flutter test` catches a mismatch —
   `test/auth/password_reset_link_test.dart` reads all three files off disk.
   Leave `autoVerify` off that filter; it only ever processes `http`/`https`,
   and on a custom-scheme filter it claims a domain nobody owns.

Move the Kotlin directory:
```bash
mkdir -p apps/<snake_name>/android/app/src/main/kotlin/com/sapidlabs/<snake_name>/
mv apps/<snake_name>/android/app/src/main/kotlin/com/sapidlabs/slapp/MainActivity.kt \
   apps/<snake_name>/android/app/src/main/kotlin/com/sapidlabs/<snake_name>/
rmdir apps/<snake_name>/android/app/src/main/kotlin/com/sapidlabs/slapp/
```

Update the package declaration in `MainActivity.kt`:
```
package com.sapidlabs.<snake_name>
```

**Key files to check (all under `apps/<snake_name>/`):**
- `pubspec.yaml` — name field
- `lib/app/config.dart` — appName, social handles
- `android/app/build.gradle` — namespace, applicationId
- `android/app/src/main/AndroidManifest.xml` — label, scheme
- `android/fastlane/Appfile`, `ios/fastlane/Appfile` — app_identifier
- `ios/Runner/Info.plist` — display name, bundle name, URL scheme
- `ios/Runner.xcodeproj/project.pbxproj`, `macos/Runner.xcodeproj/project.pbxproj` — bundle identifier
- `web/index.html` — title; `web/manifest.json` — name, short_name
- All `lib/**/*.dart` — package imports

### 4. Wire the app into the pub workspace

a. In `apps/<snake_name>/pubspec.yaml`, add `resolution: workspace` (top level) and make
   sure the SDK lower bound is **>= 3.6.0** (workspaces require it; match the other apps,
   e.g. `sdk: ^3.10.7`). Example header:
   ```yaml
   name: <snake_name>
   publish_to: 'none'
   version: 0.1.0
   resolution: workspace

   environment:
     sdk: ^3.10.7
   ```

b. Add the app to the root `pubspec.yaml` `workspace:` list:
   ```yaml
   workspace:
     - apps/fitjo
     - apps/<snake_name>      # <- add
     - packages/sapid_ui
   ```

c. (If depending on `sapid_ui`) add to `apps/<snake_name>/pubspec.yaml` dependencies:
   ```yaml
   dependencies:
     sapid_ui:
       path: ../../packages/sapid_ui
   ```

### 5. Update `lib/app/config.dart`

- `appName` → display name
- `instagramUsername` / `threadsUsername` → empty or snake_name
- `cta` → ask user or a sensible default
- `features` list → descriptions matching the new app's purpose

### 6. Launcher icon

```bash
cd apps/<snake_name>
curl -o icon.svg "https://unpkg.com/lucide-static/icons/<icon_name>.svg"
rsvg-convert -w 512 -h 512 icon.svg > icon_raw.png
convert -size 1024x1024 xc:"<bg_color>" icon_bg.png
convert icon_raw.png -fuzz 0% -fill white -opaque black icon_white.png
composite -gravity center icon_white.png icon_bg.png launcher_icon.png
rm icon.svg icon_raw.png icon_bg.png icon_white.png
```

Add `flutter_launcher_icons` to `dev_dependencies` and configure:
```yaml
flutter_launcher_icons:
  android: true
  ios: true
  image_path: "launcher_icon.png"
  min_sdk_android: 21
  web:
    generate: true
    image_path: "launcher_icon.png"
  macos:
    generate: true
    image_path: "launcher_icon.png"
```

Run (from `apps/<snake_name>`):
```bash
dart pub add --dev flutter_launcher_icons
dart run flutter_launcher_icons
rm launcher_icon.png
```

### 7. Update `assets/config.json`

```json
{
  "STACK_PAAS": "<backend>",
  "STACK_ANALYTICS": "amplitude",
  "STACK_CRASHLYTICS": "firebaseCrashlytics",
  "SERVER_CLIENT_ID": ""
}
```

**Never put a RevenueCat `test_` key in `assets/config.json`.** RevenueCat closes a
release build configured with one ("Wrong API Key … The app will close now", Trinkets
2026-11-04). Leave the RevenueCat keys empty until the app has its own RevenueCat project
and production keys (`goog_…`, `appl_…`). Since 2026-11-04 the template blanks them in
`config.example.json` and a release build treats a test key as none, but say so to Joe
when the keys are still empty: that build cannot sell anything.

### 8. Resolve the workspace & generate code

```bash
# From the monorepo root — resolves ALL packages into one shared resolution:
flutter pub get

# Code generation for the new app:
cd apps/<snake_name> && dart run build_runner build --delete-conflicting-outputs
```

### 9. Commit into the monorepo (no new repo)

There is **no `git init` / `gh repo create`** — the app is part of the existing monorepo.
Stage and commit it there:
```bash
git add apps/<snake_name> pubspec.yaml
git commit -m "Add <display_name> app (apps/<snake_name>)"
```

## Verification

Report results of:

1. **Workspace sees the app:**
   ```bash
   melos list        # should include <snake_name>
   ```
2. **Dependencies resolve (from root):**
   ```bash
   flutter pub get
   ```
3. **No leftover template refs:**
   ```bash
   grep -r "slapp" --include="*.dart" --include="*.yaml" --include="*.gradle" \
     --include="*.xml" --include="*.json" --include="*.plist" --include="*.kt" apps/<snake_name>/
   ```
   Should return nothing (or harmless false positives like "display" containing "slap").
4. **Analyzes clean:**
   ```bash
   cd apps/<snake_name> && flutter analyze
   ```
5. **Launcher icons generated:**
   ```bash
   ls apps/<snake_name>/android/app/src/main/res/mipmap-*/ic_launcher.png
   ```

## Post-Creation Reminder

Tell the user:
- Configure backend credentials (Firebase `google-services.json` / `GoogleService-Info.plist`,
  or Supabase/Neon URL+keys in `assets/config.json`).
- Add a VS Code launch config in `.vscode/launch.json` with `"cwd": "apps/<snake_name>"`.
- Review `lib/app/config.dart` for remaining customization.
- Pull future template updates with the monorepo's `./update-from-template.sh <snake_name>`.
