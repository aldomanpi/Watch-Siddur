import Toybox.Graphics;
import Toybox.Lang;
import Toybox.System;
import Toybox.WatchUi;

// The tefilla list is a CustomMenu (not Menu2) so each row can be drawn with
// the app's PUA-encoded Hebrew font via HebrewText.drawText — Menu2 can only
// render labels in a system font and cannot do RTL.
class PrayerListMenuView extends WatchUi.CustomMenu {

    function initialize() {
        var screenH = System.getDeviceSettings().screenHeight;
        var itemH   = screenH / 4;
        var font    = WatchUi.loadResource(Rez.Fonts.hebrewFont) as Graphics.FontDefinition;

        CustomMenu.initialize(itemH, Graphics.COLOR_BLACK, {
            :focusItemHeight => itemH + itemH / 6,
            :title           => new HebrewMenuTitle(font)
        });

        addItem(new HebrewMenuItem(:birchatHamazon, HebrewLabels.BIRCHAT_HAMAZON, font));
        // A Menu2InputDelegate never receives the MENU button, so Settings is
        // offered as an explicit entry (works on button and touch devices).
        addItem(new HebrewMenuItem(:settings, HebrewLabels.SETTINGS, font));
    }
}

class PrayerListMenuDelegate extends WatchUi.Menu2InputDelegate {

    function initialize() {
        Menu2InputDelegate.initialize();
    }

    // Signature must match the parent; the runtime object is a HebrewMenuItem.
    function onSelect(item as WatchUi.MenuItem) as Void {
        var id = ((item as Object) as HebrewMenuItem).getItemId();
        if (id == :settings) {
            // Opened from the list — no live tefilla to update.
            getApp().clearActiveTefilla();
            pushSettings();
            return;
        }
        // Every other id is a tefilla.
        var view = buildTefillaView(id);
        WatchUi.pushView(view, new TefillaDelegate(view, id), WatchUi.SLIDE_LEFT);
    }

    function onBack() as Void {
        WatchUi.popView(WatchUi.SLIDE_RIGHT);
    }
}

// One Hebrew row in the tefilla list.  CustomMenuItem exposes no getId(), so we
// keep our own id and accessor.  Field names are prefixed to avoid clashing
// with CustomMenuItem's protected members (e.g. mLabel).
class HebrewMenuItem extends WatchUi.CustomMenuItem {

    private var mHebId    as Symbol;
    private var mHebLabel as String;
    private var mHebFont  as Graphics.FontDefinition;

    function initialize(id as Symbol, label as String, font as Graphics.FontDefinition) {
        CustomMenuItem.initialize(id, {});
        mHebId    = id;
        mHebLabel = label;
        mHebFont  = font;
    }

    function getItemId() as Symbol {
        return mHebId;
    }

    function draw(dc as Graphics.Dc) as Void {
        var w = dc.getWidth();
        var h = dc.getHeight();

        if (isSelected()) {
            dc.setColor(Graphics.COLOR_DK_GRAY, Graphics.COLOR_DK_GRAY);
            dc.clear();
        }

        // Focused row is brighter (it is also drawn taller by focusItemHeight).
        dc.setColor(isFocused() ? Graphics.COLOR_WHITE : Graphics.COLOR_LT_GRAY,
                    Graphics.COLOR_TRANSPARENT);
        var y = (h - dc.getFontHeight(mHebFont)) / 2;
        HebrewText.drawText(dc, w / 2, y, mHebFont, mHebLabel, Graphics.TEXT_JUSTIFY_CENTER);

        dc.setColor(Graphics.COLOR_DK_GRAY, Graphics.COLOR_TRANSPARENT);
        dc.drawLine(w / 6, h - 1, w - w / 6, h - 1);
    }
}

// Hebrew title strip for the tefilla list.
class HebrewMenuTitle extends WatchUi.Drawable {

    private var mHebFont as Graphics.FontDefinition;

    function initialize(font as Graphics.FontDefinition) {
        Drawable.initialize({});
        mHebFont = font;
    }

    function draw(dc as Graphics.Dc) as Void {
        dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_BLACK);
        dc.clear();
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
        var y = (dc.getHeight() - dc.getFontHeight(mHebFont)) / 2;
        HebrewText.drawText(dc, dc.getWidth() / 2, y, mHebFont,
                            HebrewLabels.MENU_TITLE, Graphics.TEXT_JUSTIFY_CENTER);
    }
}

// Build a tefilla viewer for the current nusach and font size.
function buildTefillaView(id as Symbol) as HebrewText.View {
    var app = getApp();
    return new HebrewText.View({
        :title         => tefillaTitle(id),
        :pages         => tefillaPages(id, app.getNusach()),
        :justification => Graphics.TEXT_JUSTIFY_CENTER,
        :startPosition => :center,
        :fontSize      => app.getFontSize()
    });
}

// ── Tefilla content lookup ─────────────────────────────────────────────────
// Only Birchat Hamazon exists today; new tefillos slot in by id here.

function tefillaPages(id as Symbol, nusach as Number) as Array<String> {
    return BirchatHamazon.getPages(nusach);
}

function tefillaTitle(id as Symbol) as String {
    return WatchUi.loadResource(Rez.Strings.BirchatHamazon) as String;
}

// Tefilla text viewer delegate.  Reuses the library's scrolling behaviour and
// adds the MENU button → Settings shortcut.  Holds the view + id so Settings
// can apply changes to this tefilla live (see Settings sub-menus).
class TefillaDelegate extends HebrewText.Delegate {

    private var mView      as HebrewText.View;
    private var mTefillaId as Symbol;

    function initialize(view as HebrewText.View, tefillaId as Symbol) {
        HebrewText.Delegate.initialize(view);
        mView      = view;
        mTefillaId = tefillaId;
    }

    function onMenu() as Boolean {
        // Register this tefilla so Settings changes refresh it in place; an
        // unchanged Settings visit touches nothing, preserving scroll.
        getApp().setActiveTefilla(mView, mTefillaId);
        pushSettings();
        return true;
    }
}

// Push the Settings menu (shared by the tefilla list and every tefilla view).
function pushSettings() as Void {
    WatchUi.pushView(new SettingsMenuView(),
                     new SettingsMenuDelegate(),
                     WatchUi.SLIDE_LEFT);
}
