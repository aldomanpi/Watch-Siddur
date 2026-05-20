import Toybox.Lang;
import Toybox.WatchUi;

// Handles all input for the prayer-text viewer.
// Works on both button-only watches (UP/DOWN/BACK) and touchscreen
// watches (swipe up = next, swipe down = prev, swipe right = back).
class SiddurDelegate extends WatchUi.BehaviorDelegate {

    private var mView as SiddurView;

    function initialize(view as SiddurView) {
        BehaviorDelegate.initialize();
        mView = view;
    }

    // DOWN button or swipe-up → next page
    function onNextPage() as Boolean {
        if (!mView.nextPage()) {
            // Already on last page — pop back to prayer list
            WatchUi.popView(WatchUi.SLIDE_RIGHT);
        }
        return true;
    }

    // UP button or swipe-down → previous page
    function onPreviousPage() as Boolean {
        if (!mView.prevPage()) {
            WatchUi.popView(WatchUi.SLIDE_RIGHT);
        }
        return true;
    }

    function onBack() as Boolean {
        WatchUi.popView(WatchUi.SLIDE_RIGHT);
        return true;
    }

    // ENTER / tap — no action needed in a read-only viewer
    function onSelect() as Boolean {
        return true;
    }
}
