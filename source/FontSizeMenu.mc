import Toybox.Lang;
import Toybox.WatchUi;

class FontSizeMenuView extends WatchUi.Menu2 {

    function initialize() {
        Menu2.initialize({:title => WatchUi.loadResource(Rez.Strings.FontSizeTitle)});
        addItem(new WatchUi.MenuItem(
            WatchUi.loadResource(Rez.Strings.FontSizeSmall) as String,
            null, :fontSizeSmall, {}));
        addItem(new WatchUi.MenuItem(
            WatchUi.loadResource(Rez.Strings.FontSizeMedium) as String,
            null, :fontSizeMedium, {}));
        addItem(new WatchUi.MenuItem(
            WatchUi.loadResource(Rez.Strings.FontSizeLarge) as String,
            null, :fontSizeLarge, {}));
    }
}

class FontSizeMenuDelegate extends WatchUi.Menu2InputDelegate {

    function initialize() {
        Menu2InputDelegate.initialize();
    }

    function onSelect(item as WatchUi.MenuItem) as Void {
        var id   = item.getId();
        var size = HebrewText.FONT_SIZE_MEDIUM;
        if (id == :fontSizeSmall) {
            size = HebrewText.FONT_SIZE_SMALL;
        } else if (id == :fontSizeLarge) {
            size = HebrewText.FONT_SIZE_LARGE;
        }
        getApp().setFontSize(size);

        // Apply to the open tefilla, if any, so the change shows immediately.
        var view = getApp().getActiveView();
        if (view != null) {
            (view as HebrewText.View).setFontSize(size);
        }
        WatchUi.popView(WatchUi.SLIDE_RIGHT);
    }

    function onBack() as Void {
        WatchUi.popView(WatchUi.SLIDE_RIGHT);
    }
}
