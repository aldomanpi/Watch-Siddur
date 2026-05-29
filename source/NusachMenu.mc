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
    }
}

// The nusach picker is shown in two situations:
//   * first launch  (mFromSettings == false) — after choosing we move on to the
//                                               list of tefillos.
//   * from Settings (mFromSettings == true)  — after choosing we return to the
//                                               Settings menu.
class NusachMenuDelegate extends WatchUi.Menu2InputDelegate {

    private var mFromSettings as Boolean;

    function initialize(fromSettings as Boolean) {
        Menu2InputDelegate.initialize();
        mFromSettings = fromSettings;
    }

    function onSelect(item as WatchUi.MenuItem) as Void {
        var id = item.getId();
        if (id == :ashkenaz) {
            getApp().setNusach(NUSACH_ASHKENAZ);
        } else if (id == :sefard) {
            getApp().setNusach(NUSACH_SEFARD);
        } else {
            getApp().setNusach(NUSACH_MIZRACH);
        }

        if (mFromSettings) {
            // Apply to the open tefilla, if any, so the change shows
            // immediately, then return to the Settings menu.
            var app  = getApp();
            var view = app.getActiveView();
            var tid  = app.getActiveTefillaId();
            if (view != null && tid != null) {
                (view as HebrewText.View).setPages(
                    tefillaPages(tid as Symbol, app.getNusach()));
            }
            WatchUi.popView(WatchUi.SLIDE_RIGHT);
        } else {
            // First-run setup: replace this view with the tefilla list so that
            // pressing BACK from the list exits the app rather than returning
            // to the nusach picker.
            WatchUi.switchToView(new PrayerListMenuView(),
                                 new PrayerListMenuDelegate(),
                                 WatchUi.SLIDE_LEFT);
        }
    }

    function onBack() as Void {
        WatchUi.popView(WatchUi.SLIDE_RIGHT);
    }
}
