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
            WatchUi.pushView(view, new HebrewText.Delegate(view), WatchUi.SLIDE_LEFT);
        }
    }

    function onBack() as Void {
        WatchUi.popView(WatchUi.SLIDE_RIGHT);
    }
}
