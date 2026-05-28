import Toybox.Lang;
import Toybox.WatchUi;

class NusachMenuView extends WatchUi.Menu2 {

    function initialize() {
        Menu2.initialize({:title => WatchUi.loadResource(Rez.Strings.NusachTitle)});
        addItem(new WatchUi.MenuItem(
            WatchUi.loadResource(Rez.Strings.Ashkenaz) as String,
            null, :ashkenaz, {}));
        addItem(new WatchUi.MenuItem(
            WatchUi.loadResource(Rez.Strings.Sefard) as String,
            null, :sefard, {}));
        addItem(new WatchUi.MenuItem(
            WatchUi.loadResource(Rez.Strings.EdutHamizrach) as String,
            null, :mizrach, {}));
        addItem(new WatchUi.MenuItem(
            WatchUi.loadResource(Rez.Strings.SettingsTitle) as String,
            null, :settings, {}));
    }
}

class NusachMenuDelegate extends WatchUi.Menu2InputDelegate {

    function initialize() {
        Menu2InputDelegate.initialize();
    }

    function onSelect(item as WatchUi.MenuItem) as Void {
        var id = item.getId();
        if (id == :settings) {
            WatchUi.pushView(new FontSizeMenuView(), new FontSizeMenuDelegate(),
                             WatchUi.SLIDE_LEFT);
            return;
        }
        if (id == :ashkenaz) {
            getApp().setNusach(NUSACH_ASHKENAZ);
        } else if (id == :sefard) {
            getApp().setNusach(NUSACH_SEFARD);
        } else {
            getApp().setNusach(NUSACH_MIZRACH);
        }
        WatchUi.pushView(new PrayerListMenuView(), new PrayerListMenuDelegate(),
                         WatchUi.SLIDE_LEFT);
    }

    function onBack() as Void {
        WatchUi.popView(WatchUi.SLIDE_RIGHT);
    }
}
