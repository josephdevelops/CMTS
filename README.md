# CMTS Godot Project

## What it includes

- Main menu
- Scenario selection screen
- Classroom scenario prompt
- Teacher response choices
- Feedback/results screen
- Cumulative session scoring across all scenarios
- Training progress display and final session summary
- Restart behavior that clears the current session score and decision history
- JSON scenario data
- Scripts matching the planned architecture:
  - `ScenarioManager.gd`
  - `StudentBehavior.gd`
  - `ResponseOption.gd`
  - `FeedbackSystem.gd`

## How to open it in Godot

1. Unzip the project folder.
2. Open Godot 4.6.x.
3. Click **Import**.
4. Select the `project.godot` file inside this folder.
5. Open the project and press **Play**.

## Where to add more scenarios

Edit:

`data/scenarios.json`

Add more scenario objects using the same format as the existing examples.

## Capstone alignment

This prototype supports the capstone architecture:

`UI → Simulation Engine → Scenario Data → Results/Feedback`

It can be used as a small playable slice while the Milestone 2 documentation focuses on requirements, technical specifications, logical design, and UI design.

## Scoring update

Use **Start Complete Training Session** to complete every available scenario in sequence. The app keeps a local session score, displays it after each response, and shows a final score and decision review at the end. Scores reset only when a new complete session is started or the restart button is selected. This version does not require an account or internet connection; training progress and results now persist locally between launches.


## Persistent data update

This project updates the `CMTS-main-scoring-update` version from the supplied archive.

1. Import `project.godot` in Godot 4.7.1 (the version used to verify this update).
2. Choose **Start New Training**. This replaces the previous saved training session.
3. Responses automatically save the completed scenario IDs and decision review. Scores are reconstructed from the saved review when resuming.
4. Use **Pause / Return to Main Menu** or close the game. On the next launch, choose **Resume Saved Training / View Results**. Unanswered scenarios resume from the beginning; answered scenarios are skipped.
5. After all scenarios, the same button opens the saved final summary. Practice mode does not overwrite training progress.

Data lives in `user://training_progress.json`, with the previous valid save in `.bak`. On macOS the default location is `~/Library/Application Support/Godot/app_userdata/CMTS Godot Starter/`. This is one local training slot per operating-system user; it does not implement accounts, cloud sync, or an archive of multiple sessions.

`SaveManager.gd` handles versioned JSON, validation, backup recovery, and temporary-file replacement. `Main.gd` integrates saving, resuming, and visible save errors. The original ZIP files were not modified.

Validation: imported with Godot 4.7.1; separate-process write/read checks passed for resuming the next scenario, restoring scores, preventing duplicate response scoring, protecting training from practice mode, finishing the session, resetting saved progress, and recovering from corrupt files. The tests redirected the save path to a workspace file because access to the normal user-data folder was unavailable. The native `user://` location and visual layout were not tested interactively.

Godot persistent-data reference: https://docs.godotengine.org/en/stable/tutorials/io/data_paths.html
