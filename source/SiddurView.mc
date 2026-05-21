import Toybox.Graphics;
import Toybox.Lang;
import Toybox.WatchUi;

//
// SiddurView — smooth-scrolling Hebrew prayer display for any Garmin watch.
//
// All Hebrew characters in the prayer text are Private Use Area code points
// so Garmin's BiDi engine never fires on them.  RTL rendering is simulated
// by reversing both word order and character order within each word before
// passing the string to drawText (which renders strictly LTR).
//
// Layout:  all pages are flattened into one line array (mAllLines).
//          mScrollPx is the pixel offset; line i draws at
//              y = h/2 - mFontH - mScrollPx + i * mFontH
//          so at mScrollPx=0 the first line sits one font-height above the
//          screen midpoint.  Scrolling forward raises the text, letting it
//          fill the entire top half.  The title bar is redrawn last so text
//          that scrolls into that region is cleanly masked.
//
class SiddurView extends WatchUi.View {

    private var mPages    as Array<String>;
    private var mTitle    as String;
    private var mAllLines as Array<String> = [] as Array<String>;
    private var mScrollPx as Number = 0;
    private var mLayoutDone as Boolean = false;
    private var mFont     as Graphics.FontDefinition? = null;
    private var mFontH    as Number = 0;

    function initialize(title as String, pages as Array<String>) {
        View.initialize();
        mTitle = title;
        mPages = pages;
    }

    // ── Navigation ──────────────────────────────────────────────────────────

    function nextPage() as Boolean {
        if (mFontH == 0) { return false; }
        var maxScroll = _maxScrollPx();
        if (mScrollPx < maxScroll) {
            mScrollPx += mFontH;
            if (mScrollPx > maxScroll) { mScrollPx = maxScroll; }
            WatchUi.requestUpdate();
            return true;
        }
        return false;
    }

    function prevPage() as Boolean {
        if (mScrollPx > 0) {
            mScrollPx -= mFontH;
            if (mScrollPx < 0) { mScrollPx = 0; }
            WatchUi.requestUpdate();
            return true;
        }
        return false;
    }

    function pageIndex() as Number { return mScrollPx / (mFontH == 0 ? 1 : mFontH); }
    function pageCount() as Number { return mAllLines.size(); }

    // ── Drawing ─────────────────────────────────────────────────────────────

    function onUpdate(dc as Graphics.Dc) as Void {
        dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_BLACK);
        dc.clear();

        var w = dc.getWidth();
        var h = dc.getHeight();

        // Select font once (needs dc for getFontHeight).
        if (mFont == null) {
            mFont = pickFont(w);
            mFontH = dc.getFontHeight(mFont) + 2;
        }

        // Flatten all pages into one line array on first draw.
        if (!mLayoutDone) {
            mAllLines = [] as Array<String>;
            for (var p = 0; p < mPages.size(); p++) {
                if (p > 0) { mAllLines.add(""); }
                var pl = layoutPage(dc, mPages[p], mFont as Graphics.FontDefinition, w);
                for (var li = 0; li < pl.size(); li++) {
                    mAllLines.add(pl[li]);
                }
            }
            mLayoutDone = true;
        }

        var titleH = dc.getFontHeight(Graphics.FONT_XTINY) + 6;
        var indicH = dc.getFontHeight(Graphics.FONT_XTINY) + 4;

        // ── 1. Draw text lines (may temporarily overlap the title region;
        //       the title bar is redrawn on top in step 2).
        //   Line i is at y = yBase + i * mFontH.
        //   yBase puts line 0 one font-height above the screen midpoint so
        //   the opening verse is immediately visible on first load.
        var usable  = w - 80;
        var yBase   = h / 2 - mFontH - mScrollPx;
        var centerX = w / 2;
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
        for (var i = 0; i < mAllLines.size(); i++) {
            var y = yBase + i * mFontH;
            if (y + mFontH <= 0) { continue; }   // fully above screen
            if (y >= h - indicH) { break; }        // below scroll bar
            drawLine(dc, centerX, y, mAllLines[i], usable,
                     mFont as Graphics.FontDefinition);
        }

        // ── 2. Redraw title bar on top so text scrolling into the header
        //       region is cleanly masked.
        dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(0, 0, w, titleH);
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
        dc.drawText(w / 2, 2, Graphics.FONT_XTINY, mTitle,
                    Graphics.TEXT_JUSTIFY_CENTER);

        // ── 3. Scroll-position indicator.
        drawScrollBar(dc, w, h, indicH);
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
    // usable width accounts for the circular screen's narrower lower region.
    private function layoutPage(dc as Graphics.Dc, text as String,
                                 font as Graphics.FontDefinition,
                                 maxWidth as Number) as Array<String> {
        var usable = maxWidth - 80;
        var result = [] as Array<String>;

        var paragraphs = strSplit(text, "\n\n");
        for (var p = 0; p < paragraphs.size(); p++) {
            if (p > 0) { result.add(""); }
            var paraLines = strSplit(paragraphs[p], "\n");
            for (var pl = 0; pl < paraLines.size(); pl++) {
                var words = strSplit(paraLines[pl], " ");
                var lineWords = [] as Array<String>;
                var lineWidth = 0;

                for (var wi = 0; wi < words.size(); wi++) {
                    var word = words[wi];
                    if (word.length() == 0) { continue; }
                    var wordW = dc.getTextWidthInPixels(word, font);
                    var spaceW = lineWords.size() > 0
                        ? dc.getTextWidthInPixels(" ", font) : 0;

                    if (lineWords.size() > 0 && lineWidth + spaceW + wordW > usable) {
                        result.add(justifiedJoin(lineWords));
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

    // Like reverseJoin but uses \x01 as separator so drawLine knows to justify.
    // Only called for wrapped full lines (2+ words); single-word results have no
    // separator and fall through to centered rendering automatically.
    private function justifiedJoin(words as Array<String>) as String {
        var s = "";
        for (var i = words.size() - 1; i >= 0; i--) {
            if (s.length() > 0) { s = s + "\x01"; }
            s = s + reverseStr(words[i]);
        }
        return s;
    }

    // Draw one display line.  If the line contains \x01 word separators it is
    // a justified full line: words are spaced to fill the usable width exactly.
    // Otherwise the line is drawn centered (terminal / single-word lines).
    private function drawLine(dc as Graphics.Dc, centerX as Number, y as Number,
                               line as String, usable as Number,
                               font as Graphics.FontDefinition) as Void {
        if (line.find("\x01") != null) {
            var words = strSplit(line, "\x01");
            var n = words.size();
            var totalW = 0;
            for (var wi = 0; wi < n; wi++) {
                totalW += dc.getTextWidthInPixels(words[wi], font);
            }
            var extra = usable - totalW;
            var gapW = n > 1 ? extra / (n - 1) : 0;
            if (gapW < 0) { gapW = 0; }
            var x = centerX - usable / 2;
            for (var wi = 0; wi < n; wi++) {
                dc.drawText(x, y, font, words[wi], Graphics.TEXT_JUSTIFY_LEFT);
                x += dc.getTextWidthInPixels(words[wi], font) + gapW;
            }
        } else {
            dc.drawText(centerX, y, font, line, Graphics.TEXT_JUSTIFY_CENTER);
        }
    }

    // Thin horizontal progress bar showing scroll position.
    private function drawScrollBar(dc as Graphics.Dc,
                                    w as Number, h as Number,
                                    indicH as Number) as Void {
        var maxScroll = _maxScrollPx();
        if (maxScroll <= 0) { return; }

        var barW  = w / 2;
        var barH  = 3;
        var barX  = (w - barW) / 2;
        var barY  = h - indicH / 2;

        dc.setColor(Graphics.COLOR_DK_GRAY, Graphics.COLOR_TRANSPARENT);
        dc.fillRoundedRectangle(barX, barY, barW, barH, 1);

        var fillW = mScrollPx * barW / maxScroll;
        if (fillW > barW) { fillW = barW; }
        if (fillW > 0) {
            dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
            dc.fillRoundedRectangle(barX, barY, fillW, barH, 1);
        }
    }
}
