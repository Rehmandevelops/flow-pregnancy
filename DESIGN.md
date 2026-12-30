# DESIGN.md — Flow, the inner sea

## Idea
In this app, **the baby** becomes **a pearl of light with a drawn baby
figure growing over it in a calm inner sea**, and when they **log their
day**, **the tide rises around the pearl**. The baby figure
(`GrowingBabyView`) is original shaded Canvas art — curled form, seafoam
blanket, one light source, rim light, drag-to-turn parallax, tap pulse —
growing with approximate length and changing proportions by stage.
Illustration only: not copied from any 3D model, no medical claim. Depth and light follow the trimester: shallow bright water, then
deeper teal, then deep water with dawn gathering at the shore the course
is charted toward. Night is the deep night sea, lit by bioluminescence; Day is the bright
sea. Auto switches by local clock (day 06:00–18:59, night otherwise,
approximate — no location), Day/Night pin it, quick toggle on Today,
one control in More settings. Settings controls are stacked full-width
(label over segmented choices) so text never squeezes vertical. Touching the water ripples from the finger and the pearl
pulses. All art is original Canvas/Shapes drawing — layered waves,
caustics, bubbles, motes, light rays, shell fans — never a flat gradient
standing in for water, never an emoji, never generated imagery.

Never:
- No ads, no paywall, no forum, no account wall — private, calm, free.
- No plain list screens: every screen belongs to the sea (scene, banner,
  currents, shells, pearls, open water, sea backdrop).
- No riddle labels: tabs and buttons say plain words (Today, Discover,
  Tools, Community, More); the sea carries the feeling, not the instructions.
- No invented health claims: general information only, with the
  disclaimer wherever week or health-adjacent information appears.

## Colors            light        dark         used for
Background           #EDF9F7      #030D1A      foam / night-sea ground (`seaScreenBackground()`)
Surface              #FCFAF0      #0D2B36      pearl / deep-teal grouped rows
Text                 #0D262E      #EDF7F5      `SeaPalette.ink`
Quiet text           system secondary (both modes)  captions, details
Main action          #0A404D      #08303D      `SeaPalette.deepTeal`, one colour, used rarely
Accent / success     #D9942E      #FFC466      `SeaPalette.dawnGold`: current week, favourites, tide crest
Sea                  #0D737F      #40B3B8      `SeaPalette.teal`: tint, currents, links
Shallow water        #5CC2BA      #298587      `SeaPalette.lagoon`: first sea, caustics, fills
Pearl                #FCF7E8      #F5F0E0      `SeaPalette.pearl`: the baby, text on deep water
Foam                 #EDF9F7      #B8E3E3      `SeaPalette.foam`: surface, quiet fills
Shore                #EDD9AB      #6B5C40      `SeaPalette.shoreSand`: floor, shore, shell fans
Night                #081C2E      #030D1A      `SeaPalette.night`: deepest water, banner scrim
Biolume              #33D9BD      #73FFE6      `SeaPalette.biolume`: dark-water light, pearl rim
Problem              system red (both modes)        destructive actions only, always confirmed

Text sits on calm ground: pearl on deep teal/night, ink on foam/pearl.
Contrast is at least 4.5:1 for body text (3:1 for large text) in light
and dark, checked over the busiest part of each scene; banners carry a
night scrim behind the words.

## Type
Titles:              SF Rounded bold/semibold at Dynamic Type styles
                     (`DesignSystem.heroTitleFont` / `heroSubtitleFont`)
                     for hero moments — week headline, kick count.
Body:                system SF, supports large text everywhere.
Small:               never under 11 pt; captions only for week numbers,
                     scale bars, and section headers.

## Space and shape
Steps:               4, 8, 12, 16, 24, 32, 48
                     (`spaceXS` 4, `spaceS` 8, `spaceM` 16, `spaceL` 24)
Corners:             scenes and banners 28 (`sceneRadius`), grouped rows
                     system inset, buttons capsule
Touch size:          at least 44 pt (iOS); timeline weeks and markers are
                     44 pt targets even when the pearl is small

## Parts (one version of each, used everywhere)
Main button:         `SeaPrimaryButtonStyle` — deep-teal capsule, pearl
                     headline label, lagoon hairline, 44 pt minimum.
Quiet button:        plain native button, teal tint.
Item:                grouped inset row on pearl/deep-teal surface;
                     tool rows use `ShellLabelView`, name rows use
                     `PearlNameView`, week rows use `CurrentMarkerView`.
Input:               native fields/steppers/pickers inside grouped lists.
Top and navigation:  plain-word tab bar; sub-screens open with
                     `SeaBannerView` (waves, pearl, bubbles, icon) over
                     the sea backdrop; Discover opens with
                     `CourseHeaderView`, the dotted course to shore.
Scene:               `SeaSceneView` — the living sea, growing pearl, and
                     (Today + Size guide) the growing baby figure;
                     compact form for headers, full form for Today and
                     onboarding. `OpenWaterView` for kick counting.
Empty state:         `SeaEmptyStateView` — quiet sea, pearl waiting, one
                     clear next action in the message.
Message for errors:  plain words, never blaming, with the fix or a retry;
                     destructive actions confirm, everything else undoes
                     or simply saves.

## Movement
Normal:              spring, about 0.35 seconds, no bounce; timeline
                     scrolls ease over 0.25 seconds.
Main action:         touching water ripples in rings from the exact
                     finger point and the pearl pulses once (0.9 s);
                     saving a log raises the tide (2.6 s crest) — the
                     world itself is the success message, no popup.
Between screens:     native navigation/tab transitions; the sea backdrop
                     keeps every screen in the same place.
All done:            the course of small pearls lights to the dawn shore;
                     shore glow brightens with progress.
Ambient:             surface waves, caustics, bubbles, motes, light rays
                     and the pearl's slow bob run at 30 fps and pause
                     when the scene is inactive or Low Power Mode is on.
Reduce Motion:       a beautiful still sea — fixed light, no bob, no
                     pulse; ripples become still rings, the tide a
                     steady raised band. Nothing is removed, only stilled.

## Haptics and sound
Success:             light impact on log saved / kick counted (caller's
                     sensory feedback), paired with the tide or ripple.
Error:              notification haptic only for a failed save.
Snap:               selection haptic on week change in the currents.
Sound:               none; nothing to silence.

## Screens
Screen | Main action | States done | Matches this file?
Onboarding | Enter due date, see the pearl appear | first time, invalid date, done | yes
Today | Greeting, baby scene (reserved zone, no text inside), week/days, quick-log in 2 taps, week note | living sea, tide reward, empty day | yes
Discover | Week guides, size guide, timeline, trimester guides, food safety | course header, currents, selected vs current | yes
Tools | Kick, log and weight, contractions, checklists, names, birth plan, due calculator | banner, empty lists, many items | yes
Community | Share summary/card, questions, appointments, due-month countdown | no forum/account, share sheet only | yes
Kick counter | Tap open water per kick | 0 kicks, counting, finished summary | yes
Names | Add and favourite pearls | empty, favourites, many names | yes
More / Settings | Profile, units, export, delete all (no paywall) | confirm delete, export ready/error | yes

Feature homes: Today = greeting/Day N/progress/quick log; Discover =
week guides/size/timeline/trimester guides/food safety; Tools = kick,
log and weight, contraction, checklists/hospital bag, names, birth
plan, due calculator (+ appointments shortcut); Community = share
summary/card, questions, appointments, due-month countdown; More =
profile/settings/export/delete-all/disclaimer. Exactly one home each;
shortcuts are labelled as such. Tab structure adapted from a reference
app's layout only — no copied art, text, icons, or branding; Premium
became More (no paywall) and Community is local sharing (no forum).

Every screen: first-time/empty, normal, very many items, long text,
offline (everything is local), error, and success states are planned in
the sea's language, with VoiceOver labels on scenes and markers hidden
where a button already speaks. If a screen needs something not in this
file, add it here first, and only if no existing part can do the job.

Baby rule: one clean silhouette-with-depth figure, the only focal
point in its scene (no pearl/course/caustics competing), always in a
reserved layout zone with padding — never overlaid on text. Today
hierarchy: greeting, baby scene, week/days, quick log, week note.
No duplicate cards, pills or summary rows.
