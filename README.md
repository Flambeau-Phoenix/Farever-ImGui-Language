# Farever ImGui Language Support · 0.1 preview

A small Haxe source library for Farever HLX mods. It uses your existing renderer. You supply the translations. Players can follow Farever's language or select a per-mod override. English is the fallback.

## Try it in Farever

1. Identify which renderer your mod uses. Stock HL-ImGui 0.0.5 uses hlx/plugins/imgui/imgui.hdll. SFImGui uses hlx/plugins/sfimgui/sfimgui.hdll. Keep the existing plugin. Choose one matching demo and font pack. These archives contain no native plugin.
2. With Farever closed, extract the matching Fonts ZIP into the Farever game folder beside hlboot.dat. Keep existing fonts if already present. Back up differing versions before changing them. Restart after changing fonts. The large CJK fallback is optional for Latin and Cyrillic users.
3. Extract the matching Demo ZIP at the same location. Verify hlx/mods/langdemo/langdemo.hl exists. Start Farever. The demo opens automatically. Use the game's cursor unlock control to interact.
4. Press Add one, switch languages, and check that the count stays intact. Try Japanese, Korean, Simplified Chinese and Russian. Select Automatic to follow the game again. Restart to check the override. Remove only the langdemo folder when finished. Other mods can share the fonts.

## Add to your own mod

Copy src/fareverlang into your source folder. Copy example/locales.json into your project and replace the example strings. English source captions double as keys. Keep the JSON UTF-8. Include this line in your existing HXML, adjusting the path and resource name together.

```hxml
-resource example/locales.json@demo-locales
```

Create these fields in your entry class.

```haxe
static var lang:fareverlang.Lang;
static var menu:fareverlang.LanguageMenu;
```

Initialize once before registering your existing frame callback. Replace mymod with your own existing folder. Omit the path for a session-only preference.

```haxe
lang = new fareverlang.Lang(haxe.Resource.getString("demo-locales"),
    "hlx/mods/mymod/language.txt");
menu = new fareverlang.LanguageMenu(lang);
```

In the ImGui frame, call sync before drawing translated controls. The menu is optional. Use a unique stable ID for each widget in the same scope.

```haxe
menu.sync();
if (imgui.ImGui.begin(lang.id("Language demo", "mymod.window"))) {
    menu.draw();
    imgui.ImGui.textUnformatted(lang.text("Welcome!"));
    if (imgui.ImGui.button(lang.id("Reset", "mymod.reset"))) {
        // Reset your mod here.
    }
}
imgui.ImGui.end();
```

See example/ModEntry.hx for a full working build target. Keep translated labels free of ImGui's ## marker. Translate static captions before combining them with dynamic values. Missing strings and strings with unavailable glyphs fall back to English. The menu uses English language names if needed. Automatic reads Options.language once a second while drawing. A manual choice never writes game options. Recreate the menu after replacing an atlas in place.

## Look up Farever game names

GameNames is optional. Create one instance per mod. After menu.sync(), call service before drawing. Pass a per-mod directory, the current locale and a resource callback. The example uses hxd.Res.get_loader() to read Farever's installed lang/export_*.xml files. A mod can omit the callback if it only uses local files.

```haxe
// Keep gameNames as a field initialized once with new fareverlang.GameNames().
gameNames.service("hlx/mods/mymod/cdb", lang.code, readGameLanguage);
var displayName = gameNames.name("item", itemId, englishName);
ImGui.textUnformatted(lang.supports(displayName) ? displayName : englishName);
```

Supported name sheets are item, job and unit. Lookup uses the local lang/export file first, then the installed export if the local file is unavailable, an optional local data.cdb baseline, and finally your supplied fallback. Portuguese uses export_pt-BR.xml. Files are reread when the locale changes. Call requestReload() if an optional local file changes. Keep engine IDs, recipes, and manifests separate from display names. The SDK ZIP ships no game data. The demo displays the Agate lookup and its loader status.

## Build and check

Use Haxe with hlx-runtime, current Farever GameLib and one binding. From the SDK root run the following with actual source paths. Do not load two bindings together.

```powershell
haxe -cp src -cp tests -main Test --interp
haxe example.hxml -cp "PATH/TO/GameLib" -cp "PATH/TO/hl-imgui/src"
```

The build produces langdemo.hl. If your haxelib setup already points to the intended libraries you can instead use `haxe example.hxml -lib farever-gamelib -lib hl-imgui`. Verify with `haxelib path hl-imgui` because a local override may select SFImGui.

## Compatibility

Tested by compiling separate demos with the local stock hl-imgui 0.0.5 source and the local SFImGui binding, HLX runtime 0.0.9 and December 22 HLB v7 GameLib. Rendering, input and Options.language detection need an in-game check. Older bindings that lack ImFont_IsGlyphInFont or fallback loading are outside this preview. Standard fonts are NotoSans-Regular.ttf and NotoSansCJKsc-Regular.otf in the active plugin's fonts folder. The SC font shares glyphs across East Asian scripts and regional forms can differ.

The example covers English, Spanish, French, German, Japanese, Korean, Polish, Brazilian Portuguese, Russian and Simplified Chinese. No translation service, network access, Solar Flare installation or global language file is required. The SDK cannot automatically translate existing mods.
