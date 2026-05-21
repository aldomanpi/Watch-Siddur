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
    // Touch drag state
    private var mDragging     as Boolean = false;
    private var mFirstMove    as Boolean = true;
    private var mPrevDragY    as Number  = 0;
    private var mVelocity     as Float   = 0.0f;  // px/frame, smoothed
    private var mMomentum     as Boolean = false;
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

    private function _startScrollTimer() as Void {
        if (mScrollTimer == null) {
            mScrollTimer = new Timer.Timer();
        }
        (mScrollTimer as Timer.Timer).start(method(:onScrollTick), 16, true);
    }

    // Single timer tick handles two modes:
    //   momentum — friction-based coast after a touch release
    //   button   — linear 5 px/tick snap to mScrollTarget
    public function onScrollTick() as Void {
        if (mMomentum) {
            mVelocity = mVelocity * 0.92f;
            var absV = mVelocity >= 0.0f ? mVelocity : -mVelocity;
            if (absV < 1.0f) {
                mMomentum = false;
                mVelocity = 0.0f;
                (mScrollTimer as Timer.Timer).stop();
                _snapToLine();
                return;
            }
            var step = mVelocity.toNumber();
            var newScroll = mScrollPx + step;
            var mx = _maxScrollPx();
            if (newScroll <= 0)  { newScroll = 0;  mMomentum = false; }
            if (newScroll >= mx) { newScroll = mx; mMomentum = false; }
            mScrollPx = newScroll;
            mScrollTarget = newScroll;
            WatchUi.requestUpdate();
            if (!mMomentum) {
                (mScrollTimer as Timer.Timer).stop();
                _snapToLine();
            }
        } else {
            var diff = mScrollTarget - mScrollPx;
            var absDiff = diff < 0 ? -diff : diff;
            if (absDiff <= 5) {
                mScrollPx = mScrollTarget;
                (mScrollTimer as Timer.Timer).stop();
            } else {
                mScrollPx += diff > 0 ? 5 : -5;
            }
            WatchUi.requestUpdate();
        }
    }

    private function _snapToLine() as Void {
        if (mFontH <= 0) { return; }
        var rounded = ((mScrollPx + mFontH / 2) / mFontH) * mFontH;
        var mx = _maxScrollPx();
        if (rounded < 0)  { rounded = 0; }
        if (rounded > mx) { rounded = mx; }
        if (rounded != mScrollPx) {
            mScrollTarget = rounded;
            _startScrollTimer();
        }
    }

    // Touch-drag scrolling.
    //
    // Jump fix: the first onDrag event after touch-down fires with the
    // finger already in motion.  We absorb that first coordinate as the
    // new reference instead of computing a delta from it, so the very
    // first visible frame is always a smooth incremental move.
    //
    // Momentum: velocity is a 60/40 EMA of per-frame deltas.  On release,
    // if velocity is significant the timer coasts with 0.92 friction/tick.

    function touchDown(y as Number) as Void {
        if (mScrollTimer != null) { (mScrollTimer as Timer.Timer).stop(); }
        mMomentum  = false;
        mVelocity  = 0.0f;
        mPrevDragY = y;
        mFirstMove = true;
        mDragging  = true;
        mScrollTarget = mScrollPx;
    }

    function touchMove(y as Number) as Void {
        if (!mDragging) { return; }
        if (mFirstMove) {
            mPrevDragY = y;   // absorb first coordinate, emit no delta
            mFirstMove = false;
            return;
        }
        var delta = mPrevDragY - y;
        mPrevDragY = y;
        mVelocity = delta.toFloat() * 0.6f + mVelocity * 0.4f;
        var newScroll = mScrollPx + delta;
        var mx = _maxScrollPx();
        if (newScroll < 0)  { newScroll = 0; }
        if (newScroll > mx) { newScroll = mx; }
        mScrollPx = newScroll;
        mScrollTarget = newScroll;
        WatchUi.requestUpdate();
    }

    function touchUp(y as Number) as Void {
        if (!mDragging) { return; }
        mDragging = false;
        if (!mFirstMove) { touchMove(y); }
        _launchMomentumOrSnap();
    }

    // Called when BehaviorDelegate classifies the gesture as a swipe instead
    // of completing the onDrag sequence — ensures momentum fires for fast flicks.
    function cancelDrag() as Void {
        if (!mDragging) { return; }
        mDragging = false;
        _launchMomentumOrSnap();
    }

    private function _launchMomentumOrSnap() as Void {
        var absV = mVelocity >= 0.0f ? mVelocity : -mVelocity;
        if (absV > 1.5f) {
            mMomentum = true;
            _startScrollTimer();
        } else {
            _snapToLine();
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
