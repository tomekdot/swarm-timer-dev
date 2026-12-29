# Swarm Timer for Openplanet

A simple stopwatch for Trackmania that counts time up. There are no limits, no countdown and no alarms. The timer shows only how much time has passed. Pause when you want a break. Time in pause is not counted.

![Swarm Timer overlay](assets/screenshots/screenshot-v2.0.0.webp)

## Features

- **Counts up only:** `MM:SS` or `HH:MM:SS`, with no time limit.
- **Running / Paused:** one state or the other. No forced breaks.
- **Tasks with focus time:** each task keeps its own total focus time. Click a task to make it the active task. Focus time goes to the active task while the timer runs.
- **Stats:** a table of focus time per task and a total focus time.
- **Five overlay modes:** Timer, Tasks, Compact, Stats, Time only.
- **Three skins:** Classic, Obsidian and Galaxy (transparent glass). Galaxy is the default.
- **Icon buttons:** a brush icon for Theme (accent) and a sun / moon / star icon for Skin. They replace the old text buttons.
- **Free window size:** drag the window edge to resize it, like other Openplanet windows. Clicking buttons or changing the mode does not resize the window.
- **Position saving:** change `Overlay X` / `Overlay Y` in settings to move the window, and the position is saved on exit.
- **Hotkeys** (default require Ctrl).
- **Auto-pause after idle:** pauses the timer after N minutes without keyboard input or UI action (default 10, 0 = off).
- **History and Today:** focus time per day is saved in `SwarmTimerHistory.json`. Stats show Today, Total, recent days, and Today next to each task's total.
- **Auto task from game context:** when no manual task is active, a task named `[Play] <map name>` (playing) or `[Editor] <map name>` (map editor, name from `Editor.Challenge`) is created and selected. Turn off with `Auto task from game context`.
- **Auto tracking (start/stop):** the timer starts by itself in a map or the editor and pauses in menus. A manual Pause/Reset stops automatic start until you press Resume.
- **Day timeline:** `SwarmTimerTimeline.json` stores what you did and when (`HH:MM`, task, duration). Stats shows the `Today timeline` list in time order.
- **Time only mode:** a small clock window with just the elapsed time.
- **Ctrl + F9 has 3 states:** Full window -> Header only -> Hidden.
- **Copy summary:** copies a plain-text summary of today and task times to the clipboard.
- **Resume message:** on start after a break, one notification shows how long the break was.
- **Saved layout:** position and size after a manual drag are saved and restored.

## Overlay modes

- **Timer:** active task name, elapsed time, status (`Running` / `Paused`), `Pause` / `Resume` and `Reset`.
- **Tasks:** timer header plus the full task list. Each task shows its focus time and can be set as active.
- **Compact:** minimal view with elapsed time, status, action buttons and an optional task list.
- **Stats:** Today, total focus time, current timer time, recent days history, a `Copy summary` button and `Reset task times`.
- **Time only:** a small clock window that shows only the elapsed time.

Cycle modes with `Ctrl + F10` or the icon row at the top of the overlay. The active mode uses the accent colour.

## Launch / reload

- The overlay is **visible by default** (`Show overlay = true`). If it is not visible, use `Ctrl + F9` or open Openplanet -> **Plugins -> Swarm Timer** and toggle it.
- To update the plugin without closing the game, reload it in Openplanet. Do not kill `ManiaPlanet.exe`.
- Settings are saved when the plugin or game exits.

## Theme

The layout is shared; only the palette changes.

- **Classic** (0): light, stock-like surfaces with dark text.
- **Obsidian** (1): matte carbon (`0.055, 0.055, 0.067` window, `0.17/0.21/0.26` buttons, light `0.92` text), matching Event Calendar / GoalAdvent.
- **Galaxy** (2, default): one translucent glass sheet. `Glass Opacity` (0.15-0.80) is the window tint; `Button opacity` (0.05-0.60) frosts buttons, tabs and tiles. Intermediate containers stay transparent so the layers do not stack into an opaque wall.

- **Accent:** Green (0), Classic Blue (1, default), Blue (2), Purple (3). Applies to every skin.
- **Use Openplanet theme:** turn off custom colours and use the stock Openplanet style.

The **Theme** button (brush icon) cycles the accent colour. The **Skin** button cycles Classic / Obsidian / Galaxy: its icon shows the current skin (sun = Classic, moon = Obsidian, star = Galaxy). Both buttons are in the icon row at the top of the overlay and have tooltips.

## Hotkeys (defaults)

- `Ctrl + F5`: Pause / Resume
- `Ctrl + F6`: Reset
- `Ctrl + F9`: Cycle overlay visibility: Full window -> Header only -> Hidden
- `Ctrl + F10`: Cycle overlay mode (Timer, Tasks, Compact, Stats, Time only)

All hotkeys can be changed and the Ctrl/Shift/Alt requirements can be adjusted in the plugin settings.

## Useful settings

- **Overlay:** Show overlay, Show in Main Menu, mode, position X/Y, auto-resize.
- **Appearance:** UI Size preset (Very Small, Small, Medium, Large, Extra Large, Huge, Custom), Custom scale, Theme (accent), UI Theme (Classic/Obsidian/Galaxy), Glass Opacity, Button opacity, use Openplanet theme, timer text size.
- **UI Size:** same presets as Event Calendar. Very Small = 0.55, Small = 0.70, Medium = 0.80, Large = 0.90, Extra Large = 1.00 (default), Huge = 1.20, Custom = own scale (0.5-3.0). The window resizes when the scale changes, then can be drag-resized freely.
- **Compact:** show buttons, tasks list.
- **Hotkeys:** enable, toast, keys, modifier requirements.
- **Tasks:** lock completed tasks.

## Install

- Copy the folder `swarm-timer-dev` into `Openplanet4/Plugins/` and enable it in Openplanet -> Plugins, or use the `.op` package.
- Build the `.op` package from this folder in PowerShell:

  ```powershell
  powershell.exe -NoProfile -ExecutionPolicy Bypass -File build-op.ps1
  ```

  This creates `swarm-timer.op` in the plugin folder, ready for upload. The package name is always `swarm-timer.op`; the version number lives in `info.toml` and does not change the file name. Script files are copied from `src/` into the package root, so the `.op` stays flat.

## Data files

All files live in `Openplanet4/PluginStorage/swarm-timer-dev/`:

- `SwarmTimerTasks.json` - tasks with total time, today's time and day.
- `SwarmTimerHistory.json` - daily focus totals (`date`, `seconds`).
- `SwarmTimerTimeline.json` - chronological entries for each day (`date`, `start`, `seconds`, `task`).
- `SwarmTimerMeta.json` - last-seen time for the resume message.

## Versioning and releases

- The version follows SemVer and lives in `info.toml` (`version = "X.Y.Z"`). The package name stays `swarm-timer.op`; the version does not change the file name.
- Each release is a git tag `vX.Y.Z` on `main` and a GitHub Release with the same name. The release attaches `swarm-timer.op` and lists the matching `CHANGELOG.md` section (`X.Y.Z - date`).
- To make a release: bump `version` in `info.toml`, add a `CHANGELOG.md` section, build `swarm-timer.op`, commit, then tag and publish:

  ```powershell
  git tag -a v2.0.0 -m "Swarm Timer 2.0.0"
  git push origin main --tags
  gh release create v2.0.0 swarm-timer.op --title "2.0.0 - Swarm Timer" --notes-file CHANGELOG.md
  ```

## Project layout

- `src/Main.as` - plugin entry point, settings, menu, hotkeys.
- `src/config/` - `Settings.as`, `State.as`.
- `src/core/` - `Timer.as` (stopwatch), `Tasks.as` (tasks and focus time).
- `src/ui/` - `UI.as`, `StatsUI.as`, `Theme.as`, `Icons.as`.
- `tests/` - Python model and static/packaging tests.

## Tests

Run:

```powershell
python3 tests\run_tests.py
```

or, from the repo root, `python3 tests/run_tests.py`.

The suite covers the flow model (start, pause/resume, reset, active-task focus accumulation, 10-second save throttle, no active task, `MM:SS`/`HH:MM:SS` formatting, no break/skip transitions), the static contract (2.0.0 name/version, per-task `elapsedSeconds`, no `g_isBreak`/`OnTimerComplete`/skip path, Galaxy skin/opacity settings, hotkeys), and packaging (builds `swarm-timer.op` and checks its contents).

AngelScript has no offline compiler, so the tests are a Python model plus static/packaging assertions; the final runtime proof is still an in-game reload and a look at the overlay.

## Changelog

### 2.0.0 - 2026-12-28

- Renamed the plugin to **Swarm Timer**.
- Replaced the Pomodoro countdown with a stopwatch that counts up. No time limits, no break sessions, no alarms.
- Replaced the break modes with `Running` / `Paused`.
- Each task now keeps its own focus time.
- Stats show focus time per task. Completed session counts are gone.
- Removed the progress bar, the skip button and the sound assets.
- Hotkeys: `Ctrl + F5` Pause/Resume, `Ctrl + F6` Reset, `Ctrl + F9` hide overlay.
- **Three skins:** Classic, Obsidian and Galaxy (default); add `UI Theme`, `Glass Opacity` and `Button opacity`.
- **Theme** and **Skin** are icon buttons instead of text buttons: brush for the accent, sun / moon / star for the skin.
- The window can be resized by dragging. Mode changes and button clicks no longer change the window size.
- Changing `Overlay X` / `Overlay Y` in settings moves the window right away. Dragging keeps the new position without jumps.
- Added a Swarm Timer entry to the Openplanet main menu bar (`Show in Main Menu`).
- Script files moved to `src/` subfolders; the `.op` package stays flat.
- Added `UI Size` presets like Event Calendar (Very Small to Huge) plus `Custom scale`.
- Added a Python test suite (flow model, static contract, packaging).

### 1.1.0 - 2026-12-28

- Overlay is visible by default.
- Obsidian carbon shell with blue accent.
- In-overlay Theme button.
- Timer loop reduced to 4 Hz.

### 1.0.0 - Initial

- First public implementation.

## License

MIT License - feel free to modify and distribute!
