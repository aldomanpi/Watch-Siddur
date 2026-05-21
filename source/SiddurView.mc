import Toybox.Graphics;
import Toybox.Lang;
import Toybox.WatchUi;

//
// SiddurView — displays paginated Hebrew prayer text on any Garmin watch.
//
// All Hebrew characters in the prayer text (including nikud) are stored as
// Private Use Area code points so Garmin's BiDi engine never fires on them.
// RTL rendering is simulated manually: each display line has its words
// reversed, and within every word the character order is reversed, so that
// drawText (which renders LTR) produces a correct right-to-left visual result.
//
class SiddurView extends WatchUi.View {

    // Raw pages — each element is the full text of one logical section.
    // Sections are separated by \n\n; explicit line-breaks within a
    // section are marked with \n.
    private var mPages   as Array<String>;
    private var mTitle   as String;
    private var mPageIdx as Number = 0;

    // Laid-out display lines for the current page, reversed for RTL.
    private var mLines   as Array<String> = [] as Array<String>;

    // True once onUpdate has run the first layout for this page.
    private var mLayoutDone as Boolean = false;

    // Chosen font resource (set on first onUpdate once dc is available).
    private var mFont    as Graphics.FontDefinition? = null;
    private var mFontH   as Number = 0;   // pixel height of one text line

    function initialize(title as String, pages as Array<String>) {
        View.initialize();
        mTitle = title;
        mPages = pages;
    }

    // ── Navigation ──────────────────────────────────────────────────────────

    function nextPage() as Boolean {
        if (mPageIdx < mPages.size() - 1) {
            mPageIdx++;
            mLayoutDone = false;
            WatchUi.requestUpdate();
            return true;
        }
        return false;
    }

    function prevPage() as Boolean {
        if (mPageIdx > 0) {
            mPageIdx--;
            mLayoutDone = false;
            WatchUi.requestUpdate();
            return true;
        }
        return false;
    }

    function pageIndex()  as Number { return mPageIdx; }
    function pageCount()  as Number { return mPages.size(); }

    // ── Drawing ─────────────────────────────────────────────────────────────

    function onUpdate(dc as Graphics.Dc) as Void {
        dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_BLACK);
        dc.clear();

        var w = dc.getWidth();
        var h = dc.getHeight();

        // Select font on the first draw — pick size that fits the screen.
        if (mFont == null) {
            mFont = pickFont(w);
            mFontH = dc.getFontHeight(mFont) + 2;  // +2px leading
        }

        // Build display lines for the current page if not yet done.
        if (!mLayoutDone) {
            mLines = layoutPage(dc, mPages[mPageIdx], mFont as Graphics.FontDefinition, w);
            mLayoutDone = true;
        }

        // How many lines fit between the title area and the page indicator?
        var titleH   = dc.getFontHeight(Graphics.FONT_XTINY) + 6;
        var indicH   = dc.getFontHeight(Graphics.FONT_XTINY) + 4;
        var textAreaH = h - titleH - indicH;
        var maxLines  = textAreaH / mFontH;

        // Title bar
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
        dc.drawText(w / 2, 2, Graphics.FONT_XTINY, mTitle,
                    Graphics.TEXT_JUSTIFY_CENTER);

        // Hebrew text lines — right-aligned, RTL reading order.
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
        var rightEdge = w - 8;
        var y = titleH + 2;
        var count = mLines.size() < maxLines ? mLines.size() : maxLines;
        for (var i = 0; i < count; i++) {
            dc.drawText(rightEdge, y, mFont as Graphics.FontDefinition,
                        mLines[i], Graphics.TEXT_JUSTIFY_RIGHT);
            y += mFontH;
        }

        // Page indicator dots at bottom
        drawPageDots(dc, w, h);
    }

    // ── Helpers ──────────────────────────────────────────────────────────────

    // Load the custom Hebrew font, falling back to a system font if the
    // TTF file has not been placed in resources/fonts/ yet.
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

    // Break one page of text into display lines ready for RTL rendering.
    // All Hebrew chars in the text are PUA (no BiDi), so direction is
    // simulated entirely here: words are reversed and characters within
    // each word are reversed so drawText (LTR) produces correct visual RTL.
    private function layoutPage(dc as Graphics.Dc, text as String,
                                 font as Graphics.FontDefinition,
                                 maxWidth as Number) as Array<String> {
        var usable = maxWidth - 16;  // 8px margin each side
        var result = [] as Array<String>;

        // Split into paragraphs on \n\n, then lines on \n.
        var paragraphs = strSplit(text, "\n\n");
        for (var p = 0; p < paragraphs.size(); p++) {
            if (p > 0) {
                // Blank spacer line between paragraphs
                result.add("");
            }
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
        }
        return result;
    }

    // String.split() is not available in CIQ 3.2; this replicates it using
    // find() and substring(), which are available from CIQ 1.0.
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

    // Reverse word order and reverse character order within each word.
    // All Hebrew prayer chars are PUA (no BiDi), so this manual reversal
    // is the sole mechanism producing correct right-to-left visual output.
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

    // Small dots at the bottom showing position within the page array.
    private function drawPageDots(dc as Graphics.Dc, w as Number, h as Number) as Void {
        var total = mPages.size();
        if (total <= 1) { return; }

        var dotR  = 3;
        var gap   = 8;
        var totalW = total * (dotR * 2) + (total - 1) * gap;
        var startX = (w - totalW) / 2 + dotR;
        var dotY   = h - dotR - 4;

        for (var i = 0; i < total; i++) {
            if (i == mPageIdx) {
                dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
                dc.fillCircle(startX + i * (dotR * 2 + gap), dotY, dotR);
            } else {
                dc.setColor(Graphics.COLOR_DK_GRAY, Graphics.COLOR_TRANSPARENT);
                dc.fillCircle(startX + i * (dotR * 2 + gap), dotY, dotR);
            }
        }
    }
}
