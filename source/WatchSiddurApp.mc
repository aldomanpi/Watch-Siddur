import Toybox.Application;
import Toybox.Application.Storage;
import Toybox.Lang;
import Toybox.WatchUi;

// Nusach constants shared across the app
const NUSACH_ASHKENAZ    = 0;
const NUSACH_SEFARD      = 1;
const NUSACH_MIZRACH     = 2;

class WatchSiddurApp extends Application.AppBase {

    var mNusach   as Number = NUSACH_ASHKENAZ;
    var mFontSize as Number = HebrewText.FONT_SIZE_MEDIUM;

    // True once the user has explicitly chosen a nusach (persisted to Storage).
    var mNusachSet as Boolean = false;

    // The tefilla currently shown beneath the Settings menu (if any), so a
    // setting change can be applied to it live.  null when Settings is opened
    // from the tefilla list.
    var mActiveView      as HebrewText.View? = null;
    var mActiveTefillaId as Symbol?          = null;

    function initialize() {
        AppBase.initialize();
    }

    function onStart(state as Dictionary?) as Void {
        var saved = Storage.getValue("nusach");
        if (saved != null) {
            mNusach    = saved as Number;
            mNusachSet = true;
        }
        saved = Storage.getValue("fontSize");
        if (saved != null) {
            mFontSize = saved as Number;
        }
    }

    function onStop(state as Dictionary?) as Void {
        Storage.setValue("nusach", mNusach);
        Storage.setValue("fontSize", mFontSize);
    }

    // First launch (no saved nusach) → prompt for nusach.
    // Otherwise go straight to the list of tefillos.
    function getInitialView() as [WatchUi.Views] or [WatchUi.Views, WatchUi.InputDelegates] {
        if (mNusachSet) {
            return [new PrayerListMenuView(), new PrayerListMenuDelegate()];
        }
        return [new NusachMenuView(), new NusachMenuDelegate(false)];
    }

    function setNusach(n as Number) as Void {
        mNusach    = n;
        mNusachSet = true;
        // Persist immediately so the choice survives even if onStop is missed.
        Storage.setValue("nusach", n);
    }

    function getNusach() as Number {
        return mNusach;
    }

    function isNusachSet() as Boolean {
        return mNusachSet;
    }

    // ── Active tefilla (for live settings updates) ─────────────────────────

    function setActiveTefilla(view as HebrewText.View, id as Symbol) as Void {
        mActiveView      = view;
        mActiveTefillaId = id;
    }

    function clearActiveTefilla() as Void {
        mActiveView      = null;
        mActiveTefillaId = null;
    }

    function getActiveView() as HebrewText.View? {
        return mActiveView;
    }

    function getActiveTefillaId() as Symbol? {
        return mActiveTefillaId;
    }

    function setFontSize(size as Number) as Void {
        mFontSize = size;
        Storage.setValue("fontSize", size);
    }

    function getFontSize() as Number {
        return mFontSize;
    }
}

function getApp() as WatchSiddurApp {
    return Application.getApp() as WatchSiddurApp;
}
