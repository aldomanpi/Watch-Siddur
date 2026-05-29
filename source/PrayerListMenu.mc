import Toybox.Graphics;
import Toybox.Lang;
import Toybox.WatchUi;

class PrayerListMenuView extends WatchUi.Menu2 {

    function initialize() {
        Menu2.initialize({:title => WatchUi.loadResource(Rez.Strings.PrayersTitle)});
        addItem(new WatchUi.MenuItem(
            WatchUi.loadResource(Rez.Strings.BirchatHamazon) as String,
            null, :birchatHamazon, {}));
    }
}

class PrayerListMenuDelegate extends WatchUi.Menu2InputDelegate {

    function initialize() {
        Menu2InputDelegate.initialize();
    }

    function onSelect(item as WatchUi.MenuItem) as Void {
        var id    = item.getId();
        var pages = null as Array<String>?;

        if (id == :birchatHamazon) {
            pages = BirchatHamazon.getPages(getApp().getNusach());
        }

        if (pages != null) {
            var view = new HebrewText.View({
                :title         => WatchUi.loadResource(Rez.Strings.BirchatHamazon) as String,
                :pages         => pages as Array<String>,
                :justification => Graphics.TEXT_JUSTIFY_CENTER,
                :startPosition => :center,
                :fontSize      => getApp().getFontSize()
            });
            WatchUi.pushView(view, new TefillaDelegate(view), WatchUi.SLIDE_LEFT);
        }
    }

    // The MENU button opens Settings from the tefilla list.
    function onKey(evt as WatchUi.KeyEvent) as Boolean {
        if (evt.getKey() == WatchUi.KEY_MENU) {
            openSettings();
            return true;
        }
        return false;
    }

    function onBack() as Void {
        WatchUi.popView(WatchUi.SLIDE_RIGHT);
    }
}

// Tefilla text viewer delegate.  Reuses the library's scrolling behaviour and
// adds the MENU button → Settings shortcut.
class TefillaDelegate extends HebrewText.Delegate {

    function initialize(view as HebrewText.View) {
        HebrewText.Delegate.initialize(view);
    }

    function onMenu() as Boolean {
        openSettings();
        return true;
    }
}

// Push the Settings menu (shared by the tefilla list and every tefilla view).
function openSettings() as Void {
    WatchUi.pushView(new SettingsMenuView(),
                     new SettingsMenuDelegate(),
                     WatchUi.SLIDE_LEFT);
}
