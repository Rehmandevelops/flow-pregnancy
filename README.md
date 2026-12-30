# Flow — Inner Sea (iOS)

Flow is a native iOS pregnancy companion: week-by-week journey, daily
logging, kick counter, contraction timer, due-date calculator, checklists,
baby names, birth plan, food-safety reference, provider questions, and
appointments. No account, no tracking, no ads, no paywall — all data stays
on device.

> Status: complete source package, **not yet compiled**. It was written on a
> Linux machine with no Xcode (see TESTED / NOT TESTED below). First step on
> a Mac is a build + test run; expect to fix small compile issues if the
> API contract between files drifted.

The design contract for this build lives in [DESIGN.md](DESIGN.md) in this
folder — read it before changing any screen.

## The idea: an inner sea that deepens toward the shore

One world, every screen. Pregnancy is a crossing of an inner sea: the
baby is a pearl of light with a drawn baby figure growing over it
(`BabyDesign.swift`: original shaded Canvas art, drag sideways to turn
it with parallax light, tap for a gentle movement; illustration only,
not copied from any app's 3D models and not a medical model), the water
deepens and changes light by trimester (three seas), week markers are
currents, and the due date is the shore at first light. Day-and-night
appearance: Auto follows the local clock (day sea 06:00–18:59, night
sea lit by bioluminescence otherwise — approximate by clock, no
location), with Day/Night pinned choices and a quick toggle on Today. All art is original and drawn in code (SwiftUI
Canvas/Shapes in the Design layer — no emoji icons, no generated imagery,
no third-party assets).

The sea carries the feeling; **plain words carry the job**. Every screen
and tool keeps the name a tired person would search for — Today, Discover,
Tools, Community, More; Kick counter, Contraction timer, Checklists, Baby
names, Birth plan, Food safety, Due date calculator. The metaphor lives
in the scene and the objects, never as a riddle label on a button.

- **Today** — greeting by name, the living sea scene with the growing
  baby figure over the pearl, day/night quick toggle, Day N, "X weeks, Y days pregnant", trimester, due date,
  progress bar to the due date, baby-size row (zoom into Discover),
  this week's note, two-tap quick log, water/vitamins, next appointment,
  kick shortcut.
- **Discover** — week guides 4–40 as currents through the three seas
  (size/length/weight approximations, what's happening, tips), Size
  guide (week strip, growing baby figure, fruit size, length/weight stat cards), Timeline
  milestones, Guides by trimester (existing week notes/tips grouped —
  no invented medical articles), and Food safety. General information
  only, labelled as such.
- **Tools** — kick counter (tap the open water; ripples, pearl pulse,
  timer, undo, save/history, descriptive stats only), Log and weight
  (quick log first; symptoms, mood, energy, sleep, water, weight trend,
  blood pressure record-only, vitamins, journal, calendar, history),
  contraction timer (tide waves, duration + gap list, saved sessions),
  checklists as shells (hospital bag / nursery / to-do, progress,
  add/delete with undo), baby names as pearls (favourites first), birth
  plan as charting a course to shore (form + share summary), due-date
  calculator, and an Appointments shortcut (home: Community).
- **Community** — honest local sharing, no forum/groups/account:
  due-month countdown, partner/family share card and journey summary
  via the system share sheet (nothing leaves the device unless she
  taps Share), Questions for my provider, and Appointments (upcoming/
  past, add/edit sheet, reminders, delete with undo).
- **More** — the shore cabin instead of a paywall (there is none):
  profile editing, settings (day and night = Auto/Day/Night stacked full-width controls,
  units,
  daily reminder), your data (JSON + CSV export via share sheet,
  delete-all-data with confirmation), about (privacy / when to seek
  care promptly / medical disclaimer), version.

### Feature-home map (exactly one home each)

| Feature | Home | Shortcut |
|---|---|---|
| Greeting, Day N, progress, quick log | Today | — |
| Week guides 4–40, Size guide, Timeline, trimester guides, Food safety | Discover | Today baby-size row |
| Kick counter, Log and weight, Contraction timer, Checklists/hospital bag, Baby names, Birth plan, Due date calculator | Tools | Today kick row |
| Share summary/card, Questions for my provider, Appointments, due-month countdown | Community | Tools appointments row; Today next-appointment summary |
| Profile, Settings, Export, Delete all, Privacy/disclaimer/when to seek care | More | — |

Tab structure was adapted from a reference pregnancy app's layout
(Today / Discover / Tools / Community / Premium) studied from its
store screenshots — structure only; no art, photos, text, icons,
branding, or models were copied. Premium became More because Flow has
no paywall, and Community is real local sharing because Flow has no
forum or account. Main actions stay within 3 taps: quick log 2 taps
from Today; every tool/guide/share is one tap from its tab.

- **Onboarding** — name, baby nickname, due date (or last period), first
  pregnancy, units. Starter checklists are added once. No sample/demo data
  anywhere: a fresh install starts empty and teaches through empty states,
  which are quiet water with the next action named, never gray boxes.
- **Notifications** — optional daily reminder and appointment reminders,
  scheduled locally.
- **Data** — Codable JSON in Application Support on device. Export produces
  a full JSON copy of your record (`flow-export.json`) plus a CSV of daily
  logs (`flow-logs.csv`). Delete all data wipes everything and returns the
  app to onboarding.

Every screen has a success state after saving, an error state where an
action can fail (for example export files that cannot be prepared), and
undo where it is sensible: undo last kick/contraction, undo a deleted
session, checklist item, name, question, or appointment, undo a due-date
change, discard birth-plan edits. Reduce Motion stills the water, waves,
and pearl pulse; Dynamic Type, VoiceOver labels/hints/values, and 44pt+
targets run throughout.

### UX fixes in this build

From a screen-by-screen review of the previous design:

- **Plain names everywhere.** Metaphor tab and section labels that hid the
  task are gone; the same plain name is used on the tab, the screen title,
  and every link to it (Tools, More, Settings, Appointments, and each tool
  by its plain name).
- **Quick log first.** Logging is reachable in one tap from Today instead
  of living behind a themed screen; the log sheet is shorter, with the
  common entries first.
- **No screen is a plain grouped list alone.** Tools and More are
  illustrated sea screens (banner + scene + objects in the water / shore
  cabin framing) with native controls inside, so work screens feel like
  the same place as Today instead of a settings page from another app.
- **Consistent hierarchy.** One banner, one primary action style, one
  spacing scale, plain section titles; duplicates and decorative badges
  removed so the next action is findable in seconds.
- **States are explicit.** Empty, success, error, and undo states on every
  tool and on More, instead of silent saves and irreversible deletes.

### Competitor gap

A study of five iOS competitors (What to Expect, BabyCenter, Preggers,
Musa, Flo) found the category crowded with ads, paywalls, accounts, and
content feeds, and visually interchangeable. Flow's gap is the opposite
corner: a **calm, private, no-ads, no-paywall world** — on-device only,
no account, one recognisable place (the inner sea) instead of a feed,
and plain-language tools that do their job without upsells. No visibility
or market metrics are claimed here; the study notes are in the project
workspace (`competitor-study-2026-12-30.md`).

### What was rejected, and why

- Cream/paper + serif + coral "clinic notebook" (first version, "AI slop").
- Plain native title/cards/tab bar with no idea (second version).
- A single living orb on a plain background: one effect on an old screen
  is a failure — the whole app has to be redesigned around one idea.
- A themed world whose labels hid the tasks, with work screens left as
  plain grouped lists: the world must cover every screen *and* the names
  must stay plain.
- Sample data, web-shaped controls, emoji icons, decorative gradient/glass
  styling spread across the interface.

Flow is a whole production app, not a demo: real onboarding, empty states
instead of fake data, and the platform's own components doing the work
inside the sea.

**Wow check (honest, code-level — app not run):** old layout gone yes;
recognisable without the name yes (sea, pearl in shell, currents, shore);
items live as objects yes (shells, pearls, open water, tide waves, course
chart, shore shelf, shore cabin); main action by touching the object
partly (water tap = kick, tide waves roll while timing; other tools are
native controls in sea framing); world changes with progress yes (pearl
stage/size, sea depth and light by trimester, course chart fills in);
every screen same place yes; **art as good as the lantern-lake reference:
not verified, likely no** — code-drawn Canvas, never seen rendered, and
that reference is the quality bar this build has not yet been measured
against; would someone show a friend — unproven until it runs on a device;
every old feature kept yes (no feature or store call removed in this
rebuild).

## Build

Requirements: macOS with Xcode 16+ (iOS 18 SDK), **iOS 18 deployment
target**, Swift 5.9. No third-party dependencies.

> **Why iOS 18:** kept for the zoom transition
> (`navigationTransition(.zoom)`, iOS 18+) from the baby-size row into
> Discover, and for current SwiftUI animation/feedback APIs. The honest
> trade-off: devices stuck on iOS 17 cannot install the app. If iOS 17
> support matters more, gate the zoom behind `#available(iOS 18, *)` and
> lower the target.

The app's display name is **Flow** (`INFOPLIST_KEY_CFBundleDisplayName` in
`project.yml`). The Xcode target, bundle identifier
(`com.example.pregnancytracker`), and on-device data format are unchanged
from the previous build, so existing installs keep their data and signing
setup; only the name under the icon and in the UI changed.

### Route A — XcodeGen (recommended)

```sh
brew install xcodegen
cd ios/PregnancyTracker
xcodegen generate
open PregnancyTracker.xcodeproj
```

`project.yml` defines the app target (sources: `PregnancyTracker/`), the
unit-test target (`PregnancyTrackerTests/`), marketing version 1.0.0, and
iPhone + iPad device family. Directory-based sources mean new Swift files
are picked up automatically on regeneration.

### Route B — manual Xcode project

1. Xcode → File → New → Project → iOS App, SwiftUI interface, Swift
   language, name `PregnancyTracker`, deployment target iOS 18. Set the
   display name to `Flow`.
2. Delete the template `ContentView.swift` and app file; drag the
   `PregnancyTracker/` folder (App, Design, Logic, Models, Services,
   Store, Views, Resources) into the project as a group, copying items.
   There are no Metal files or third-party assets to add.
3. Add a Unit Testing Bundle target named `PregnancyTrackerTests` and add
   `PregnancyTrackerTests/PregnancyLogicTests.swift` to it.
4. Set the accent color / app icon from `Resources/Assets.xcassets`,
   device family iPhone + iPad, marketing version 1.0.0.
5. Set your team and a unique bundle identifier (replace
   `com.example.pregnancytracker`).

### Run, test, ship

- **Simulator:** select an iPhone simulator (and an iPad one — both are
  targets), ⌘R. Check Dark Mode (the night sea; Simulator → Features →
  Appearance, or `xcrun simctl ui booted appearance dark`) and a large
  Dynamic Type size. Check the sea specifically: pearl stage per trimester
  (change the due date in More → Profile to preview), tide response on
  Today, ripples and pearl pulse in the kick counter, rolling waves in the
  contraction timer, current markers in Discover, night sea in Dark Mode,
  Reduce Motion still version (Settings → Accessibility), and Low Power
  Mode pause. Haptics need a real iPhone.
- **Tests:** ⌘U runs `PregnancyLogicTests` (date maths, stats, onboarding,
  deletion, export, food search).
- **Device:** connect an iPhone, select it, ⌘R (free Apple ID signing works
  for personal devices).
- **TestFlight:** paid Apple Developer Program membership; set team +
  bundle ID, Product → Archive, Distribute App → TestFlight; add testers in
  App Store Connect.
- **App Store:** complete the listing, privacy labels (below), screenshots
  from the Simulator, age rating, and submit for review. Health-related
  apps get extra scrutiny — see the review notes.

## Health, privacy, and review notes

Before any public release:

- **Clinician review.** Week-by-week content, food-safety guidance, and
  warning-signs copy are general information written for this build. Have a
  qualified clinician (OB/GYN, midwife) review all of it for accuracy and
  local guidance before shipping. Guidance varies by country.
- **Medical safety by design.** Flow records and describes; it never
  diagnoses, interprets readings (blood pressure, kick/contraction
  patterns), or sets thresholds. Copy directs users to their own provider
  and to seek prompt care for warning signs. Keep it that way — App Review
  Guideline 1.4.1 (physical harm / medical) and 5.1.1 (privacy) apply.
- **Disclaimer** is in-app (More → Medical disclaimer, plus footers) and
  should also appear in the App Store description.
- **Privacy policy.** Apple requires a privacy policy URL for all apps.
  The truthful policy here is short: no account, no collection, no
  tracking, data on-device only, user-initiated export. Host it and link it
  in App Store Connect and in-app if desired.
- **Privacy labels.** With no data collection, declare "Data Not
  Collected" in App Store Connect — verify this stays true if any SDK or
  analytics is ever added (don't add any without revisiting this).
- **Notifications** are local only; no push server, no remote tokens.
- **Export/delete.** Users can export everything (JSON) and their logs
  (CSV) via the share sheet, and delete all data in-app with confirmation.
  Deleting the app also removes the on-device store. Exports contain the
  full record — the UI warns users to share only with people they trust.

## Cloud Mac build (no Mac needed)

`.github/workflows/ios.yml` + `ci/` build Flow on a GitHub cloud Mac,
run it in the iPhone Simulator, and photograph every screen in
`ci/screens.txt` (light + dark) using DEBUG-only `-screen <name>`
launch routing with sample data (`App/ScreenRouting.swift`; never in
normal use). No Apple account, no keys or secrets in the repo.

1. Create a GitHub repository — **public** = free Mac minutes, code
   visible to anyone; **private** = limited free monthly minutes.
   Set the GitHub Actions spending limit to **0** either way.
2. Upload this whole folder (keep `.github/workflows/ios.yml`; if the
   upload skips dot-folders, create that file by hand via
   Add file -> Create new file).
3. The build starts on push, or Actions tab -> Run workflow.
4. Open the run: `report.md` is in the summary; download the
   **ios-result** artifact for screenshots + opening video. If it
   fails, paste `report.md` back to Alexa to fix the first errors.

## TESTED / NOT TESTED

| Item | Status |
|---|---|
| Source written against a fixed API contract (store/models/logic/services + sea Design API) | Done |
| Brace balance + banned-wording grep on rewritten files (Tools, More, README, project.yml) | Done (see checks below) |
| `project.yml` parses as YAML | Done (Python yaml, where available) |
| Inner Sea rebuild (Tools + More screens; all features/store calls kept) | Source written; cross-file references checked by grep on Linux |
| Tab restructure to Today / Discover / Tools / Community / More (feature-home map above) | Source written; brace balance + cross-file reference grep on Linux (see final report) |
| Growing baby figure, day/night Auto clock, More vertical-text layout fix | Source written; logic mirrored in tests (baby scale/stage monotonic, day/night hours); rendering NOT TESTED |
| Baby redrawn as clean silhouette-with-depth; baby in reserved layout zone (never over text); Today/Size Guide decluttered | Source written; brace balance + impeccable detect (regex-only on .swift, undercount) on Linux; baby visual quality NOT VERIFIED until rendered on Mac/device |
| Sea rendering / ripples / pearl pulse / tide waves / haptics | **NOT TESTED** — no Xcode/simulator/device on the build machine; verify on first Mac session (checklist above) |
| Art quality vs the lantern-lake reference | **NOT VERIFIED** — code-drawn, never seen rendered |
| Compiled with Xcode | **NOT TESTED** — no Xcode on the Linux build machine |
| Unit tests executed | **NOT TESTED** — written, need ⌘U on a Mac |
| Simulator run (iPhone/iPad, Dark Mode, Dynamic Type, Reduce Motion, VoiceOver) | **NOT TESTED** |
| Device / TestFlight / App Store review | **NOT TESTED** |
| Clinician content review | **NOT DONE** — required before release |
| Accessibility audit (VoiceOver, contrast, target sizes) | **NOT TESTED** — built to HIG, verify on device |

First Mac session checklist: `xcodegen generate`, build, fix any contract
drift, ⌘U, run on iPhone + iPad simulators in light/dark and large Dynamic
Type, walk onboarding → today → discover → tools (log) → community (share/appointments) → more → export → delete-all, and run
the sea checklist under Simulator above (plus haptics on a real iPhone).

## Credits

All artwork is original and drawn in code (Design layer). No third-party
assets, shaders, or libraries are used, so there is no credits screen in
the app.
