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

    function initialize() {
        AppBase.initialize();
    }

    function onStart(state as Dictionary?) as Void {
        var saved = Storage.getValue("nusach");
        if (saved != null) {
            mNusach = saved as Number;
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

    function getInitialView() as [WatchUi.Views] or [WatchUi.Views, WatchUi.InputDelegates] {
        return [new NusachMenuView(), new NusachMenuDelegate()];
    }

    function setNusach(n as Number) as Void {
        mNusach = n;
    }

    function getNusach() as Number {
        return mNusach;
    }

    function setFontSize(size as Number) as Void {
        mFontSize = size;
    }

    function getFontSize() as Number {
        return mFontSize;
    }
}

function getApp() as WatchSiddurApp {
    return Application.getApp() as WatchSiddurApp;
}
