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

    ResetTimer();

    startnew(CoroutineFunc(TimerLoop));

    LoadTasks();

    g_isInitialized = true;
    LogVerbose("Plugin initialized successfully");
}

void LoadSettings() {
    g_overlayScale = Setting_PomodoroOverlayScale;
    g_autoScale = Setting_PomodoroAutoScale;
    g_autoScaleMin = Setting_PomodoroAutoScaleMin;
    g_autoScaleMax = Setting_PomodoroAutoScaleMax;
    g_lockCompleted = Setting_PomodoroLockCompletedTasks;
    g_useDefaultTheme = Setting_PomodoroUseDefaultTheme;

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
    if (!g_autoScale) {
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
        g_lastSettingsUpdate = Time::Now;
    }

    if (g_showOverlay) {
        RenderOverlay();
    }
}

void RenderMenu() {
    if (UI::MenuItem(Icons::Clock + " Swarm Timer", "", g_showOverlay)) {
        g_showOverlay = !g_showOverlay;
        Setting_PomodoroOverlayVisible = g_showOverlay;
    }
}

void OnKeyPress(bool down, VirtualKey key) {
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
        g_showOverlay = !g_showOverlay;
        Setting_PomodoroOverlayVisible = g_showOverlay;
        HotkeyToast(g_showOverlay ? "Overlay ON" : "Overlay OFF");
        return;
    }
    if (key == Setting_KeyCycleMode) {
        Setting_PomodoroOverlayMode = (Setting_PomodoroOverlayMode + 1) % 4;
        string modeName = "Unknown";
        if (Setting_PomodoroOverlayMode == 0) modeName = "Timer";
        else if (Setting_PomodoroOverlayMode == 1) modeName = "Tasks";
        else if (Setting_PomodoroOverlayMode == 2) modeName = "Compact";
        else if (Setting_PomodoroOverlayMode == 3) modeName = "Stats";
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
    SaveTasks();
}
