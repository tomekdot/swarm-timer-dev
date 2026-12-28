void MarkActivity() {
    g_lastActivityMs = Time::Now;
}

void StartTimer() {
    g_isRunning = true;
    g_afkPaused = false;
    g_manualPause = false;
    MarkActivity();
    print("Swarm Timer: running");
}

void PauseTimer() {
    g_isRunning = false;
    MarkActivity();
    SaveTaskTimeNow();
    print("Swarm Timer: paused");
}

void TogglePause() {
    if (g_isRunning) {
        // Manual pause: auto tracking does not restart the timer.
        g_manualPause = true;
        g_autoPausedBySystem = false;
        PauseTimer();
    } else {
        StartTimer();
    }
}

void ResetTimer() {
    g_isRunning = false;
    g_afkPaused = false;
    g_manualPause = true;
    g_elapsedSeconds = 0.0f;
    g_taskAccum = 0.0f;
    MarkActivity();
    SaveTaskTimeNow();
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
    MarkActivity();

    while (true) {
        if (g_timerFontNeedsReload) {
            @g_timerFont = UI::LoadFont("DroidSans-Bold.ttf", g_timerFontSizePending);
            g_timerFontSizeCached = g_timerFontSizePending;
            g_timerFontNeedsReload = false;
        }

        uint64 now = Time::Now;

        // AFK auto-pause: after N minutes with no key press or UI action.
        if (g_isRunning && g_afkMinutes > 0) {
            uint64 idleMs = now - g_lastActivityMs;
            if (idleMs >= uint64(g_afkMinutes) * 60000) {
                g_afkPaused = true;
                PauseTimer();
                UI::ShowNotification(Icons::Clock + " Swarm Timer", "Paused after " + g_afkMinutes + " min of idle time", 4000);
            }
        }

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
