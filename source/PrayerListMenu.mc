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
            // Opened from the list → BACK returns to the list (null context).
            WatchUi.pushView(new SettingsMenuView(),
                             new SettingsMenuDelegate(null),
                             WatchUi.SLIDE_LEFT);
            return;
        }
        // Every other id is a tefilla.
        var sym  = id as Symbol;
        var view = buildTefillaView(sym);
        WatchUi.pushView(view, new TefillaDelegate(sym, view), WatchUi.SLIDE_LEFT);
    }

    function onBack() as Void {
        WatchUi.popView(WatchUi.SLIDE_RIGHT);
    }
}

// Build a tefilla viewer for the current nusach and font size.  Called both on
// first open and when rebuilding after a settings change.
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
// adds the MENU button → Settings shortcut.
class TefillaDelegate extends HebrewText.Delegate {

    private var mTefillaId as Symbol;

    function initialize(tefillaId as Symbol, view as HebrewText.View) {
        HebrewText.Delegate.initialize(view);
        mTefillaId = tefillaId;
    }

    function onMenu() as Boolean {
        // Replace this tefilla with Settings.  On close, Settings rebuilds the
        // tefilla with the latest settings (see SettingsMenuDelegate.onBack),
        // so font-size / nusach changes take effect immediately.
        WatchUi.switchToView(new SettingsMenuView(),
                             new SettingsMenuDelegate(mTefillaId),
                             WatchUi.SLIDE_LEFT);
        return true;
    }
}
