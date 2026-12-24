import fareverlang.Lang;
class Test {
    static function check(ok:Bool) { if (!ok) throw "check failed"; }
    static function main() {
        var l=new Lang(sys.io.File.getContent("example/locales.json"));
        for(code in Lang.codes){
            l.follow(code);
            check(l.code==code);
            for(k in ["Language","Automatic","Welcome!","Language demo","Add one","Reset","Count"])
                check(code=="en" || l.text(k)!=k);
            check(StringTools.endsWith(l.id("Reset","left"),"###left"));
            check(l.id("Reset","left")!=l.id("Reset","right"));
            check(l.text("Untranslated")=="Untranslated");
        }
        l.follow("pt_BR"); check(l.code=="pt-br");
        l.choose("ja"); l.follow("de"); check(l.code=="ja");
        l.supports=function(_) return false;
        check(l.text("Reset")=="Reset");
        l.choose("auto"); check(l.code=="de");
        l.follow(null); check(l.code=="en");
        trace("PASS ten locales, IDs, fallback and automatic selection");
    }
}
