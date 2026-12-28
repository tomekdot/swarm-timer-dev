void StartTimer() {
    g_isRunning = true;
    print("Swarm Timer: running");
}

void PauseTimer() {
    g_isRunning = false;
    SaveTasks();
    print("Swarm Timer: paused");
}

void TogglePause() {
    if (g_isRunning) {
        PauseTimer();
    } else {
        StartTimer();
    }
}

void ResetTimer() {
    g_isRunning = false;
    g_elapsedSeconds = 0.0f;
    g_taskAccum = 0.0f;
    SaveTasks();
    print("Swarm Timer: reset");
}

string Pad2(int v) {
    if (v < 10) return "0" + v;
    return "" + v;
}

string FormatTime(int totalSeconds) {
    if (totalSeconds < 0) totalSeconds = 0;
    int hours = totalSeconds / 3600;
    int minutes = (totalSeconds % 3600) / 60;
    int seconds = totalSeconds % 60;
    if (hours > 0) {
        return "" + hours + ":" + Pad2(minutes) + ":" + Pad2(seconds);
    }
    return Pad2(minutes) + ":" + Pad2(seconds);
}

void TimerLoop() {
    print("Swarm Timer: starting timer loop...");
    uint64 last = Time::Now;

    while (true) {
        if (g_timerFontNeedsReload) {
            @g_timerFont = UI::LoadFont("DroidSans-Bold.ttf", g_timerFontSizePending);
            g_timerFontSizeCached = g_timerFontSizePending;
            g_timerFontNeedsReload = false;
        }

        uint64 now = Time::Now;
        if (g_isRunning && now > last) {
            float dt = float(now - last) / 1000.0f;
            g_elapsedSeconds += dt;
            g_taskAccum += dt;

            int whole = int(g_taskAccum);
            if (whole > 0) {
                g_taskAccum -= float(whole);
                AddFocusSeconds(whole);
            }
        }
        last = now;
        sleep(200);
    }
}
