void RenderStatsUI(float scale) {
    UI::Text("Focus time per task");
    UI::Separator();

    if (UI::BeginChild("stats-list", vec2(-1, 140 * scale))) {
        if (UI::BeginTable("stats-table", 2, UI::TableFlags::SizingStretchProp)) {
            UI::TableSetupColumn("task", UI::TableColumnFlags::WidthStretch);
            UI::TableSetupColumn("time", UI::TableColumnFlags::WidthFixed, 80 * scale);
            for (uint i = 0; i < g_tasks.Length; i++) {
                UI::TableNextRow();
                UI::TableNextColumn();
                UI::Text(g_tasks[i].text);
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
        UI::TableNextColumn(); UI::Text("Total focus time");
        UI::TableNextColumn(); UI::Text(FormatTime(GetTotalFocusSeconds()));

        UI::TableNextRow();
        UI::TableNextColumn(); UI::Text("Current timer");
        UI::TableNextColumn(); UI::Text(FormatTime(int(g_elapsedSeconds)));

        UI::EndTable();
    }

    UI::Dummy(vec2(0, 10 * scale));
    UI::Separator();

    if (UI::Button("Reset task times")) {
        ResetTaskTimes();
    }
    if (UI::IsItemHovered()) {
        UI::SetTooltip("This clears the focus time of every task.");
    }
}
