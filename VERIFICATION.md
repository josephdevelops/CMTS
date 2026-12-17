# CMTS final release verification

The December 16, 2026 checks used Godot 4.7.1 and its single-threaded Web export. Browser checks ran on macOS in the ChatGPT in-app browser with WebGL 2.0 and a 1280 × 720 canvas. The release was served over local HTTP. The automated browser run passed 47 of 47 checks.

| Requirement | Result | Observed evidence |
|---|---|---|
| FR01–FR04 | Pass | Both scenarios loaded with three response choices. The trials exercised every choice and displayed the expected score and rating. A full run showed 6/6 and both decisions. |
| FR05 | Pass | After reloading the release, Resume Saved Training opened Group Work Conflict at 3/6. After a second reload, View Results reopened 6/6 with both decisions. |
| FR06 | Pass | Practice left the saved training checkpoint byte for byte identical. |
| FR07–FR08 | Pass | Restart cleared the score and decision history and retired the previous session's backup. A malformed primary checkpoint restored the last valid 3/6 backup. A malformed checkpoint after restart could not restore the superseded session. |
| NFR01 | Pass | All 20 timed trials displayed feedback within one second. Times ranged from 9.0 to 38.7 ms. The median was 15.7 ms. |
| NFR02 | Pass | At 1280 × 720, the title, both prompts, choices, feedback, and summary were readable. Tab and Shift+Tab moved visible focus. Enter activated menu and response controls. |
| NFR03 and NFR05 | Pass | Repeated activation counted one decision. A blocked checkpoint write displayed a warning while feedback and scoring continued. |
| NFR06 and TR02 | Pass | An edited JSON prompt appeared without a script change. Missing, empty, malformed, and invalid catalogs displayed the support message and disabled training and practice in the Godot fixture checks. |

The timing run used the same application scripts in an instrumented Web export. Each trial measured elapsed time from dispatching the response button's activation to the next rendered frame. The browser test checked the expected rating and score for each trial. The reload and visual checks used the packaged Web release.

| Trial | Scenario | Choice | Score | Elapsed (ms) |
|---|---|---|---|---|
| 1 | Morning Transition | 1 | 3 | 9.8 |
| 2 | Group Work Conflict | 2 | 1 | 17.5 |
| 3 | Morning Transition | 3 | 0 | 17.0 |
| 4 | Group Work Conflict | 1 | 3 | 13.3 |
| 5 | Morning Transition | 2 | 1 | 14.4 |
| 6 | Group Work Conflict | 3 | 0 | 18.3 |
| 7 | Morning Transition | 1 | 3 | 14.2 |
| 8 | Group Work Conflict | 2 | 1 | 15.1 |
| 9 | Morning Transition | 3 | 0 | 13.7 |
| 10 | Group Work Conflict | 1 | 3 | 16.2 |
| 11 | Morning Transition | 2 | 1 | 9.0 |
| 12 | Group Work Conflict | 3 | 0 | 38.7 |
| 13 | Morning Transition | 1 | 3 | 12.6 |
| 14 | Group Work Conflict | 2 | 1 | 17.8 |
| 15 | Morning Transition | 3 | 0 | 16.4 |
| 16 | Group Work Conflict | 1 | 3 | 14.2 |
| 17 | Morning Transition | 2 | 1 | 19.4 |
| 18 | Group Work Conflict | 3 | 0 | 17.1 |
| 19 | Morning Transition | 1 | 3 | 24.4 |
| 20 | Group Work Conflict | 2 | 1 | 14.8 |
