class Task {
    string text;
    bool done;
    int elapsedSeconds;

    Task() { elapsedSeconds = 0; }
    Task(const string &in t, bool d=false, int e=0) { text = t; done = d; elapsedSeconds = e; }

    Json::Value ToJson() {
        Json::Value o = Json::Object();
        o["text"] = text;
        o["done"] = done;
        o["elapsed"] = elapsedSeconds;
        return o;
    }
}

array<Task@> g_tasks;
string g_newTaskText = "";
int g_activeTaskIndex = -1;
const string TASKS_FILE = IO::FromStorageFolder("SwarmTimerTasks.json");

bool g_focusNewTaskInput = false;

void LoadTasks() {
    g_tasks.RemoveRange(0, g_tasks.Length);
    g_activeTaskIndex = -1;
    Json::Value data = Json::FromFile(TASKS_FILE);
    if (data.GetType() == Json::Type::Array) {
        for (uint i = 0; i < data.Length; i++) {
            string t = data[i].HasKey("text") ? string(data[i]["text"]) : "";
            bool d = data[i].HasKey("done") ? bool(data[i]["done"]) : false;
            int e = data[i].HasKey("elapsed") ? int(data[i]["elapsed"]) : 0;
            g_tasks.InsertLast(Task(t, d, e));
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

// Adds focus time to the active task and saves at most every 10 seconds.
void AddFocusSeconds(int seconds) {
    if (g_activeTaskIndex < 0 || g_activeTaskIndex >= int(g_tasks.Length)) return;
    g_tasks[g_activeTaskIndex].elapsedSeconds += seconds;
    g_unsavedTaskSeconds += seconds;
    if (g_unsavedTaskSeconds >= 10) {
        SaveTasks();
    }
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

void ResetTaskTimes() {
    for (uint i = 0; i < g_tasks.Length; i++) {
        g_tasks[i].elapsedSeconds = 0;
    }
    SaveTasks();
}
