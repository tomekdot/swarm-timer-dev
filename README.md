# Swarm Timer for Openplanet

A simple stopwatch for Trackmania that counts time up. There are no limits, no countdown and no alarms. The timer shows only how much time has passed. Pause when you want a break. Time in pause is not counted.

## Features

- **Counts up only:** `MM:SS` or `HH:MM:SS`, with no time limit.
- **Running / Paused:** one state or the other. No forced breaks.
- **Tasks with focus time:** each task keeps its own total focus time. Click a task to make it the active task. Focus time goes to the active task while the timer runs.
- **Stats:** a table of focus time per task and a total focus time.
- **Four overlay modes:** Timer, Tasks, Compact, Stats.
- **Themes:** Classic, Obsidian and Galaxy (transparent glass). Galaxy is the default; the Skin button cycles skins, the Theme button cycles the accent.
- **Auto-scale / position saving** and a scalable window.
- **Hotkeys** (default require Ctrl).

## Overlay modes

- **Timer:** active task name, elapsed time, status (`Running` / `Paused`), `Pause` / `Resume` and `Reset`.
- **Tasks:** timer header plus the full task list. Each task shows its focus time and can be set as active.
- **Compact:** minimal view with elapsed time, status, action buttons and an optional task list.
- **Stats:** focus time per task, total focus time and current timer time.

Cycle modes with `Ctrl + F10` or the icon row at the top of the overlay. The active mode uses the accent colour.

## Theme

The dark shell is Obsidian carbon (`0.055, 0.055, 0.067` window, `0.17/0.21/0.26` button active/hover, light `0.92` text), matching the Event Calendar / GoalAdvent look. The accent is configurable:

- **Theme:** Green (0), Classic Blue (1), Blue (2), Purple (3). Default: Classic Blue.
- **Theme variant:** Light (0) or Obsidian dark (1). Default: dark.
- **Use Openplanet theme:** turn off custom colours and use the stock Openplanet style.

The **Theme** button in the overlay cycles the accent and keeps the dark shell.

## Launch / reload

- The overlay is **visible by default** (`Show overlay = true`). If it is not visible, use `Ctrl + F9` or open Openplanet -> **Plugins -> Swarm Timer** and toggle it.
- To update the plugin without closing the game, reload it in Openplanet. Do not kill `ManiaPlanet.exe`.
- Settings are saved when the plugin or game exits.

## Theme

The layout is shared; only the palette changes.

- **Classic** (0): light, stock-like surfaces with dark text.
- **Obsidian** (1): matte carbon (`0.055, 0.055, 0.067` window, `0.17/0.21/0.26` buttons, light `0.92` text), matching Event Calendar / GoalAdvent.
- **Galaxy** (2, default): one translucent glass sheet. `Glass Opacity` (0.15-0.80) is the window tint; `Button opacity` (0.05-0.60) frosts buttons, tabs and tiles. Intermediate containers stay transparent so the layers do not stack into an opaque wall.

The **Skin** button cycles Classic / Obsidian / Galaxy. The **Theme** button cycles the accent (Green, Classic Blue, Blue, Purple). `Use Openplanet theme` switches to the stock Openplanet style.

## Hotkeys (defaults)

- `Ctrl + F5`: Pause / Resume
- `Ctrl + F6`: Reset
- `Ctrl + F9`: Toggle overlay visibility
- `Ctrl + F10`: Cycle overlay mode

All hotkeys can be changed and the Ctrl/Shift/Alt requirements can be adjusted in the plugin settings.

## Useful settings

- **Overlay:** Show overlay, mode, position, scale, auto-scale, scalable window.
- **Appearance:** Theme (accent), UI Theme (Classic/Obsidian/Galaxy), Glass Opacity, Button opacity, use Openplanet theme, timer text size.
- **Compact:** show buttons, tasks list.
- **Hotkeys:** enable, toast, keys, modifier requirements.
- **Tasks:** lock completed tasks.

## Install

- Copy the folder `swarm-timer-dev` into `Openplanet4/Plugins/` and enable it in Openplanet -> Plugins, or use the `.op` package.
- Build the `.op` package from this folder in PowerShell:

  ```powershell
  powershell.exe -NoProfile -ExecutionPolicy Bypass -File build-op.ps1
  ```

  This creates `swarm-timer-v2.0.0.op` ready for upload.

## Tests

Run:

```powershell
python3 tests\run_tests.py
```

or, from the repo root, `python3 tests/run_tests.py`.

The suite covers the flow model (start, pause/resume, reset, active-task focus accumulation, 10-second save throttle, no active task, `MM:SS`/`HH:MM:SS` formatting, no break/skip transitions), the static contract (2.0.0 name/version, per-task `elapsedSeconds`, no `g_isBreak`/`OnTimerComplete`/skip path, Galaxy skin/opacity settings, hotkeys), and packaging (builds `swarm-timer-v2.0.0.op` and checks its contents).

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
- **Galaxy** is the default skin; add `UI Theme`, `Glass Opacity` and `Button opacity`, plus a Skin button to cycle Classic / Obsidian / Galaxy.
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
