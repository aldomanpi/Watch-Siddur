import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Timer;
import Toybox.WatchUi;

//
// SiddurView — smooth-scrolling Hebrew prayer display for any Garmin watch.
//
// All Hebrew characters in the prayer text are Private Use Area code points
// so Garmin's BiDi engine never fires on them.  RTL rendering is simulated
// by reversing both word order and character order within each word before
// passing the string to drawText (which renders strictly LTR).
//
// Pages that contain section headers start with "|".  The flatten loop
// stores them in mAllLines with the "|" prefix intact; the draw loop
// renders them in gray so they are visually distinct from prayer text.
//
// Layout:  all pages are flattened into one line array (mAllLines).
//          mScrollPx is the animated pixel offset; mScrollTarget is where
//          the next button-press aims.  A 16 ms timer steps mScrollPx
//          toward mScrollTarget so scrolling is visually smooth.
//
class SiddurView extends WatchUi.View {

    private var mPages        as Array<String>;
    private var mTitle        as String;
    private var mAllLines     as Array<String> = [] as Array<String>;
    private var mScrollPx     as Number = 0;
    private var mScrollTarget as Number = 0;
    private var mScrollTimer  as Timer.Timer? = null;
    private var mDragStartY      as Number = 0;
    private var mDragStartScroll as Number = 0;
    private var mDragging        as Boolean = false;
    private var mLayoutDone   as Boolean = false;
    private var mFont         as Graphics.FontDefinition? = null;
    private var mFontH        as Number = 0;

    function initialize(title as String, pages as Array<String>) {
        View.initialize();
        mTitle = title;
        mPages = pages;
    }

    // ── Navigation ──────────────────────────────────────────────────────────

    function nextPage() as Boolean {
        if (mFontH == 0) { return false; }
        var maxScroll = _maxScrollPx();
        if (mScrollTarget < maxScroll) {
            mScrollTarget += mFontH;
            if (mScrollTarget > maxScroll) { mScrollTarget = maxScroll; }
            _startScrollTimer();
            return true;
        }
        return false;
    }

    function prevPage() as Boolean {
        if (mScrollTarget > 0) {
            mScrollTarget -= mFontH;
            if (mScrollTarget < 0) { mScrollTarget = 0; }
            _startScrollTimer();
            return true;
        }
        return false;
    }

    function pageIndex() as Number { return mScrollTarget / (mFontH == 0 ? 1 : mFontH); }
    function pageCount() as Number { return mAllLines.size(); }

    // Smooth-scroll timer: fires every 16 ms and advances mScrollPx by 5 px
    // toward mScrollTarget (~130 ms per line, fast enough to feel instant).
    private function _startScrollTimer() as Void {
        if (mScrollTimer == null) {
            mScrollTimer = new Timer.Timer();
        }
        (mScrollTimer as Timer.Timer).start(method(:onScrollTick), 16, true);
    }

    public function onScrollTick() as Void {
        var diff = mScrollTarget - mScrollPx;
        var absDiff = diff < 0 ? -diff : diff;
        if (absDiff <= 5) {
            mScrollPx = mScrollTarget;
            (mScrollTimer as Timer.Timer).stop();
        } else if (diff > 0) {
            mScrollPx += 5;
        } else {
            mScrollPx -= 5;
        }
        WatchUi.requestUpdate();
    }

    // Touch-drag scrolling — content tracks finger 1:1, snaps to line on release.

    function touchDown(y as Number) as Void {
        if (mScrollTimer != null) { (mScrollTimer as Timer.Timer).stop(); }
        mDragStartY = y;
        mDragStartScroll = mScrollPx;
        mDragging = true;
    }

    function touchMove(y as Number) as Void {
        if (!mDragging) { return; }
        var s = mDragStartScroll + (mDragStartY - y);
        var mx = _maxScrollPx();
        if (s < 0)  { s = 0; }
        if (s > mx) { s = mx; }
        mScrollPx = s;
        mScrollTarget = s;
        WatchUi.requestUpdate();
    }

    function touchUp(y as Number) as Void {
        if (!mDragging) { return; }
        mDragging = false;
        touchMove(y);
        // Snap to nearest line boundary via the smooth-scroll timer.
        if (mFontH > 0) {
            var rounded = ((mScrollPx + mFontH / 2) / mFontH) * mFontH;
            var mx = _maxScrollPx();
            if (rounded < 0)  { rounded = 0; }
            if (rounded > mx) { rounded = mx; }
            if (rounded != mScrollPx) {
                mScrollTarget = rounded;
                _startScrollTimer();
            }
        }
    }

    // ── Drawing ─────────────────────────────────────────────────────────────

    function onUpdate(dc as Graphics.Dc) as Void {
        dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_BLACK);
        dc.clear();

        var w = dc.getWidth();
        var h = dc.getHeight();

        if (mFont == null) {
            mFont = pickFont(w);
            mFontH = dc.getFontHeight(mFont) + 2;
        }

        if (!mLayoutDone) {
            mAllLines = [] as Array<String>;
            for (var p = 0; p < mPages.size(); p++) {
                if (p > 0) { mAllLines.add(""); }
                var pageText = mPages[p];
                if (pageText.length() > 0 &&
                        pageText.substring(0, 1).equals("|")) {
                    // Header page: reverse the words for RTL display, keep "|" prefix.
                    var words = strSplit(pageText.substring(1, pageText.length()), " ");
                    mAllLines.add("|" + reverseJoin(words));
                } else {
                    var pl = layoutPage(dc, pageText,
                                        mFont as Graphics.FontDefinition, w);
                    for (var li = 0; li < pl.size(); li++) {
                        mAllLines.add(pl[li]);
                    }
                }
            }
            mLayoutDone = true;
        }

        var titleH  = dc.getFontHeight(Graphics.FONT_XTINY) + 6;
        var yBase   = h / 2 - mFontH - mScrollPx;
        var centerX = w / 2;

        for (var i = 0; i < mAllLines.size(); i++) {
            var y = yBase + i * mFontH;
            if (y + mFontH <= 0) { continue; }
            if (y >= h) { break; }
            var line = mAllLines[i];
            if (line.length() > 0 && line.substring(0, 1).equals("|")) {
                // Section header: render in gray to distinguish from prayer text.
                dc.setColor(Graphics.COLOR_LT_GRAY, Graphics.COLOR_TRANSPARENT);
                dc.drawText(centerX, y, mFont as Graphics.FontDefinition,
                            line.substring(1, line.length()),
                            Graphics.TEXT_JUSTIFY_CENTER);
                dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
            } else {
                dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
                dc.drawText(centerX, y, mFont as Graphics.FontDefinition,
                            line, Graphics.TEXT_JUSTIFY_CENTER);
            }
        }

        // Redraw title bar on top so text scrolling into the header is masked.
        dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(0, 0, w, titleH);
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
        dc.drawText(w / 2, 2, Graphics.FONT_XTINY, mTitle,
                    Graphics.TEXT_JUSTIFY_CENTER);
    }

    // ── Helpers ──────────────────────────────────────────────────────────────

    private function _maxScrollPx() as Number {
        var n = mAllLines.size();
        if (n <= 1 || mFontH == 0) { return 0; }
        return (n - 2) * mFontH;
    }

    private function pickFont(screenWidth as Number) as Graphics.FontDefinition {
        var f = null as Graphics.FontDefinition?;
        try {
            f = WatchUi.loadResource(Rez.Fonts.hebrewFont) as Graphics.FontDefinition;
        } catch (e instanceof Lang.Exception) {
            f = null;
        }
        if (f == null) {
            f = (screenWidth >= 360 ? Graphics.FONT_MEDIUM : Graphics.FONT_SMALL)
                as Graphics.FontDefinition;
        }
        return f as Graphics.FontDefinition;
    }

    // Flatten one page of text into display-ready lines.
    // \n\n = paragraph break (blank line); \n within a paragraph is treated as
    // a space so the word-wrapper can fill each line based on actual word widths.
    private function layoutPage(dc as Graphics.Dc, text as String,
                                 font as Graphics.FontDefinition,
                                 maxWidth as Number) as Array<String> {
        var usable = maxWidth - 40;
        var result = [] as Array<String>;

        var paragraphs = strSplit(text, "\n\n");
        for (var p = 0; p < paragraphs.size(); p++) {
            if (p > 0) { result.add(""); }

            var srcLines = strSplit(paragraphs[p], "\n");
            var paraText = "";
            for (var sl = 0; sl < srcLines.size(); sl++) {
                if (sl > 0 && srcLines[sl].length() > 0) { paraText = paraText + " "; }
                paraText = paraText + srcLines[sl];
            }

            var words = strSplit(paraText, " ");
            var lineWords = [] as Array<String>;
            var lineWidth = 0;

            for (var wi = 0; wi < words.size(); wi++) {
                var word = words[wi];
                if (word.length() == 0) { continue; }
                var wordW = dc.getTextWidthInPixels(word, font);
                var spaceW = lineWords.size() > 0
                    ? dc.getTextWidthInPixels(" ", font) : 0;

                if (lineWords.size() > 0 && lineWidth + spaceW + wordW > usable) {
                    result.add(reverseJoin(lineWords));
                    lineWords = [word] as Array<String>;
                    lineWidth = wordW;
                } else {
                    lineWords.add(word);
                    lineWidth += spaceW + wordW;
                }
            }
            if (lineWords.size() > 0) {
                result.add(reverseJoin(lineWords));
            }
        }
        return result;
    }

    // CIQ 3.2-compatible split (String.split() unavailable).
    private function strSplit(str as String, delim as String) as Array<String> {
        var result = [] as Array<String>;
        var dlen = delim.length();
        var remaining = str;
        var idx = remaining.find(delim);
        while (idx != null) {
            result.add(remaining.substring(0, idx));
            remaining = remaining.substring(idx + dlen, remaining.length());
            idx = remaining.find(delim);
        }
        result.add(remaining);
        return result;
    }

    // Reverse word order on the line and character order within each word.
    // All prayer chars are PUA (no BiDi), so LTR drawText on this
    // reversed string produces correct right-to-left visual output.
    private function reverseJoin(words as Array<String>) as String {
        var s = "";
        for (var i = words.size() - 1; i >= 0; i--) {
            if (s.length() > 0) { s = s + " "; }
            s = s + reverseStr(words[i]);
        }
        return s;
    }

    private function reverseStr(word as String) as String {
        var len = word.length();
        var s = "";
        for (var i = len - 1; i >= 0; i--) {
            s = s + word.substring(i, i + 1);
        }
        return s;
    }

}
