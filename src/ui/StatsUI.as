void RenderStatsUI(float scale) {
    UI::Text("Focus time per task");
    UI::Separator();

    if (UI::BeginChild("stats-list", vec2(-1, 130 * scale))) {
        if (UI::BeginTable("stats-table", 3, UI::TableFlags::SizingStretchProp)) {
            UI::TableSetupColumn("task", UI::TableColumnFlags::WidthStretch);
            UI::TableSetupColumn("today", UI::TableColumnFlags::WidthFixed, 64 * scale);
            UI::TableSetupColumn("total", UI::TableColumnFlags::WidthFixed, 64 * scale);
            for (uint i = 0; i < g_tasks.Length; i++) {
                UI::TableNextRow();
                UI::TableNextColumn();
                UI::Text(g_tasks[i].text);
                UI::TableNextColumn();
                UI::Text(FormatTime(GetTodayTaskSeconds(int(i))));
                UI::TableNextColumn();
                UI::Text(FormatTime(g_tasks[i].elapsedSeconds));
            }
            UI::EndTable();
        }
        if (g_tasks.Length == 0) {
            UI::Text("No tasks yet.");
        }
    }
    UI::EndChild();

    UI::Dummy(vec2(0, 8 * scale));
    UI::Separator();

    if (UI::BeginTable("stats-summary", 2, UI::TableFlags::SizingStretchProp)) {
        UI::TableSetupColumn("Label", UI::TableColumnFlags::WidthStretch);
        UI::TableSetupColumn("Value", UI::TableColumnFlags::WidthStretch);

        UI::TableNextRow();
        UI::TableNextColumn(); UI::Text("Today");
        UI::TableNextColumn(); UI::Text(FormatTime(GetTodayFocusSeconds()));

        UI::TableNextRow();
        UI::TableNextColumn(); UI::Text("Total focus time");
        UI::TableNextColumn(); UI::Text(FormatTime(GetTotalFocusSeconds()));

        UI::TableNextRow();
        UI::TableNextColumn(); UI::Text("Current timer");
        UI::TableNextColumn(); UI::Text(FormatTime(int(g_elapsedSeconds)));

        UI::EndTable();
    }

    UI::Dummy(vec2(0, 8 * scale));
    UI::Separator();

    // Today timeline: what was done and when (chronological).
    UI::Text("Today timeline");
    if (UI::BeginChild("timeline-list", vec2(-1, 110 * scale))) {
        string today = GetTodayDate();
        int shown = 0;
        for (uint i = 0; i < g_timeline.Length; i++) {
            if (g_timeline[i].date != today) continue;
            auto tm = Time::Parse(int64(g_timeline[i].start));
            string when = Pad2(tm.Hour) + ":" + Pad2(tm.Minute);
            UI::Text(when + "  " + FormatTime(g_timeline[i].seconds) + "  " + g_timeline[i].task);
            shown++;
        }
        if (shown == 0) UI::Text("No entries yet.");
    }
    UI::EndChild();

    UI::Dummy(vec2(0, 8 * scale));
    UI::Separator();

    // Recent days history (newest last in data, show last 7 days with time).
    UI::Text("Recent days");
    if (UI::BeginChild("history-list", vec2(-1, 90 * scale))) {
        if (UI::BeginTable("history-table", 2, UI::TableFlags::SizingStretchProp)) {
            UI::TableSetupColumn("date", UI::TableColumnFlags::WidthStretch);
            UI::TableSetupColumn("time", UI::TableColumnFlags::WidthFixed, 80 * scale);
            int shown = 0;
            for (int i = int(g_history.Length) - 1; i >= 0 && shown < 14; i--) {
                if (g_history[i].seconds <= 0) continue;
                UI::TableNextRow();
                UI::TableNextColumn();
                UI::Text(g_history[i].date);
                UI::TableNextColumn();
                UI::Text(FormatTime(g_history[i].seconds));
                shown++;
            }
            UI::EndTable();
        }
    }
    UI::EndChild();

    UI::Dummy(vec2(0, 8 * scale));

    if (UI::Button("Copy summary")) {
        IO::SetClipboard(BuildSummaryText());
        UI::ShowNotification(Icons::Clock + " Swarm Timer", "Summary copied to clipboard", 2000);
    }
    UI::SameLine();
    if (UI::Button("Reset task times")) {
        ResetTaskTimes();
    }
    if (UI::IsItemHovered()) {
        UI::SetTooltip("This clears focus time and history.");
    }
}
