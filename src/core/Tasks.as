class Task {
    string text;
    bool done;
    int elapsedSeconds;
    int todaySeconds;
    string day;

    Task() { elapsedSeconds = 0; todaySeconds = 0; day = ""; }
    Task(const string &in t, bool d=false, int e=0, int td=0, const string &in dy="") {
        text = t; done = d; elapsedSeconds = e; todaySeconds = td; day = dy;
    }

    Json::Value ToJson() {
        Json::Value o = Json::Object();
        o["text"] = text;
        o["done"] = done;
        o["elapsed"] = elapsedSeconds;
        o["today"] = todaySeconds;
        o["day"] = day;
        return o;
    }
}

class DayStat {
    string date;
    int seconds;

    DayStat() { seconds = 0; }
    DayStat(const string &in d, int s) { date = d; seconds = s; }

    Json::Value ToJson() {
        Json::Value o = Json::Object();
        o["date"] = date;
        o["seconds"] = seconds;
        return o;
    }
}

class TimelineEntry {
    string date;
    int start;
    int seconds;
    string task;

    TimelineEntry() {}
    TimelineEntry(const string &in d, int st, int sec, const string &in tk) {
        date = d; start = st; seconds = sec; task = tk;
    }

    Json::Value ToJson() {
        Json::Value o = Json::Object();
        o["date"] = date;
        o["start"] = start;
        o["seconds"] = seconds;
        o["task"] = task;
        return o;
    }
}

array<Task@> g_tasks;
array<DayStat@> g_history;
array<TimelineEntry@> g_timeline;
string g_newTaskText = "";
int g_activeTaskIndex = -1;
const string TASKS_FILE = IO::FromStorageFolder("SwarmTimerTasks.json");
const string HISTORY_FILE = IO::FromStorageFolder("SwarmTimerHistory.json");
const string META_FILE = IO::FromStorageFolder("SwarmTimerMeta.json");
const string TIMELINE_FILE = IO::FromStorageFolder("SwarmTimerTimeline.json");
const int HISTORY_MAX_DAYS = 365;

bool g_focusNewTaskInput = false;

string Pad2Date(int v) {
    if (v < 10) return "0" + v;
    return "" + v;
}

string GetTodayDate() {
    auto info = Time::Parse(Time::Stamp);
    return info.Year + "-" + Pad2Date(info.Month) + "-" + Pad2Date(info.Day);
}

void LoadTasks() {
    g_tasks.RemoveRange(0, g_tasks.Length);
    g_activeTaskIndex = -1;
    Json::Value data = Json::FromFile(TASKS_FILE);
    if (data.GetType() == Json::Type::Array) {
        for (uint i = 0; i < data.Length; i++) {
            string t = data[i].HasKey("text") ? string(data[i]["text"]) : "";
            bool d = data[i].HasKey("done") ? bool(data[i]["done"]) : false;
            int e = data[i].HasKey("elapsed") ? int(data[i]["elapsed"]) : 0;
            int td = data[i].HasKey("today") ? int(data[i]["today"]) : 0;
            string dy = data[i].HasKey("day") ? string(data[i]["day"]) : "";
            g_tasks.InsertLast(Task(t, d, e, td, dy));
        }
    }
}

void SaveTasks() {
    Json::Value arr = Json::Array();
    for (uint i = 0; i < g_tasks.Length; i++) {
        arr.Add(g_tasks[i].ToJson());
    }
    Json::ToFile(TASKS_FILE, arr);
    g_unsavedTaskSeconds = 0;
}

void LoadHistory() {
    g_history.RemoveRange(0, g_history.Length);
    Json::Value data = Json::FromFile(HISTORY_FILE);
    if (data.GetType() == Json::Type::Array) {
        for (uint i = 0; i < data.Length; i++) {
            string d = data[i].HasKey("date") ? string(data[i]["date"]) : "";
            int s = data[i].HasKey("seconds") ? int(data[i]["seconds"]) : 0;
            if (d.Length > 0) g_history.InsertLast(DayStat(d, s));
        }
    }
}

void SaveHistory() {
    Json::Value arr = Json::Array();
    for (uint i = 0; i < g_history.Length; i++) {
        arr.Add(g_history[i].ToJson());
    }
    Json::ToFile(HISTORY_FILE, arr);
}

DayStat@ GetOrCreateTodayStat() {
    string today = GetTodayDate();
    for (uint i = 0; i < g_history.Length; i++) {
        if (g_history[i].date == today) return g_history[i];
    }
    DayStat@ stat = DayStat(today, 0);
    g_history.InsertLast(stat);
    return stat;
}

void LoadTimeline() {
    g_timeline.RemoveRange(0, g_timeline.Length);
    Json::Value data = Json::FromFile(TIMELINE_FILE);
    if (data.GetType() == Json::Type::Array) {
        for (uint i = 0; i < data.Length; i++) {
            string d = data[i].HasKey("date") ? string(data[i]["date"]) : "";
            int st = data[i].HasKey("start") ? int(data[i]["start"]) : 0;
            int sec = data[i].HasKey("seconds") ? int(data[i]["seconds"]) : 0;
            string tk = data[i].HasKey("task") ? string(data[i]["task"]) : "";
            if (d.Length > 0) g_timeline.InsertLast(TimelineEntry(d, st, sec, tk));
        }
    }
}

void SaveTimeline() {
    Json::Value arr = Json::Array();
    for (uint i = 0; i < g_timeline.Length; i++) {
        arr.Add(g_timeline[i].ToJson());
    }
    Json::ToFile(TIMELINE_FILE, arr);
}

// Appends focus time to the day timeline. Consecutive seconds on the same
// task (gap under 2 minutes) are merged into one entry.
void AddTimelineSeconds(const string &in label, int seconds) {
    string today = GetTodayDate();
    int now = int(Time::Stamp);
    int n = int(g_timeline.Length);
    if (n > 0) {
        TimelineEntry@ last = g_timeline[n - 1];
        if (last.date == today && last.task == label && (last.start + last.seconds + 120) >= now) {
            last.seconds += seconds;
            return;
        }
    }
    g_timeline.InsertLast(TimelineEntry(today, now - seconds, seconds, label));
}

void PruneHistory() {
    int64 now = Time::Stamp;
    int64 cutoff = now - (int64(HISTORY_MAX_DAYS) * 86400);
    string cutoffDate = GetTodayDate();
    // Simple rule: drop entries older than 365 days by date string compare.
    auto info = Time::Parse(cutoff);
    cutoffDate = info.Year + "-" + Pad2Date(info.Month) + "-" + Pad2Date(info.Day);
    for (int i = int(g_history.Length) - 1; i >= 0; i--) {
        if (g_history[i].date < cutoffDate) g_history.RemoveAt(i);
    }
    for (int i = int(g_timeline.Length) - 1; i >= 0; i--) {
        if (g_timeline[i].date < cutoffDate) g_timeline.RemoveAt(i);
    }
}

// Adds focus time to the active task and to today's history, saves at most every 10 seconds.
void AddFocusSeconds(int seconds) {
    string today = GetTodayDate();
    DayStat@ dayStat = GetOrCreateTodayStat();
    dayStat.seconds += seconds;

    if (g_activeTaskIndex >= 0 && g_activeTaskIndex < int(g_tasks.Length)) {
        Task@ t = g_tasks[g_activeTaskIndex];
        if (t.day != today) {
            t.day = today;
            t.todaySeconds = 0;
        }
        t.elapsedSeconds += seconds;
        t.todaySeconds += seconds;
    }

    string label = GetActiveTaskName();
    AddTimelineSeconds(label, seconds);

    g_unsavedTaskSeconds += seconds;
    if (g_unsavedTaskSeconds >= 10) {
        SaveTasks();
        PruneHistory();
        SaveHistory();
        SaveTimeline();
    }
}

void SaveTaskTimeNow() {
    SaveTasks();
    PruneHistory();
    SaveHistory();
    SaveTimeline();
}

string GetActiveTaskName() {
    if (g_activeTaskIndex < 0 || g_activeTaskIndex >= int(g_tasks.Length)) return "No task selected";
    return g_tasks[g_activeTaskIndex].text;
}

int GetTotalFocusSeconds() {
    int total = 0;
    for (uint i = 0; i < g_tasks.Length; i++) {
        total += g_tasks[i].elapsedSeconds;
    }
    return total;
}

int GetTodayFocusSeconds() {
    string today = GetTodayDate();
    for (uint i = 0; i < g_history.Length; i++) {
        if (g_history[i].date == today) return g_history[i].seconds;
    }
    return 0;
}

int GetTodayTaskSeconds(int index) {
    if (index < 0 || index >= int(g_tasks.Length)) return 0;
    if (g_tasks[index].day != GetTodayDate()) return 0;
    return g_tasks[index].todaySeconds;
}

void ResetTaskTimes() {
    for (uint i = 0; i < g_tasks.Length; i++) {
        g_tasks[i].elapsedSeconds = 0;
        g_tasks[i].todaySeconds = 0;
        g_tasks[i].day = "";
    }
    g_history.RemoveRange(0, g_history.Length);
    g_timeline.RemoveRange(0, g_timeline.Length);
    SaveTaskTimeNow();
}

// Auto task from game context: reuses an existing task with the same name, or adds one.
int FindOrAddTask(const string &in text) {
    for (uint i = 0; i < g_tasks.Length; i++) {
        if (g_tasks[i].text == text) return int(i);
    }
    g_tasks.InsertLast(Task(text, false, 0, 0, ""));
    SaveTasks();
    return int(g_tasks.Length) - 1;
}

string BuildSummaryText() {
    string text = "Swarm Timer summary " + GetTodayDate() + "\n";
    text += "Current timer: " + FormatTime(int(g_elapsedSeconds)) + " (" + (g_isRunning ? "Running" : "Paused") + ")\n";
    text += "Today: " + FormatTime(GetTodayFocusSeconds()) + "\n";
    text += "Total focus: " + FormatTime(GetTotalFocusSeconds()) + "\n\n";
    for (uint i = 0; i < g_tasks.Length; i++) {
        text += g_tasks[i].text + " - total " + FormatTime(g_tasks[i].elapsedSeconds);
        text += ", today " + FormatTime(GetTodayTaskSeconds(i)) + "\n";
    }
    return text;
}

// Last-seen timestamp for the resume message.
int64 g_lastSeenStamp = 0;

void LoadMeta() {
    g_lastSeenStamp = 0;
    Json::Value data = Json::FromFile(META_FILE);
    if (data.GetType() == Json::Type::Object && data.HasKey("lastSeen")) {
        g_lastSeenStamp = int64(int(data["lastSeen"]));
    }
}

void SaveMeta() {
    Json::Value root = Json::Object();
    root["lastSeen"] = int(Time::Stamp);
    Json::ToFile(META_FILE, root);
}
