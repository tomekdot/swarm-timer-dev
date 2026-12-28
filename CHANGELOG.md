# Changelog

## 2.0.0 - 2026-12-28
- Renamed the plugin to Swarm Timer.
- Counts up only; no limits, no break sessions, no alarms.
- Running / Paused states only.
- Each task keeps its own focus time.
- Stats show focus time per task; completed session counts removed.
- Removed progress bar, skip button and sound assets.
- Package output renamed to swarm-timer.op (fixed name, version stays in info.toml).
- Three skins: Classic, Obsidian and Galaxy (default); added `UI Theme`, `Glass Opacity`, `Button opacity`.
- Theme and Skin buttons are icons (brush, sun / moon / star) instead of text.
- Window is resizable by dragging; clicking buttons or changing mode no longer resizes it.
- Position X/Y settings move the window immediately; dragging keeps the position without jumps.
- Added Swarm Timer entry to the Openplanet main menu bar (`Show in Main Menu`).
- Script files moved to src/ subfolders; the .op package stays flat.
- Added UI Size presets like Event Calendar (Very Small to Huge) plus a Custom scale.
- Added auto tracking: starts in maps and the editor, pauses in menus; manual Pause stays paused.
- Added day timeline (when and what) shown in Stats as `Today timeline`.
- Added auto-pause after idle (default 10 min).
- Added daily history and Today focus time per task and overall.
- Added auto task from game context when no manual task is active: `[Play] <map>` while driving and `[Editor] <map>` with the edited map name in the editor.
- Added Time only mode and a 3-state Ctrl+F9 (Full -> Header only -> Hidden).
- Added Copy summary button and resume message after a break.
- Window size and position are saved after a manual drag.
- Added Python test suite (flow model, static contract, packaging).

## 1.1.0 - 2026-12-28
- Overlay visible by default; saved visibility applied at startup.
- Obsidian carbon shell with blue accent (Event Calendar / GoalAdvent look).
- In-overlay Theme button cycles the accent.
- Timer loop reduced to 4 Hz; settings refresh once per second.
- Fixed light-variant text/background contrast.
- Default mode Timer, default accent Classic Blue.

## 1.0.0 - Initial
- First public implementation
