// UI size presets, same values as Event Calendar.
enum EUiScale {
    VerySmall   = 0,   // ~800x600  -> 0.55
    Small       = 1,   // ~1024x768 -> 0.70
    Medium      = 2,   // ~1280x720 -> 0.80
    Large       = 3,   // 1920x1080 -> 0.90
    ExtraLarge  = 4,   // 2560x1440 -> 1.00
    Huge        = 5,   // 4K        -> 1.20
    Custom      = 6    // own scale below
}

[Setting category="Appearance" name="UI Size" description="How big the overlay should be. Pick the option that matches your screen, or choose Custom for your own scale."]
EUiScale Setting_PomodoroUISize = EUiScale::ExtraLarge;

[Setting category="Appearance" name="Custom scale" description="Own UI scale (0.5-3.0). Used only when UI Size = Custom." min=0.5 max=3.0 if="Setting_PomodoroUISize Custom"]
float Setting_PomodoroOverlayScale = 1.0;

float UiScaleValue(EUiScale s) {
    if      (s == EUiScale::VerySmall)  return 0.55f;
    else if (s == EUiScale::Small)      return 0.70f;
    else if (s == EUiScale::Medium)     return 0.80f;
    else if (s == EUiScale::Large)      return 0.90f;
    else if (s == EUiScale::ExtraLarge) return 1.00f;
    else if (s == EUiScale::Huge)       return 1.20f;
    return 1.0f;
}

[Setting category="Overlay" name="Show overlay" description="Display the overlay window in-game"]
bool Setting_PomodoroOverlayVisible = true;

[Setting category="Overlay" name="Show in Main Menu" description="Show Swarm Timer in Openplanet's main menu bar"]
bool Setting_PomodoroShowInMainMenu = true;

[Setting category="Appearance" name="Theme" description="Accent: Green (0), Classic Blue (1), Blue (2), Purple (3). Applies to every skin."]
int Setting_PomodoroTheme = 1;

[Setting category="Appearance" name="UI Theme" description="Classic = stock-like light, Obsidian = matte carbon, Galaxy = transparent glass (default)" min=0 max=2]
int Setting_PomodoroThemeKind = 2;

[Setting category="Appearance" name="Glass Opacity" description="Galaxy only: window tint strength (0.15-0.80)" min=0.15 max=0.80]
float Setting_PomodoroGlassOpacity = 0.45f;

[Setting category="Appearance" name="Button opacity" description="Galaxy only: frost of buttons/tabs/tiles (0.05-0.60)" min=0.05 max=0.60]
float Setting_PomodoroButtonOpacity = 0.14f;

[Setting category="Appearance" name="Use Openplanet theme" description="Use base Openplanet style (no custom colors)"]
bool Setting_PomodoroUseDefaultTheme = false;

[Setting category="Overlay" name="Auto-resize overlay" description="Fit the overlay to the screen automatically. Overrides UI Size."]
bool Setting_PomodoroAutoScale = false;

[Setting category="Overlay" name="Auto-resize min scale" description="Lower bound for auto-resize scale" min=0.5 max=2.5]
float Setting_PomodoroAutoScaleMin = 0.8f;

[Setting category="Overlay" name="Auto-resize max scale" description="Upper bound for auto-resize scale" min=0.5 max=3.0]
float Setting_PomodoroAutoScaleMax = 1.8f;

[Setting category="Appearance" name="Custom timer text size" description="Override default font size for the time display"]
bool Setting_PomodoroCustomTimerText = true;

[Setting category="Appearance" name="Timer text size (px)" description="Font size for the time display when custom size is enabled" min=10 max=96]
int Setting_PomodoroTimerTextSize = 52;

[Setting category="Overlay" name="Overlay mode" description="Timer (0), Tasks (1), Compact (2), Stats (3), Time only (4)" min=0 max=4]
int Setting_PomodoroOverlayMode = 0;

[Setting category="Compact Mode" name="Show action buttons" description="Show Pause/Resume and Reset buttons"]
bool Setting_CompactShowButtons = true;

[Setting category="Compact Mode" name="Show tasks list" description="Show the tasks list panel"]
bool Setting_CompactShowTasks = false;

[Setting category="Tasks" name="Prevent unchecking completed tasks" description="Lock tasks that are marked as done"]
bool Setting_PomodoroLockCompletedTasks = false;

[Setting category="Hotkeys" name="Enable hotkeys" description="Allow controlling the timer with keyboard shortcuts"]
bool Setting_HotkeysEnabled = true;

[Setting category="Hotkeys" name="Show toast on hotkey" description="Show a small notification when a hotkey triggers"]
bool Setting_HotkeysShowToast = true;

[Setting category="Hotkeys" name="Pause/Resume timer key"]
VirtualKey Setting_KeyStartPause = VirtualKey::F5;

[Setting category="Hotkeys" name="Reset timer key"]
VirtualKey Setting_KeyReset = VirtualKey::F6;

[Setting category="Hotkeys" name="Toggle overlay visibility key"]
VirtualKey Setting_KeyToggleOverlay = VirtualKey::F9;

[Setting category="Hotkeys" name="Cycle overlay mode key" description="Cycle between Timer, Tasks, Compact and Stats modes"]
VirtualKey Setting_KeyCycleMode = VirtualKey::F10;

[Setting category="Hotkeys" name="Require Ctrl"]
bool Setting_KeyRequireCtrl = true;

[Setting category="Hotkeys" name="Require Shift"]
bool Setting_KeyRequireShift = false;

[Setting category="Hotkeys" name="Require Alt"]
bool Setting_KeyRequireAlt = false;

[Setting category="Position" name="Type positions manually" description="Use the typed X/Y fields below instead of sliders"]
bool Setting_PomodoroPositionUseTyped = false;

[Setting category="Position" name="Overlay X" description="Horizontal position in pixels (slider or type)" min=0 max=2000]
int Setting_PomodoroOverlayPositionX = 100;

[Setting category="Position" name="Overlay Y" description="Vertical position in pixels (slider or type)" min=0 max=1500]
int Setting_PomodoroOverlayPositionY = 100;

[Setting category="Position" name="Overlay X (typed)" description="Type any horizontal pixel value"]
int Setting_PomodoroOverlayPositionX_Typed = 100;

[Setting category="Position" name="Overlay Y (typed)" description="Type any vertical pixel value"]
int Setting_PomodoroOverlayPositionY_Typed = 100;

[Setting category="Advanced" name="Allow manual resize" description="Allow manual resizing of the overlay window"]
bool Setting_PomodoroScalableWindow = false;

[Setting category="Timer" name="Auto-pause after idle (min)" description="Pause the timer after this many minutes without keyboard input or UI action. 0 = off." min=0 max=120]
int Setting_PomodoroAfkMinutes = 10;

[Setting category="Tasks" name="Auto task from game context" description="When no task is active, select a task named after the current editor or map"]
bool Setting_PomodoroAutoContextTask = true;

[Setting category="Timer" name="Auto tracking (start/stop)" description="Start the timer in the map or editor and pause it in menus or after idle time"]
bool Setting_PomodoroAutoTracking = true;

[Setting category="Overlay" name="Window width" description="Saved overlay width in pixels (0 = automatic)" min=0 max=4000]
int Setting_PomodoroWindowWidth = 0;

[Setting category="Overlay" name="Window height" description="Saved overlay height in pixels (0 = automatic)" min=0 max=4000]
int Setting_PomodoroWindowHeight = 0;

[Setting category="Advanced" name="Verbose logging" description="Enable detailed logging for debugging"]
bool Setting_VerboseLogging = false;
