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

// mReturnTefillaId:
//   null   → Settings was opened from the tefilla list; BACK returns there.
//   Symbol → Settings was opened from inside a tefilla (which was replaced on
//            entry); BACK rebuilds that tefilla with the latest settings.
class SettingsMenuDelegate extends WatchUi.Menu2InputDelegate {

    private var mReturnTefillaId as Symbol?;

    function initialize(returnTefillaId as Symbol?) {
        Menu2InputDelegate.initialize();
        mReturnTefillaId = returnTefillaId;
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

    function onBack() as Void {
        if (mReturnTefillaId != null) {
            var sym  = mReturnTefillaId as Symbol;
            var view = buildTefillaView(sym);
            WatchUi.switchToView(view, new TefillaDelegate(sym, view),
                                 WatchUi.SLIDE_RIGHT);
        } else {
            WatchUi.popView(WatchUi.SLIDE_RIGHT);
        }
    }
}
