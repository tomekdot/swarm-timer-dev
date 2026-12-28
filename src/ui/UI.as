void DrawModeButton(int mode, const string &in icon, const string &in tooltip, float scale, const vec4 &in activeColor) {
    float buttonSize = 35 * scale;
    vec2 buttonVec = vec2(buttonSize, buttonSize);
    bool active = (Setting_PomodoroOverlayMode == mode);
    int pushes = 0;
    if (active) {
        UI::PushStyleColor(UI::Col::Button, activeColor);
        UI::PushStyleColor(UI::Col::ButtonHovered, _Lighten(activeColor, 0.12f));
        UI::PushStyleColor(UI::Col::ButtonActive, _Darken(activeColor, 0.12f));
        UI::PushStyleColor(UI::Col::Text, vec4(1.0f, 1.0f, 1.0f, 1.0f));
        pushes = 4;
    }
    bool clicked = UI::Button(icon, buttonVec);
    if (pushes > 0) UI::PopStyleColor(pushes);
    if (clicked) Setting_PomodoroOverlayMode = mode;
    if (UI::IsItemHovered()) UI::SetTooltip(tooltip);
}

void RenderModeSwitcher(float scale, const vec4 &in activeColor) {
    DrawModeButton(0, Icons::Clock, "Timer", scale, activeColor);
    UI::SameLine();
    DrawModeButton(1, Icons::Briefcase, "Tasks", scale, activeColor);
    UI::SameLine();
    DrawModeButton(2, Icons::Sliders, "Compact Mode", scale, activeColor);
    UI::SameLine();
    DrawModeButton(3, Icons::BarChart, "Stats", scale, activeColor);
    UI::SameLine();
    DrawModeButton(4, Icons::ClockO, "Time only", scale, activeColor);
    UI::SameLine();
    float iconBtn = 35 * scale;
    if (UI::Button(Icons::PaintBrush, vec2(iconBtn, iconBtn))) {
        Setting_PomodoroTheme = (Setting_PomodoroTheme + 1) % 4;
    }
    if (UI::IsItemHovered()) UI::SetTooltip("Theme: cycle accent colour");
    UI::SameLine();
    string skinIcon = Icons::Star;
    if (Setting_PomodoroThemeKind == 0) skinIcon = Icons::Sun;
    else if (Setting_PomodoroThemeKind == 1) skinIcon = Icons::MoonO;
    if (UI::Button(skinIcon, vec2(iconBtn, iconBtn))) {
        Setting_PomodoroThemeKind = (Setting_PomodoroThemeKind + 1) % 3;
    }
    if (UI::IsItemHovered()) UI::SetTooltip("Skin: Classic / Obsidian / Galaxy");
}

void RenderOverlay() {
    vec4 primaryColor = GetPrimaryColor();
    vec4 titleBg, btnColor, btnHover, btnActive, frameBg, windowBg, textCol, checkCol;
    GetThemePalette(titleBg, btnColor, btnHover, btnActive, frameBg, windowBg, textCol, checkCol);
    vec4 textDisabledCol = vec4(textCol.x, textCol.y, textCol.z, Math::Min(textCol.w, 0.6f));

    float effScale = g_overlayScale;
    if (g_autoScale) {
        float targetW = 360.0f, targetH = 240.0f;
        if (Setting_PomodoroOverlayMode == 1) targetH = 300.0f; // Tasks
        else if (Setting_PomodoroOverlayMode == 2) targetH = 120.0f; // Compact
        else if (Setting_PomodoroOverlayMode == 3) targetH = 280.0f; // Stats
        float fitW = float(Display::GetWidth()) * 0.30f / targetW;
        float fitH = float(Display::GetHeight()) * 0.35f / targetH;
        effScale = Math::Clamp(Math::Min(fitW, fitH), g_autoScaleMin, g_autoScaleMax);
    }

    bool scaleChanged = Math::Abs(effScale - g_lastEffScale) > 0.001f;
    g_lastEffScale = effScale;

    UI::PushStyleVar(UI::StyleVar::WindowPadding, vec2(12 * effScale, 12 * effScale));
    UI::PushStyleVar(UI::StyleVar::ItemSpacing, vec2(8 * effScale, 6 * effScale));
    UI::PushStyleVar(UI::StyleVar::FramePadding, vec2(6 * effScale, 4 * effScale));
    int colorsPushed = 0;
    if (!g_useDefaultTheme) {
        UI::PushStyleColor(UI::Col::WindowBg, windowBg); colorsPushed++;
        UI::PushStyleColor(UI::Col::TitleBgActive, titleBg); colorsPushed++;
        UI::PushStyleColor(UI::Col::Button, btnColor); colorsPushed++;
        UI::PushStyleColor(UI::Col::ButtonHovered, btnHover); colorsPushed++;
        UI::PushStyleColor(UI::Col::ButtonActive, btnActive); colorsPushed++;
        UI::PushStyleColor(UI::Col::FrameBg, frameBg); colorsPushed++;
        UI::PushStyleColor(UI::Col::Text, textCol); colorsPushed++;
        UI::PushStyleColor(UI::Col::TextDisabled, textDisabledCol); colorsPushed++;
        UI::PushStyleColor(UI::Col::CheckMark, checkCol); colorsPushed++;
        UI::PushStyleColor(UI::Col::PlotHistogram, primaryColor); colorsPushed++;
    }

    vec2 desiredPos = Setting_PomodoroPositionUseTyped
        ? vec2(float(Setting_PomodoroOverlayPositionX_Typed), float(Setting_PomodoroOverlayPositionY_Typed))
        : vec2(float(Setting_PomodoroOverlayPositionX), float(Setting_PomodoroOverlayPositionY));
    // Apply the position when the setting changes. Otherwise the window stays
    // where the user dragged it.
    bool posChanged = (desiredPos.x != g_lastAppliedPos.x || desiredPos.y != g_lastAppliedPos.y);
    if (posChanged) g_lastAppliedPos = desiredPos;
    UI::SetNextWindowPos(int(desiredPos.x), int(desiredPos.y), posChanged ? UI::Cond::Always : UI::Cond::FirstUseEver);

    float defW = 240.0f * effScale;
    float defH = 190.0f * effScale;
    if (Setting_PomodoroOverlayMode == 1) {
        defW = 400.0f * effScale;
        defH = 300.0f * effScale;
    } else if (Setting_PomodoroOverlayMode == 2) {
        defW = 200.0f * effScale;
        defH = 100.0f * effScale;
    } else if (Setting_PomodoroOverlayMode == 3) {
        defW = 320.0f * effScale;
        defH = 330.0f * effScale;
    } else if (Setting_PomodoroOverlayMode == 4) {
        defW = 160.0f * effScale;
        defH = 70.0f * effScale;
    }
    bool headerOnly = (g_visState == 1);
    if (headerOnly) {
        defW = 180.0f * effScale;
        defH = 44.0f * effScale;
    }
    // Use the saved size from a previous drag if there is one.
    if (!scaleChanged && !headerOnly && Setting_PomodoroWindowWidth > 40 && Setting_PomodoroWindowHeight > 30) {
        defW = float(Setting_PomodoroWindowWidth);
        defH = float(Setting_PomodoroWindowHeight);
    }
    // Size follows the UI Size setting (or the header-only view) when it changes.
    // Otherwise the window keeps its size and can be drag-resized freely.
    UI::SetNextWindowSize(int(defW), int(defH), scaleChanged ? UI::Cond::Always : UI::Cond::FirstUseEver);

    UI::WindowFlags windowFlags = UI::WindowFlags::NoCollapse;

    bool windowOpen = UI::Begin("Swarm Timer", g_showOverlay, windowFlags);
    if (windowOpen) {
        g_overlaySize = UI::GetWindowSize();
        g_overlayPos = UI::GetWindowPos();

        if (headerOnly) {
            UI::Text(FormatTime(int(g_elapsedSeconds)) + "  " + GetStatusLabel());
            if (UI::IsItemHovered()) UI::SetTooltip("Swarm Timer (header only). Ctrl + F9 for full window.");
        } else {
            RenderModeSwitcher(effScale, primaryColor);
            UI::Separator();

            if (Setting_PomodoroOverlayMode == 1) {
                RenderTasksUI(effScale);
            } else if (Setting_PomodoroOverlayMode == 2) {
                RenderCompactUI(effScale);
            } else if (Setting_PomodoroOverlayMode == 3) {
                RenderStatsUI(effScale);
            } else if (Setting_PomodoroOverlayMode == 4) {
                RenderTimeOnlyUI(effScale);
            } else {
                RenderTimerUI(effScale);
            }
        }

        // Remember a manual drag/resize (throttled to once per second).
        if (Time::Now - g_lastLayoutSave > 1000) {
            int w = int(g_overlaySize.x);
            int h = int(g_overlaySize.y);
            int px = int(g_overlayPos.x);
            int py = int(g_overlayPos.y);
            bool changed = (w != Setting_PomodoroWindowWidth) || (h != Setting_PomodoroWindowHeight);
            bool posChangedNow = (px != Setting_PomodoroOverlayPositionX) || (py != Setting_PomodoroOverlayPositionY);
            if (changed || posChangedNow) {
                if (!headerOnly) {
                    Setting_PomodoroWindowWidth = w;
                    Setting_PomodoroWindowHeight = h;
                }
                Setting_PomodoroOverlayPositionX = px;
                Setting_PomodoroOverlayPositionY = py;
                g_lastAppliedPos = g_overlayPos;
                g_lastLayoutSave = Time::Now;
            }
        }
    }
    UI::End();

    if (colorsPushed > 0) UI::PopStyleColor(colorsPushed);
    UI::PopStyleVar(3);
}

void RenderTimeOnlyUI(float scale) {
    PushTimerFont();
    UI::Text(FormatTime(int(g_elapsedSeconds)));
    PopTimerFont();
}

string GetStatusLabel() {
    return g_isRunning ? "Running" : "Paused";
}

// ===== Tasks UI (Mode 1) =====
void RenderTasksUI(float scale) {
    RenderCompactTimerHeader(scale);
    UI::Separator();
    RenderTasksPanelOnly(scale);
}

// ===== Compact UI (Mode 2) =====
void RenderCompactUI(float scale) {
    PushTimerFont();
    UI::Text(FormatTime(int(g_elapsedSeconds)));
    PopTimerFont();

    UI::Text(GetStatusLabel());

    if (Setting_CompactShowButtons) {
        UI::Dummy(vec2(0, 4 * scale));
        float btn = 40 * scale;
        if (g_isRunning) {
            if (UI::Button(Icons::Pause, vec2(btn, btn))) PauseTimer();
        } else {
            if (UI::Button(Icons::Play, vec2(btn, btn))) StartTimer();
        }
        UI::SameLine();
        if (UI::Button(Icons::Refresh, vec2(btn, btn))) ResetTimer();
    }

    if (Setting_CompactShowTasks) {
        UI::Separator();
        RenderTasksPanelOnly(scale);
    }
}

void RenderCompactTimerHeader(float scale) {
    UI::Text(GetStatusLabel() + ": " + FormatTime(int(g_elapsedSeconds)));
    UI::Text(GetActiveTaskName());

    float btn = 36 * scale;
    if (g_isRunning) {
        if (UI::Button(Icons::Pause, vec2(btn, btn))) PauseTimer();
        if (UI::IsItemHovered()) UI::SetTooltip("Pause");
    } else {
        if (UI::Button(Icons::Play, vec2(btn, btn))) StartTimer();
        if (UI::IsItemHovered()) UI::SetTooltip("Resume");
    }
    UI::SameLine();
    if (UI::Button(Icons::Refresh, vec2(btn, btn))) ResetTimer();
    if (UI::IsItemHovered()) UI::SetTooltip("Reset");
}

void RenderTasksPanelOnly(float scale) {
    vec4 primaryColor = GetPrimaryColor();

    UI::PushItemWidth(-90 * scale);
    bool addClicked = false;
    bool pressedEnter = false;
    if (g_focusNewTaskInput) {
        UI::SetKeyboardFocusHere();
        g_focusNewTaskInput = false;
    }
    string newVal = UI::InputText("##newtask", g_newTaskText, pressedEnter, UI::InputTextFlags::EnterReturnsTrue);
    if (newVal != g_newTaskText) g_newTaskText = newVal;
    UI::SameLine();
    if (UI::Button(Icons::Plus + " Add", vec2(80 * scale, 0))) addClicked = true;
    UI::PopItemWidth();
    if ((addClicked || pressedEnter)) {
        string trimmed = g_newTaskText.Trim();
        if (trimmed.Length > 0) {
            g_tasks.InsertLast(Task(trimmed, false, 0));
            g_newTaskText = "";
            if (g_activeTaskIndex < 0) g_activeTaskIndex = int(g_tasks.Length) - 1;
            SaveTasks();
            g_focusNewTaskInput = true;
        }
    }

    UI::Dummy(vec2(0, 6 * scale));

    if (UI::BeginChild("tasks-list", vec2(-1, 140 * scale))) {
        if (UI::BeginTable("tasks-table", 4, UI::TableFlags::SizingStretchProp)) {
            UI::TableSetupColumn("done", UI::TableColumnFlags::WidthFixed, 24 * scale);
            UI::TableSetupColumn("task", UI::TableColumnFlags::WidthStretch);
            UI::TableSetupColumn("time", UI::TableColumnFlags::WidthFixed, 64 * scale);
            UI::TableSetupColumn("del", UI::TableColumnFlags::WidthFixed, 40 * scale);
            for (int i = int(g_tasks.Length) - 1; i >= 0; i--) {
                UI::PushID(i);
                UI::TableNextRow();

                UI::TableNextColumn();
                bool isDone = g_tasks[i].done;
                if (g_lockCompleted && isDone) {
                    UI::BeginDisabled();
                    UI::Checkbox("##done" + i, isDone);
                    UI::EndDisabled();
                } else {
                    bool now = UI::Checkbox("##done" + i, isDone);
                    if (now != g_tasks[i].done) {
                        g_tasks[i].done = now;
                        SaveTasks();
                    }
                }

                UI::TableNextColumn();
                bool isActive = (g_activeTaskIndex == i);
                if (isActive) {
                    UI::PushStyleColor(UI::Col::Button, primaryColor);
                    UI::PushStyleColor(UI::Col::ButtonHovered, _Lighten(primaryColor, 0.12f));
                    UI::PushStyleColor(UI::Col::ButtonActive, _Darken(primaryColor, 0.12f));
                    UI::PushStyleColor(UI::Col::Text, vec4(1.0f, 1.0f, 1.0f, 1.0f));
                }
                if (UI::Button(g_tasks[i].text + "##select" + i, vec2(-1, 0))) {
                    g_activeTaskIndex = isActive ? -1 : i;
                    g_autoTaskIndex = -1;
                    SaveTasks();
                }
                if (isActive) UI::PopStyleColor(4);
                if (UI::IsItemHovered()) UI::SetTooltip("Set as the active task for the stopwatch");

                UI::TableNextColumn();
                UI::Text(FormatTime(g_tasks[i].elapsedSeconds));

                UI::TableNextColumn();
                if (UI::Button(Icons::Trash)) {
                    g_tasks.RemoveAt(i);
                    if (g_activeTaskIndex == i) g_activeTaskIndex = -1;
                    else if (g_activeTaskIndex > i) g_activeTaskIndex--;
                    SaveTasks();
                    UI::PopID();
                    continue;
                }
                UI::PopID();
            }
            UI::EndTable();
        }
    }
    UI::EndChild();

    UI::Text("Tasks: " + g_tasks.Length + "  |  Total focus: " + FormatTime(GetTotalFocusSeconds()));

    if (UI::Button("Clear completed")) {
        for (int i = int(g_tasks.Length) - 1; i >= 0; i--) {
            if (g_tasks[i].done) {
                g_tasks.RemoveAt(i);
                if (g_activeTaskIndex == i) g_activeTaskIndex = -1;
                else if (g_activeTaskIndex > i) g_activeTaskIndex--;
            }
        }
        SaveTasks();
    }
    UI::SameLine();
    if (!g_clearAllConfirm) {
        if (UI::Button("Clear all")) {
            g_clearAllConfirm = true;
            g_clearAllConfirmUntil = Time::Now + 3000;
        }
    } else {
        UI::PushStyleColor(UI::Col::Button, vec4(0.8f, 0.2f, 0.2f, 1.0f));
        bool doClear = UI::Button("Confirm clear (3s)");
        UI::PopStyleColor();
        if (doClear) {
            g_tasks.RemoveRange(0, g_tasks.Length);
            g_activeTaskIndex = -1;
            SaveTasks();
            g_clearAllConfirm = false;
        } else if (Time::Now > g_clearAllConfirmUntil) {
            g_clearAllConfirm = false;
        }
    }
}

void RenderTimerUI(float scale) {
    UI::Text(GetActiveTaskName());

    PushTimerFont();
    UI::Text(FormatTime(int(g_elapsedSeconds)));
    PopTimerFont();

    UI::Text(GetStatusLabel());

    UI::Text("Today: " + FormatTime(GetTodayFocusSeconds()));

    UI::Dummy(vec2(0, 8 * scale));

    if (Setting_CompactShowButtons) {
        string btnLabel = g_isRunning ? (Icons::Pause + " Pause") : (Icons::Play + " Resume");
        if (UI::Button(btnLabel, vec2(100 * scale, 32 * scale))) TogglePause();
        UI::SameLine();
        if (UI::Button(Icons::Refresh + " Reset", vec2(90 * scale, 32 * scale))) ResetTimer();
        if (UI::IsItemHovered()) UI::SetTooltip("Reset the stopwatch");
    }
}
