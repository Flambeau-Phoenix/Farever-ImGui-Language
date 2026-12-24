# Farever ImGui Language Support (0.1 preview)

A Haxe source library for localizing **Farever HLX** mods using your existing ImGui renderer (`hl-imgui` 0.0.5 or `SFImGui`). Mods supply their own translations; players can either follow Farever's `Options.language` or set a per-mod override with automatic fallback to English.

*No native plugins, game data, network calls, or global language files are included or required.*

---

## Requirements & Compatibility

- **Runtime:** HLX Runtime 0.0.9+
- **GameLib:** Farever HLB v7 (tested against Dec 22 build)
- **ImGui Binding:** Stock `hl-imgui` 0.0.5 (`imgui.hdll`) or `SFImGui` (`sfimgui.hdll`). Older bindings lacking `ImFont_IsGlyphInFont` or fallback font loading are unsupported.
- **Fonts:** `NotoSans-Regular.ttf` (Latin/Cyrillic) and `NotoSansCJKsc-Regular.otf` (optional CJK fallback) placed in the active plugin's `fonts/` directory.  
  *Note: The Simplified Chinese CJK font shares glyphs across East Asian scripts, so regional glyph variants may differ.*

> **Note:** Build checks pass for both stock `hl-imgui` and `SFImGui`. In-game rendering, input, and `Options.language` detection should still be verified in your target environment.

---

## Quick Demo

1. Match the demo and font archive to your active plugin:
   - **Stock HL-ImGui:** `hlx/plugins/imgui/imgui.hdll`
   - **SFImGui:** `hlx/plugins/sfimgui/sfimgui.hdll`
2. With Farever closed, extract the **Fonts** archive next to `hlboot.dat` (back up any existing fonts you don't want overwritten) and extract the **Demo** archive to the same root (`hlx/mods/langdemo/langdemo.hl`).
3. Launch Farever. The demo window opens automatically and lets you test live switching, glyph fallback, `Automatic` tracking, and override persistence across restarts. Delete `hlx/mods/langdemo/` when done; fonts can be shared across mods.

---

## Integration

### 1. Add Source & Locale Resource

Copy `src/fareverlang` into your mod's source directory and create a UTF-8 JSON locale file (see `example/locales.json`). English source strings double as lookup keys.

Embed the file in your `.hxml`:

```hxml
-resource example/locales.json@demo-locales
```

### 2. Initialize

Hold references in your entry class and initialize once before registering your frame callback. Omit the persistence path to keep overrides session-only.

```haxe
static var lang:fareverlang.Lang;
static var menu:fareverlang.LanguageMenu;

// Init
lang = new fareverlang.Lang(
    haxe.Resource.getString("demo-locales"),
    "hlx/mods/mymod/language.txt"
);
menu = new fareverlang.LanguageMenu(lang);
```

### 3. Render Loop

Call `menu.sync()` once per frame before drawing translated widgets. `menu.draw()` is optional. Always use `lang.id(label, stableId)` for interactive widgets to keep ImGui IDs stable across language switches.

```haxe
menu.sync();
if (imgui.ImGui.begin(lang.id("Language demo", "mymod.window"))) {
    menu.draw();
    imgui.ImGui.textUnformatted(lang.text("Welcome!"));
    if (imgui.ImGui.button(lang.id("Reset", "mymod.reset"))) {
        // reset logic
    }
}
imgui.ImGui.end();
```

See `example/ModEntry.hx` for a complete target.

### Translation Rules & Behavior
- **No `##` in labels:** Keep translated strings free of ImGui's `##` ID delimiter.
- **Format after lookup:** Translate static templates before concatenating or interpolating dynamic values.
- **Fallbacks:** Missing keys and strings containing glyphs absent from the active font atlas fall back to English.
- **Game option polling:** `Automatic` polls `Options.language` once per second while drawing; manual overrides never mutate game options.
- **Atlas reloads:** Recreate `LanguageMenu` if you replace a font atlas in place.

---

## Game Data Lookups (`GameNames`)

`GameNames` is optional and resolves localized display names for Farever's `item`, `job`, and `unit` sheets.

```haxe
// Init once
var gameNames = new fareverlang.GameNames();

// In frame loop, after menu.sync()
gameNames.service("hlx/mods/mymod/cdb", lang.code, readGameLanguage);
var displayName = gameNames.name("item", itemId, englishName);
ImGui.textUnformatted(lang.supports(displayName) ? displayName : englishName);
```

- **Resolution order:** Local `lang/export_<locale>.xml` → installed game export (via callback; see `hxd.Res.get_loader()` in the example) → optional local `data.cdb` baseline → supplied fallback string.
- **Callback:** Omit the `readGameLanguage` callback if reading strictly from local mod files.
- **Reloading:** Files automatically reload when `lang.code` changes. Call `gameNames.requestReload()` after modifying local files at runtime.
- **ID safety:** Keep engine IDs, recipes, and manifests decoupled from resolved display names. *(Note: Portuguese maps to `export_pt-BR.xml`.)*

---

## Building & Testing

Run tests and build the demo from the SDK root. Link only **one** ImGui binding at a time.

```powershell
# Unit tests
haxe -cp src -cp tests -main Test --interp

# Build demo (explicit paths)
haxe example.hxml -cp "PATH/TO/GameLib" -cp "PATH/TO/hl-imgui/src"

# Build demo (via haxelib)
haxe example.hxml -lib farever-gamelib -lib hl-imgui
```

If using `haxelib`, verify which binding is active with `haxelib path hl-imgui` in case a local dev override redirects to `SFImGui`.

---

## Included Example Locales

`en`, `es`, `fr`, `de`, `ja`, `ko`, `pl`, `pt-BR`, `ru`, `zh-CN`
