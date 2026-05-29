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
            // Opened from the list — no live tefilla to update.
            getApp().clearActiveTefilla();
            pushSettings();
            return;
        }
        // Every other id is a tefilla.
        var sym  = id as Symbol;
        var view = buildTefillaView(sym);
        WatchUi.pushView(view, new TefillaDelegate(view, sym), WatchUi.SLIDE_LEFT);
    }

    function onBack() as Void {
        WatchUi.popView(WatchUi.SLIDE_RIGHT);
    }
}

// Build a tefilla viewer for the current nusach and font size.
function buildTefillaView(id as Symbol) as HebrewText.View {
    var app = getApp();
    return new HebrewText.View({
        :title         => tefillaTitle(id),
        :pages         => tefillaPages(id, app.getNusach()),
        :justification => Graphics.TEXT_JUSTIFY_CENTER,
        :startPosition => :center,
        :fontSize      => app.getFontSize()
    });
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
// adds the MENU button → Settings shortcut.  Holds the view + id so Settings
// can apply changes to this tefilla live (see Settings sub-menus).
class TefillaDelegate extends HebrewText.Delegate {

    private var mView      as HebrewText.View;
    private var mTefillaId as Symbol;

    function initialize(view as HebrewText.View, tefillaId as Symbol) {
        HebrewText.Delegate.initialize(view);
        mView      = view;
        mTefillaId = tefillaId;
    }

    function onMenu() as Boolean {
        // Register this tefilla so Settings changes refresh it in place; an
        // unchanged Settings visit touches nothing, preserving scroll.
        getApp().setActiveTefilla(mView, mTefillaId);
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
