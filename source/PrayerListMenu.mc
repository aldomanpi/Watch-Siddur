import Toybox.Graphics;
import Toybox.Lang;
import Toybox.WatchUi;

class PrayerListMenuView extends WatchUi.Menu2 {

    function initialize() {
        Menu2.initialize({:title => WatchUi.loadResource(Rez.Strings.PrayersTitle)});
        addItem(new WatchUi.MenuItem(
            WatchUi.loadResource(Rez.Strings.BirchatHamazon) as String,
            null, :birchatHamazon, {}));
        // A Menu2InputDelegate never receives the MENU button, so Settings is
        // offered as an explicit entry (works on button and touch devices).
        addItem(new WatchUi.MenuItem(
            WatchUi.loadResource(Rez.Strings.SettingsTitle) as String,
            null, :settings, {}));
    }
}

class PrayerListMenuDelegate extends WatchUi.Menu2InputDelegate {

    function initialize() {
        Menu2InputDelegate.initialize();
    }

    function onSelect(item as WatchUi.MenuItem) as Void {
        var id = item.getId();
        if (id == :settings) {
            pushSettings();
            return;
        }
        // Every other id is a tefilla.
        var sym  = id as Symbol;
        var view = new TefillaView(sym);
        WatchUi.pushView(view, new TefillaDelegate(view), WatchUi.SLIDE_LEFT);
    }

    function onBack() as Void {
        WatchUi.popView(WatchUi.SLIDE_RIGHT);
    }
}

// Scrollable tefilla viewer.  Remembers the nusach and font size it was built
// with so that, when the user returns from Settings (onShow), it re-renders in
// place only if one of those changed — an unchanged visit keeps the reader's
// scroll position.
class TefillaView extends HebrewText.View {

    private var mTefillaId   as Symbol;
    private var mBuiltNusach as Number;
    private var mBuiltFont   as Number;

    function initialize(tefillaId as Symbol) {
        var app      = getApp();
        mTefillaId    = tefillaId;
        mBuiltNusach  = app.getNusach();
        mBuiltFont    = app.getFontSize();

        HebrewText.View.initialize({
            :title         => tefillaTitle(tefillaId),
            :pages         => tefillaPages(tefillaId, mBuiltNusach),
            :justification => Graphics.TEXT_JUSTIFY_CENTER,
            :startPosition => :center,
            :fontSize      => mBuiltFont
        });
    }

    function onShow() as Void {
        var app = getApp();
        var n   = app.getNusach();
        var f   = app.getFontSize();
        if (n == mBuiltNusach && f == mBuiltFont) {
            return;  // nothing changed — preserve scroll position
        }
        if (f != mBuiltFont) { setFontSize(f); }
        setPages(tefillaPages(mTefillaId, n));
        mBuiltNusach = n;
        mBuiltFont   = f;
    }
}

// ── Tefilla content lookup ─────────────────────────────────────────────────
// Only Birchat Hamazon exists today; new tefillos slot in by id here.

function tefillaPages(id as Symbol, nusach as Number) as Array<String> {
    return BirchatHamazon.getPages(nusach);
}

function tefillaTitle(id as Symbol) as String {
    return WatchUi.loadResource(Rez.Strings.BirchatHamazon) as String;
}

// Tefilla text viewer delegate.  Reuses the library's scrolling behaviour and
// adds the MENU button → Settings shortcut.
class TefillaDelegate extends HebrewText.Delegate {

    function initialize(view as HebrewText.View) {
        HebrewText.Delegate.initialize(view);
    }

    function onMenu() as Boolean {
        pushSettings();
        return true;
    }
}

// Push the Settings menu (shared by the tefilla list and every tefilla view).
function pushSettings() as Void {
    WatchUi.pushView(new SettingsMenuView(),
                     new SettingsMenuDelegate(),
                     WatchUi.SLIDE_LEFT);
}
