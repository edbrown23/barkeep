# Fix the flaky browser specs

## Problem

CI has failed three times in a row across two `master` pushes, which blocks publishing and deployment. Each attempt had one failure, all in `spec/system/cocktail_consolidation_spec.rb`:

- [Run 52500841917](https://github.com/edbrown23/barkeep/actions/runs/52500841917), seed 14119, line 136: after clicking "Proposed cocktail", the page still showed the "Cocktails" heading.
- [Run 52501517196](https://github.com/edbrown23/barkeep/actions/runs/52501517196) (first attempt), seed 17881, line 35: the after hook found an uncaught `TypeError: Failed to fetch` in the browser console, from Turbo's `fetchWithTurboHeaders`.
- Same run, second attempt, seed 18351, line 136 again: after clicking "Publish shared recipe", the "Published shared recipe." message never appeared.

In both line 136 failures, a click on the cocktails page didn't produce the expected page. Neither commit plausibly caused this: one adds a navbar class, the other edits `AGENTS.md`. The preceding run passed on the same runner image.

## Suspects (neither confirmed)

1. **Service worker, added in `ee5215b`.** It registers on every page, including in unrelated specs, and `clients.claim()` takes over the open page mid-test. The timing fits, but its fetch handler ignores Turbo's own fetches, so it doesn't directly explain the second error.
2. **Turbo link prefetching.** Turbo fetches a link when the pointer rests on it. A full page load can cut that fetch off, and Turbo rethrows anything but an `AbortError`. This fits the second error, but it predates `ee5215b`.

Neither suspect clearly explains the line 136 failures yet. They may have a different cause from the console error, such as a click landing while Turbo is still replacing the page.

## Steps

1. **Reproduce.** Get a ChromeDriver matching the installed Chrome (159), kept outside the repo. Repeat the two failing examples, using the CI seeds and CPU throttling if needed, and record the failure rate.
2. **Isolate.** Repeat the same runs with the service worker disabled, with prefetching disabled, and with both disabled. Log which request fails and what the page was doing.
3. **Fix the confirmed cause.**
   - Service worker: if only tests are affected, register it only in the PWA specs. If users can hit it, fix the worker or its registration instead.
   - Prefetching: stop the specs from leaving a prefetch in flight, or turn prefetching off in the test environment. Leave it on for users unless it causes a visible problem.
   - Anything else: update this plan and ask for another review.
4. **Verify.** Repeat both examples enough times to be confident given the original failure rate, then run the full suite.

## Constraints

- Don't add automatic retries or sleeps, and don't ignore "Failed to fetch" globally in the console check. Those would hide real bugs.
- Keep the PWA specs running against the real service worker.
- If it can't be reproduced locally, stop and propose temporary CI diagnostics rather than guessing at a fix.

## Done when

The cause is demonstrated by turning the failure on and off, the repeated runs are clean, and CI passes on `master`.

## Findings

Neither original suspect was the cause. There were two separate problems, both limited to the specs:

- **Lost clicks (line 136):** the specs log in with `password123`, a known-breached password. Chrome's leak warning opened over the page and swallowed the next click. Locally this hit the third repetition in every browser session, including with the service worker and prefetching disabled. It stopped when only `profile.password_manager_leak_detection` was turned off.
- **`Failed to fetch` (line 35):** the offline example in `spec/system/pwa_spec.rb` logs a failed fetch on purpose. The specs share a browser, so the next cocktail example read that error from the console. It failed when the PWA specs ran first and passed when they ran second.

The fixes turn off leak detection in the test browser and clear the console log after the PWA specs. The console check in the cocktail specs is unchanged.
