import fareverlang.GameNames;
import fareverlang.Lang;
import fareverlang.LanguageMenu;
import imgui.ImGui;

@:build(hlx.runtime.Mod.build())
class ModEntry {
    static var lang:Lang;
    static var menu:LanguageMenu;
    static var count=0;
    static final names = new GameNames();

    static function readGameLanguage(path:String):Null<String> {
        var loader = hxd.Res.get_loader();
        return loader != null && loader.exists(path) ? loader.load(path).toText() : null;
    }

    static function main() {
        lang=new Lang(haxe.Resource.getString("demo-locales"),"hlx/mods/langdemo/language.txt");
        menu=new LanguageMenu(lang);
        ImGui.register(HlxRuntime.moduleName(),frame);
    }
    static function frame():Void {
        menu.sync();
        names.service("hlx/mods/langdemo/cdb", lang.code, readGameLanguage);
        if (ImGui.begin(lang.id("Language demo","langdemo.window"))) {
            menu.draw();
            var item = names.name("item", "Agate", "Agate");
            ImGui.textUnformatted(lang.supports(item) ? item : "Agate");
            ImGui.textUnformatted(names.status);
            ImGui.textUnformatted(lang.text("Welcome!"));
            if (ImGui.button(lang.id("Add one","add"))) count++;
            ImGui.sameLine();
            if (ImGui.button(lang.id("Reset","reset"))) count=0;
            ImGui.textUnformatted(lang.text("Count")+" = "+count);
            if (!lang.supports(Lang.names[Lang.codes.indexOf(lang.code)]))
                ImGui.textUnformatted("Missing glyphs. Check the active ImGui font pack.");
        }
        ImGui.end();
    }
}
