// Swarm Timer 2.0 - themes: Classic (stock-like), Obsidian (matte carbon),
// Galaxy (transparent glass). The layout never changes; only this palette.

vec4 GetPrimaryColor() {
    if (g_useDefaultTheme) return vec4(0.26f, 0.59f, 0.98f, 1.0f);
    switch (Setting_PomodoroTheme) {
        case 0: return vec4(0.2f, 0.7f, 0.3f, 1.0f);
        case 1: return vec4(0.26f, 0.59f, 0.98f, 1.0f);
        case 2: return vec4(0.4f, 0.5f, 0.9f, 1.0f);
        case 3: return vec4(0.7f, 0.4f, 0.8f, 1.0f);
        default: return vec4(0.2f, 0.7f, 0.3f, 1.0f);
    }
}

vec4 _Mix(const vec4 &in a, const vec4 &in b, float t) {
    float it = 1.0f - t;
    return vec4(a.x * it + b.x * t, a.y * it + b.y * t, a.z * it + b.z * t, a.w);
}

vec4 _Lighten(const vec4 &in c, float t) {
    return _Mix(c, vec4(1.0f, 1.0f, 1.0f, c.w), t);
}

vec4 _Darken(const vec4 &in c, float t) {
    return _Mix(c, vec4(0.0f, 0.0f, 0.0f, c.w), t);
}

void GetThemePalette(vec4 &out titleBg, vec4 &out button, vec4 &out hover, vec4 &out active, vec4 &out frameBg, vec4 &out windowBg, vec4 &out textCol, vec4 &out checkCol) {
    vec4 base = GetPrimaryColor();

    if (Setting_PomodoroThemeKind == 0) {
        // Classic: light, stock-like surfaces with dark text.
        titleBg = vec4(0.98, 0.98, 1.00, 0.94f);
        button = vec4(0.88, 0.90, 0.95, 1.0f);
        hover  = vec4(0.82, 0.86, 0.93, 1.0f);
        active = vec4(0.75, 0.82, 0.92, 1.0f);
        frameBg = vec4(0.20, 0.20, 0.25, 0.15f);
        windowBg = vec4(0.98, 0.98, 1.00, 0.94f);
        textCol = vec4(0.08, 0.08, 0.10, 1.0f);
        checkCol = _Darken(base, 0.15f);
        return;
    }

    if (Setting_PomodoroThemeKind == 1) {
        // Obsidian: matte carbon, same palette as Event Calendar / GoalAdvent.
        titleBg = vec4(0.055, 0.055, 0.067, 0.98f);
        button = vec4(0.17, 0.17, 0.21, 1.0f);
        hover  = vec4(0.21, 0.21, 0.26, 1.0f);
        active = vec4(0.26, 0.26, 0.31, 1.0f);
        frameBg = vec4(0.0f, 0.0f, 0.0f, 0.25f);
        windowBg = vec4(0.055, 0.055, 0.067, 0.98f);
        textCol = vec4(0.92f, 0.92f, 0.95f, 1.0f);
        checkCol = _Lighten(base, 0.25f);
        return;
    }

    if (Setting_PomodoroThemeKind == 2) {
        // Galaxy: one translucent sheet; buttons/tiles are white frost. The window
        // tint is the only dark layer so Glass Opacity changes the whole window.
        float glass = Math::Clamp(Setting_PomodoroGlassOpacity, 0.15f, 0.80f);
        float frost = Math::Clamp(Setting_PomodoroButtonOpacity, 0.05f, 0.60f);
        titleBg = vec4(0.04, 0.05, 0.09, glass);
        button = vec4(1.0f, 1.0f, 1.0f, frost);
        hover  = vec4(1.0f, 1.0f, 1.0f, Math::Min(0.60f, frost + 0.12f));
        active = vec4(0.65f, 0.78f, 1.0f, Math::Max(0.18f, frost * 1.6f));
        frameBg = vec4(1.0f, 1.0f, 1.0f, 0.06f);
        windowBg = vec4(0.04f, 0.05f, 0.09f, glass);
        textCol = vec4(0.94f, 0.95f, 1.0f, 1.0f);
        checkCol = _Lighten(base, 0.25f);
    }
}