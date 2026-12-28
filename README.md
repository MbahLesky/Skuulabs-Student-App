# Skuulabs student app

The Skuulabs mobile app for learners: virtual science labs for GCE Ordinary and Advanced Level,
working offline on the phone. Flutter (Android first, iOS later).

## What is in this first version

- **Lab card on first open**: name, level (Ordinary Level: Forms 1–5; Advanced Level: Lower and
  Upper Sixth), class and the language for the experiments. No sign-in; saved on the phone only,
  and it can be changed from Home.
- **Four tabs**: Home (greeting, Continue card for the last experiment opened, subjects, Try next),
  Subjects, Experiments (all experiments, with a subject filter) and Progress.
- **Experiment page**: Open the bench, then About (aim, equipment, outcome), Steps, Values (the
  readings the learner recorded) and Tutorial (coming soon).
- **One embedded sim: Simple pendulum.** The app does not rebuild experiments. It carries the
  sim exactly as the sims repo builds it (one offline HTML file) and opens it in a web view.
  The other seven experiments are listed as "Soon".

## How the bench works

1. `tool/update_sims.sh <path to skuulabs-sims>` builds the sims the app carries and copies them
   to `assets/sims/`. Add a slug to `SIMS` in that script when an experiment page is ready.
2. The bench (`lib/screens/bench_screen.dart`) loads that file and puts `window.SKUU_PARAMS`
   (for now just `lang`) into its `<head>`, which the sims' shell reads before the sim starts.
3. When the learner leaves the bench, the app reads the results table back from the page and
   saves it, so the Values tab and Progress show it.

For this first version the read-back uses the sim's read-only test helper (`_debug.getState()`),
so the sims repo did not have to change. A small public results hook in the sims' shell would
be the cleaner way; see "Next" below.

## Run and test

```sh
flutter pub get
flutter run                      # on a phone or emulator
flutter test                     # every screen and choice path, with a fake bench
node test_web/sim_bridge.test.js # the real pendulum page in Chromium: params in, values out
```

`test_web/sim_bridge.test.js` needs Node and Playwright with Chromium.

## Next

- A results hook in the sims' shell (for example `SKUU_SIM.results()`), used by every sim,
  instead of the test helper.
- More sims: add their slug to `tool/update_sims.sh` and their steps to `lib/data/catalog.dart`.
- French for the app's own words (the sims already switch with the lab card's language).
- Downloading sim bundles once instead of shipping them inside the app.

## Fonts and brand

Lexend (SIL Open Font License, `assets/fonts/OFL.txt`). The icon is logo concept B
(conical-flask S) on Lab blue #2B4A8B.
