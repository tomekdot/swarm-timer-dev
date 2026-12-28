bool g_isInitialized = false;
bool g_showOverlay = false;

// Stopwatch state: counts up only.
float g_elapsedSeconds = 0.0f;
bool g_isRunning = false;
float g_taskAccum = 0.0f;
int g_unsavedTaskSeconds = 0;

float g_overlayScale = 1.0f;
bool g_lockCompleted = false;
bool g_useDefaultTheme = false;
bool g_autoScale = true;
float g_autoScaleMin = 0.8f;
float g_autoScaleMax = 1.8f;

uint64 g_lastSettingsUpdate = 0;

vec2 g_overlayPos = vec2(100, 100);
vec2 g_overlaySize = vec2(240, 190);
vec2 g_lastAppliedPos = vec2(-99999.0f, -99999.0f);
float g_lastEffScale = 0.0f;

UI::Font@ g_timerFont = null;
int g_timerFontSizeCached = 0;
bool g_timerFontNeedsReload = false;
int g_timerFontSizePending = 0;

array<VirtualKey> g_keysDown;

bool g_clearAllConfirm = false;
uint64 g_clearAllConfirmUntil = 0;

// Activity and AFK auto-pause.
uint64 g_lastActivityMs = 0;
bool g_afkPaused = false;
int g_afkMinutes = 10;

// Visibility: 0 = full window, 1 = header only, 2 = hidden.
int g_visState = 0;

// Auto task from game context.
bool g_autoContextTask = true;
string g_lastAutoTaskKey = "";
int g_autoTaskIndex = -1;

// Auto tracking: start/stop the timer with the detected game context.
bool g_autoTracking = true;
bool g_autoPausedBySystem = false;
bool g_hasContext = false;
bool g_manualPause = false;

// Layout save throttle.
uint64 g_lastLayoutSave = 0;
