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

    // DOWN button → next line
    function onNextPage() as Boolean {
        mView.cancelDrag();
        if (!mView.nextPage()) {
            WatchUi.popView(WatchUi.SLIDE_RIGHT);
        }
        return true;
    }

    // UP button → previous line
    function onPreviousPage() as Boolean {
        mView.cancelDrag();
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

    // Fast swipes are classified as a swipe gesture by BehaviorDelegate and
    // arrive here instead of completing the onDrag sequence.  Forward them to
    // cancelDrag so momentum fires correctly even for quick flicks.
    function onSwipe(swipeEvent as WatchUi.SwipeEvent) as Boolean {
        mView.cancelDrag();
        return true;
    }

    // Raw drag events — content tracks finger position directly.
    // onDrag receives type 0 (down), 1 (move), 2 (up) and carries
    // getCoordinates() so we can map finger position to scroll offset.
    function onDrag(evt as WatchUi.DragEvent) as Boolean {
        var coords = evt.getCoordinates();
        var y = coords[1];
        var t = evt.getType();
        if (t == 0) {        // TOUCH_DOWN
            mView.touchDown(y);
        } else if (t == 1) { // TOUCH_MOVE
            mView.touchMove(y);
        } else if (t == 2) { // TOUCH_UP
            mView.touchUp(y);
        }
        return true;
    }
}
