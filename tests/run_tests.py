#!/usr/bin/env python3
"""Swarm Timer 2.0 tests: flow model + static contract + .op packaging.

AngelScript has no offline compiler, so these tests do not execute the plugin's
script. They run a Python model of the flow logic, assert the source contract,
and build/verify the .op package. The final runtime proof is an in-game reload.
"""

from __future__ import annotations

import re
import subprocess
import sys
import zipfile
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
PLUGIN = ROOT


class FlowModel:
    def __init__(self) -> None:
        self.elapsed = 0.0
        self.running = False
        self.active = -1
        self.tasks: list[dict] = []
        self.unsaved = 0.0
        self.saves = 0

    def start(self) -> None:
        self.running = True

    def pause(self) -> None:
        self.running = False

    def toggle(self) -> None:
        self.running = not self.running

    def reset(self) -> None:
        self.elapsed = 0.0
        self.running = False
        # The plugin keeps task times on Reset; only the clock/timer accumulator resets.

    def set_active(self, index: int) -> None:
        if 0 <= index < len(self.tasks):
            self.active = index

    def add_focus(self, seconds: float) -> None:
        if self.active < 0 or self.active >= len(self.tasks):
            return
        self.tasks[self.active]["elapsed"] += seconds
        self.unsaved += seconds
        if self.unsaved >= 10.0:
            self.saves += 1
            self.unsaved = 0.0

    def advance(self, seconds: float) -> None:
        if self.running:
            self.elapsed += seconds
            self.add_focus(seconds)

    def total(self) -> float:
        return sum(float(t["elapsed"]) for t in self.tasks)


def fmt(seconds: int) -> str:
    seconds = max(0, seconds)
    h, rem = divmod(seconds, 3600)
    m, s = divmod(rem, 60)
    if h:
        return f"{h:02d}:{m:02d}:{s:02d}"
    return f"{m:02d}:{s:02d}"


def check(name: str, fn) -> None:
    fn()
    print(f"ok  {name}")


def expect(condition: bool, message: str) -> None:
    if not condition:
        raise AssertionError(message)


def test_start_accrues() -> None:
    m = FlowModel()
    m.start()
    m.advance(1.0)
    expect(abs(m.elapsed - 1.0) < 1e-6, "elapsed should be 1 after one second")
    expect(len(m.tasks) == 0, "no tasks means no focus entries")


def test_pause_freezes() -> None:
    m = FlowModel()
    m.start()
    m.advance(2.0)
    m.pause()
    m.advance(5.0)
    expect(abs(m.elapsed - 2.0) < 1e-6, "elapsed must freeze while paused")


def test_resume_continues() -> None:
    m = FlowModel()
    m.start()
    m.advance(2.0)
    m.pause()
    m.advance(100.0)
    m.toggle()
    m.advance(3.0)
    expect(abs(m.elapsed - 5.0) < 1e-6, "resume must continue from paused time")


def test_reset_clears_clock_only() -> None:
    m = FlowModel()
    m.tasks.append({"text": "A", "elapsed": 0.0})
    m.set_active(0)
    m.start()
    m.advance(4.0)
    m.reset()
    expect(m.elapsed == 0.0, "reset must clear the clock")
    expect(not m.running, "reset must stop the timer")
    expect(abs(m.tasks[0]["elapsed"] - 4.0) < 1e-6, "reset must not clear task focus time")


def test_no_active_task_ignores_focus() -> None:
    m = FlowModel()
    m.tasks.append({"text": "A", "elapsed": 0.0})
    m.start()
    m.advance(5.0)
    expect(m.tasks[0]["elapsed"] == 0.0, "focus must not be added without an active task")


def test_active_task_accumulates() -> None:
    m = FlowModel()
    m.tasks.extend([{"text": "A", "elapsed": 0.0}, {"text": "B", "elapsed": 0.0}])
    m.set_active(0)
    m.start()
    m.advance(3.0)
    m.set_active(1)
    m.advance(2.0)
    expect(abs(m.tasks[0]["elapsed"] - 3.0) < 1e-6, "active A should accumulate 3s")
    expect(abs(m.tasks[1]["elapsed"] - 2.0) < 1e-6, "active B should accumulate 2s")
    expect(abs(m.total() - 5.0) < 1e-6, "total focus should be 5s")


def test_save_throttle() -> None:
    m = FlowModel()
    m.tasks.append({"text": "A", "elapsed": 0.0})
    m.set_active(0)
    m.add_focus(9.0)
    expect(m.saves == 0, "should not save before 10s")
    m.add_focus(1.0)
    expect(m.saves == 1, "should save at the 10s threshold")
    m.add_focus(15.0)
    expect(m.saves == 2, "should save again after another 10s")


def test_format_time() -> None:
    expect(fmt(0) == "00:00", "0 -> 00:00")
    expect(fmt(5) == "00:05", "5 -> 00:05")
    expect(fmt(65) == "01:05", "65 -> 01:05")
    expect(fmt(3600) == "01:00:00", "3600 -> 01:00:00")
    expect(fmt(3661) == "01:01:01", "3661 -> 01:01:01")


def test_no_break_or_skip_state() -> None:
    m = FlowModel()
    m.start()
    m.advance(30.0)
    m.pause()
    m.advance(10.0)
    # The model has no break/skip transitions; advancing while paused cannot
    # create a session or a break.
    expect(not m.running, "paused stays paused")
    expect(len(m.tasks) == 0, "no automatic sessions/tasks")


def resolve(name: str) -> Path:
    direct = PLUGIN / name
    if direct.exists():
        return direct
    for p in sorted(PLUGIN.rglob(name)):
        if ".git" not in p.parts:
            return p
    raise FileNotFoundError(name)


def read(name: str) -> str:
    return resolve(name).read_text(encoding="utf-8", errors="replace")


def source_files() -> list[Path]:
    return sorted(p for p in PLUGIN.rglob("*.as") if ".git" not in p.parts)


def test_static_contract() -> None:
    info = read("info.toml")
    expect('name = "Swarm Timer"' in info, "info.toml name must be Swarm Timer")
    expect('version = "2.0.0"' in info, "info.toml version must be 2.0.0")

    all_as = "\n".join(read(p.name) for p in source_files())
    for forbidden in ("g_isBreak", "g_sessionsCompleted", "OnTimerComplete", "g_currentTime", "Setting_PomodoroThemeVariant"):
        expect(forbidden not in all_as, f"old countdown/break/skip symbol still present: {forbidden}")
    for forbidden in ("Setting_KeySkip", "Setting_ShortBreakDuration", "Setting_LongBreakDuration", "Setting_LongBreakInterval", "Setting_AutoStart"):
        expect(forbidden not in read("Settings.as"), f"old setting still present: {forbidden}")

    for required in ("g_elapsedSeconds", "AddFocusSeconds", "elapsedSeconds", "TogglePause", "FormatTime"):
        expect(required in all_as, f"missing flow symbol: {required}")
    for required in ("Setting_PomodoroThemeKind", "Setting_PomodoroGlassOpacity", "Setting_PomodoroButtonOpacity"):
        expect(required in read("Settings.as"), f"missing theme setting: {required}")

    settings = read("Settings.as")
    expect("int Setting_PomodoroThemeKind = 2;" in settings, "Galaxy (2) must be the default skin")
    expect("float Setting_PomodoroGlassOpacity = 0.45f;" in settings, "default Glass Opacity must be 0.45")
    expect("float Setting_PomodoroButtonOpacity = 0.14f;" in settings, "default Button opacity must be 0.14")

    theme = read("Theme.as")
    expect("Setting_PomodoroThemeKind == 2" in theme, "Theme.as must handle Galaxy")
    expect("Setting_PomodoroGlassOpacity" in theme and "Setting_PomodoroButtonOpacity" in theme, "Theme.as must use opacity settings")

    ui = read("UI.as")
    expect("Skin" in ui, "UI must expose a Skin button")
    expect("Setting_PomodoroThemeKind" in ui, "UI must cycle the skin")

    main = read("Main.as")
    expect("Swarm Timer" in main, "Main must log the new plugin name")
    expect("Setting_KeyStartPause" in main and "Setting_KeyReset" in main, "Main must wire F5/F6")
    expect("Setting_KeyToggleOverlay" in main and "Setting_KeyCycleMode" in main, "Main must wire F9/F10")

    readme = read("README.md")
    expect("Galaxy" in readme and "default" in readme.lower(), "README must document Galaxy default")
    expect("no limits" in readme.lower() or "No time limits" in readme, "README must state no limits")
    expect("tests" in readme.lower(), "README must document tests")


def test_packaging() -> None:
    result = subprocess.run(
        ["powershell.exe", "-NoProfile", "-ExecutionPolicy", "Bypass", "-File", "build-op.ps1"],
        cwd=PLUGIN,
        capture_output=True,
        text=True,
        timeout=120,
    )
    expect(result.returncode == 0, f"build-op.ps1 failed: {result.stdout}\n{result.stderr}")
    package = PLUGIN / "swarm-timer.op"
    expect(package.exists(), "expected swarm-timer.op in the plugin folder")
    expect(package.stat().st_size > 1000, "package is suspiciously small")

    with zipfile.ZipFile(package) as z:
        names = set(z.namelist())
        for required in ("Main.as", "Theme.as", "Settings.as", "State.as", "Timer.as", "UI.as", "Tasks.as", "StatsUI.as", "info.toml", "README.md", "CHANGELOG.md"):
            expect(required in names, f"package missing {required}")
        expect("README.md" in names and "CHANGELOG.md" in names, "package missing docs")
        expect(not any(n.endswith(".wav") for n in names), "2.0 package should not ship removed sound assets")


def main() -> int:
    tests = [
        ("start accrues time", test_start_accrues),
        ("pause freezes", test_pause_freezes),
        ("resume continues", test_resume_continues),
        ("reset clears clock only", test_reset_clears_clock_only),
        ("no active task ignores focus", test_no_active_task_ignores_focus),
        ("active task accumulates", test_active_task_accumulates),
        ("save throttle at 10s", test_save_throttle),
        ("format MM:SS / HH:MM:SS", test_format_time),
        ("no break/skip transitions", test_no_break_or_skip_state),
        ("static contract", test_static_contract),
        ("packaging", test_packaging),
    ]
    failed = 0
    for name, fn in tests:
        try:
            check(name, fn)
        except Exception as exc:  # noqa: BLE001 - test runner
            failed += 1
            print(f"FAIL {name}: {exc}")
    print(f"\n{len(tests) - failed}/{len(tests)} tests passed")
    return 1 if failed else 0


if __name__ == "__main__":
    raise SystemExit(main())