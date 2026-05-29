import Toybox.Lang;
import Toybox.WatchUi;

// Top-level Settings menu.  Each entry opens a sub-menu of its options.
class SettingsMenuView extends WatchUi.Menu2 {

    function initialize() {
        Menu2.initialize({:title => WatchUi.loadResource(Rez.Strings.SettingsTitle)});
        addItem(new WatchUi.MenuItem(
            WatchUi.loadResource(Rez.Strings.NusachTitle) as String,
            null, :nusach, {}));
        addItem(new WatchUi.MenuItem(
            WatchUi.loadResource(Rez.Strings.FontSizeTitle) as String,
            null, :fontSize, {}));
    }
}

class SettingsMenuDelegate extends WatchUi.Menu2InputDelegate {

    function initialize() {
        Menu2InputDelegate.initialize();
    }

    function onSelect(item as WatchUi.MenuItem) as Void {
        var id = item.getId();
        if (id == :nusach) {
            // fromSettings = true → returns here after a choice is made.
            WatchUi.pushView(new NusachMenuView(),
                             new NusachMenuDelegate(true),
                             WatchUi.SLIDE_LEFT);
        } else if (id == :fontSize) {
            WatchUi.pushView(new FontSizeMenuView(),
                             new FontSizeMenuDelegate(),
                             WatchUi.SLIDE_LEFT);
        }
    }

    // BACK reveals whatever opened Settings (the tefilla list, or the tefilla
    // that was already refreshed live by the Nusach / Font Size sub-menus).
    function onBack() as Void {
        WatchUi.popView(WatchUi.SLIDE_RIGHT);
    }
}
