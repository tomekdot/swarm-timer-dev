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

int g_lastOverlayMode = -1;
float g_lastEffScale = 0.0f;
int g_lastScreenW = -1;
int g_lastScreenH = -1;
int g_autoFitFrames = 0;
int g_lastCompactMask = 0;

UI::Font@ g_timerFont = null;
int g_timerFontSizeCached = 0;
bool g_timerFontNeedsReload = false;
int g_timerFontSizePending = 0;

array<VirtualKey> g_keysDown;

bool g_clearAllConfirm = false;
uint64 g_clearAllConfirmUntil = 0;
