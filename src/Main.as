void LogVerbose(const string &in message) {
    if (Setting_VerboseLogging) {
        print("[Swarm Timer] " + message);
    }
}

void Main() {
    LogVerbose("Initializing plugin...");
    InitializePlugin();
}

void InitializePlugin() {
    if (g_isInitialized) return;

    LogVerbose("Setting up initial state...");

    LoadSettings();
    g_showOverlay = Setting_PomodoroOverlayVisible;
    g_visState = g_showOverlay ? 0 : 2;

    ResetTimer();
    g_manualPause = false;

    startnew(CoroutineFunc(TimerLoop));

    LoadTasks();
    LoadHistory();
    LoadTimeline();

    // One-time resume message after a break.
    LoadMeta();
    if (g_lastSeenStamp > 0) {
        int64 gap = Time::Stamp - g_lastSeenStamp;
        if (gap >= 60) {
            int mins = int(gap / 60);
            string msg = "Resumed after " + mins + " min break";
            if (mins >= 120) msg = "Resumed after " + (mins / 60) + " h break";
            UI::ShowNotification(Icons::Clock + " Swarm Timer", msg, 5000);
        }
    }

    g_isInitialized = true;
    LogVerbose("Plugin initialized successfully");
}

void LoadSettings() {
    if (Setting_PomodoroUISize == EUiScale::Custom) {
        g_overlayScale = Setting_PomodoroOverlayScale;
    } else {
        g_overlayScale = UiScaleValue(Setting_PomodoroUISize);
    }
    g_autoScale = Setting_PomodoroAutoScale;
    g_autoScaleMin = Setting_PomodoroAutoScaleMin;
    g_autoScaleMax = Setting_PomodoroAutoScaleMax;
    g_lockCompleted = Setting_PomodoroLockCompletedTasks;
    g_useDefaultTheme = Setting_PomodoroUseDefaultTheme;
    g_afkMinutes = Setting_PomodoroAfkMinutes;
    g_autoContextTask = Setting_PomodoroAutoContextTask;
    g_autoTracking = Setting_PomodoroAutoTracking;

    if (Setting_PomodoroCustomTimerText) {
        if (g_timerFont is null || Setting_PomodoroTimerTextSize != g_timerFontSizeCached) {
            g_timerFontSizePending = Setting_PomodoroTimerTextSize;
            g_timerFontNeedsReload = true;
        }
    } else {
        @g_timerFont = null;
    }

    if (Setting_PomodoroPositionUseTyped) {
        g_overlayPos = vec2(float(Setting_PomodoroOverlayPositionX_Typed), float(Setting_PomodoroOverlayPositionY_Typed));
    } else {
        g_overlayPos = vec2(float(Setting_PomodoroOverlayPositionX), float(Setting_PomodoroOverlayPositionY));
    }

    LogVerbose("Settings loaded - Theme: " + Setting_PomodoroTheme);
}

void PushTimerFont() {
    if (Setting_PomodoroCustomTimerText && g_timerFont !is null) {
        UI::PushFont(g_timerFont);
    } else {
        UI::PushFont(UI::Font::DefaultBold);
    }
}

void PopTimerFont() {
    UI::PopFont();
}

void SaveSettings() {
    if (Setting_PomodoroUISize == EUiScale::Custom) {
        Setting_PomodoroOverlayScale = g_overlayScale;
    }
    Setting_PomodoroLockCompletedTasks = g_lockCompleted;
    Setting_PomodoroOverlayVisible = g_showOverlay;
    int px = int(g_overlayPos.x);
    int py = int(g_overlayPos.y);
    Setting_PomodoroOverlayPositionX = px;
    Setting_PomodoroOverlayPositionY = py;
    Setting_PomodoroOverlayPositionX_Typed = px;
    Setting_PomodoroOverlayPositionY_Typed = py;
    Setting_PomodoroUseDefaultTheme = g_useDefaultTheme;
}

void Render() {
    if (!g_isInitialized) return;

    if (Time::Now - g_lastSettingsUpdate > 1000) {
        LoadSettings();
        UpdateContextTask();
        g_lastSettingsUpdate = Time::Now;
    }

    if (g_showOverlay) {
        RenderOverlay();
    }
}

// Removes ManiaPlanet colour/format codes like $fff or $s from map names.
string StripFormatCodes(const string &in input) {
    string outp = "";
    for (int i = 0; i < input.Length; i++) {
        if (input[i] == 0x24 && i + 1 < input.Length) {
            uint8 c = input[i + 1];
            if (c == 0x24) { outp += "$"; i++; continue; }
            string lower = input.SubStr(i + 1, 1).ToLower();
            if (lower == "z" || lower == "s" || lower == "o" || lower == "i" ||
                lower == "w" || lower == "n" || lower == "m" || lower == "g" ||
                lower == "t" || lower == "<" || lower == ">") { i++; continue; }
            if (i + 3 < input.Length) { i += 3; continue; }
            i = input.Length; continue;
        }
        outp += input.SubStr(i, 1);
    }
    return outp;
}

// When no manual task is active, selects a task named after the editor or map.
void UpdateContextTask() {
    auto app = GetApp();
    if (app is null) { g_hasContext = false; return; }

    string key = "";
    string label = "";
    bool playing = (app.CurrentPlayground !is null);
    if (playing && app.RootMap !is null && app.RootMap.MapInfo !is null) {
        string mapName = StripFormatCodes(string(app.RootMap.MapInfo.Name)).Trim();
        if (mapName.Length > 0) {
            key = "play:" + mapName;
            label = "[Play] " + mapName;
        }
    } else if (!playing && app.Editor !is null) {
        string editName = "";
        CGameCtnEditorFree@ ed = cast<CGameCtnEditorFree>(app.Editor);
        if (ed !is null && ed.Challenge !is null) {
            editName = StripFormatCodes(string(ed.Challenge.MapName)).Trim();
        }
        if (editName.Length > 0) {
            key = "editor:" + editName;
            label = "[Editor] " + editName;
        } else {
            key = "editor";
            label = "[Editor]";
        }
    }

    g_hasContext = (key.Length > 0);

    // Auto tracking: run in a map or the editor, pause outside them.
    if (g_autoTracking) {
        if (g_hasContext) {
            if (!g_isRunning && !g_manualPause) {
                if (!g_afkPaused || (Time::Now - g_lastActivityMs) < 2000) {
                    g_afkPaused = false;
                    g_autoPausedBySystem = false;
                    StartTimer();
                }
            }
        } else if (g_isRunning) {
            PauseTimer();
            g_autoPausedBySystem = true;
            print("Swarm Timer: auto-paused (no map or editor)");
        }
    }

    if (!g_autoContextTask) return;
    if (g_activeTaskIndex >= 0 && g_activeTaskIndex != g_autoTaskIndex) return;

    if (key.Length == 0 || key == g_lastAutoTaskKey) return;
    g_lastAutoTaskKey = key;
    int idx = FindOrAddTask(label);
    g_activeTaskIndex = idx;
    g_autoTaskIndex = idx;
    SaveTasks();
}

void RenderMenu() {
    // Skip the Plugins dropdown entry when the main menu bar already shows it.
    if (Setting_PomodoroShowInMainMenu) return;
    if (UI::MenuItem(Icons::Clock + " Swarm Timer", "", g_showOverlay)) {
        ToggleOverlayMenu();
    }
}

void RenderMenuMain() {
    if (!Setting_PomodoroShowInMainMenu) return;
    if (UI::MenuItem(Icons::Clock + " Swarm Timer", "", g_showOverlay)) {
        ToggleOverlayMenu();
    }
}

void ToggleOverlayMenu() {
    g_showOverlay = !g_showOverlay;
    if (g_showOverlay) g_visState = 0; else g_visState = 2;
    Setting_PomodoroOverlayVisible = g_showOverlay;
}

void OnKeyPress(bool down, VirtualKey key) {
    MarkActivity();
    // Resume automatically after an AFK pause or a menu pause.
    if (g_autoTracking && down && !g_isRunning && g_hasContext && (g_afkPaused || g_autoPausedBySystem)) {
        g_afkPaused = false;
        g_autoPausedBySystem = false;
        StartTimer();
    }
    if (!Setting_HotkeysEnabled) return;

    int idx = g_keysDown.Find(key);
    if (down) {
        if (idx < 0) g_keysDown.InsertLast(key);
        return;
    } else {
        if (idx >= 0) g_keysDown.RemoveAt(idx);
    }

    if (!ModifiersSatisfied()) return;

    if (key == Setting_KeyStartPause) {
        TogglePause();
        HotkeyToast(g_isRunning ? "Running" : "Paused");
        return;
    }
    if (key == Setting_KeyReset) {
        ResetTimer();
        HotkeyToast("Reset");
        return;
    }
    if (key == Setting_KeyToggleOverlay) {
        g_visState = (g_visState + 1) % 3;
        g_showOverlay = (g_visState != 2);
        Setting_PomodoroOverlayVisible = g_showOverlay;
        string visName = "Overlay: Full";
        if (g_visState == 1) visName = "Overlay: Header only";
        else if (g_visState == 2) visName = "Overlay: Hidden";
        HotkeyToast(visName);
        return;
    }
    if (key == Setting_KeyCycleMode) {
        Setting_PomodoroOverlayMode = (Setting_PomodoroOverlayMode + 1) % 5;
        string modeName = "Unknown";
        if (Setting_PomodoroOverlayMode == 0) modeName = "Timer";
        else if (Setting_PomodoroOverlayMode == 1) modeName = "Tasks";
        else if (Setting_PomodoroOverlayMode == 2) modeName = "Compact";
        else if (Setting_PomodoroOverlayMode == 3) modeName = "Stats";
        else if (Setting_PomodoroOverlayMode == 4) modeName = "Time only";
        HotkeyToast("Mode: " + modeName);
        return;
    }
}

bool ModifiersSatisfied() {
    bool haveCtrl = g_keysDown.Find(VirtualKey::Control) >= 0 || g_keysDown.Find(VirtualKey::LControl) >= 0 || g_keysDown.Find(VirtualKey::RControl) >= 0;
    bool haveShift = g_keysDown.Find(VirtualKey::Shift) >= 0 || g_keysDown.Find(VirtualKey::LShift) >= 0 || g_keysDown.Find(VirtualKey::RShift) >= 0;
    bool haveAlt = g_keysDown.Find(VirtualKey::Menu) >= 0 || g_keysDown.Find(VirtualKey::LMenu) >= 0 || g_keysDown.Find(VirtualKey::RMenu) >= 0;
    if (Setting_KeyRequireCtrl && !haveCtrl) return false;
    if (Setting_KeyRequireShift && !haveShift) return false;
    if (Setting_KeyRequireAlt && !haveAlt) return false;
    return true;
}

void HotkeyToast(const string &in msg) {
    if (!Setting_HotkeysShowToast) return;
    UI::ShowNotification(Icons::KeyboardO + " Swarm Timer", msg, 1200);
}

void OnDestroy() {
    SaveSettings();
    SaveTaskTimeNow();
    SaveMeta();
}
