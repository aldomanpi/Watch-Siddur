import Toybox.Graphics;
import Toybox.Lang;
import Toybox.WatchUi;

//
// SiddurView — displays paginated Hebrew prayer text on any Garmin watch.
//
// Hebrew is stored in logical (book) order.  Since Garmin's drawText renders
// glyphs strictly left-to-right, we simulate RTL by reversing word order on
// each display line and right-aligning the result.  The custom Hebrew bitmap
// font (resources/fonts/hebrew.ttf) ensures glyphs are correct regardless of
// what system fonts the device has installed.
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

    // Choose the largest Hebrew font size that leaves a comfortable margin.
    private function pickFont(screenWidth as Number) as Graphics.FontDefinition {
        // Try the custom resource fonts; fall back to system fonts gracefully.
        var f = null as Graphics.FontDefinition?;
        try {
            if (screenWidth >= 360) {
                f = WatchUi.loadResource(Rez.Fonts.hebrewLarge) as Graphics.FontDefinition;
            } else if (screenWidth >= 260) {
                f = WatchUi.loadResource(Rez.Fonts.hebrewMedium) as Graphics.FontDefinition;
            } else {
                f = WatchUi.loadResource(Rez.Fonts.hebrewSmall) as Graphics.FontDefinition;
            }
        } catch (e instanceof Lang.Exception) {
            // Font file not yet installed — fall back to built-in system font.
            f = null;
        }
        // System-font fallback (Hebrew glyphs will be missing, but app won't crash)
        if (f == null) {
            if (screenWidth >= 360) {
                f = Graphics.FONT_MEDIUM as Graphics.FontDefinition;
            } else {
                f = Graphics.FONT_SMALL as Graphics.FontDefinition;
            }
        }
        return f as Graphics.FontDefinition;
    }

    // Break one page of text into display lines ready for right-to-left
    // rendering.  Input uses logical Hebrew order; output has word order
    // reversed per line so drawText (LTR) produces correct visual RTL.
    private function layoutPage(dc as Graphics.Dc, text as String,
                                 font as Graphics.FontDefinition,
                                 maxWidth as Number) as Array<String> {
        var usable = maxWidth - 16;  // 8px margin each side
        var result = [] as Array<String>;

        // Split into paragraphs on \n\n, then lines on \n.
        var paragraphs = text.split("\n\n");
        for (var p = 0; p < paragraphs.size(); p++) {
            if (p > 0) {
                // Blank spacer line between paragraphs
                result.add("");
            }
            var paraLines = paragraphs[p].split("\n");
            for (var pl = 0; pl < paraLines.size(); pl++) {
                var words = paraLines[pl].split(" ");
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

    // Reverse an array of Hebrew words and join with spaces.
    // This converts logical-order words into visual LTR display order so
    // a right-to-left reader sees the correct reading sequence.
    private function reverseJoin(words as Array<String>) as String {
        var s = "";
        for (var i = words.size() - 1; i >= 0; i--) {
            if (s.length() > 0) { s = s + " "; }
            s = s + words[i];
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
