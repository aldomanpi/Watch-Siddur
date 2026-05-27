// GENERATED FILE - DO NOT EDIT DIRECTLY
// Edit your original Hebrew source then re-run:
//   python tools/gen_font.py --text-files <src> --mc-files <src>
//
// Hebrew strings use Private Use Area (U+E000+) code points for
// pre-composed letter+nikud glyphs; see tools/gen_font.py.

// GENERATED FILE — DO NOT EDIT DIRECTLY
// Edit tools/gen_font.py (source text section) then re-run:
//   python tools/gen_font.py
//
// Hebrew strings use Private Use Area (U+E000+) code points for
// pre-composed letter+nikud glyphs; see tools/gen_font.py for the
// full PUA mapping.  The original Unicode source (with nikud) is
// in git history at commit 2f3330e.

import Toybox.Lang;

//
// Birchat HaMazon — Grace After Meals
//
// Text is stored in logical Hebrew reading order (right-to-left, as written
// in a printed siddur).  SiddurView reverses word order per display line so
// the text renders correctly on Garmin's left-to-right drawText engine.
//
// Each element of the returned Array<String> is ONE "page" shown on screen.
// Within a page:
//   \n   = explicit line break (e.g. end of verse)
//   \n\n = paragraph break (blank line between sections)
//
// Nusach differences are marked inline.  Key divergences:
//   Ashkenaz  — traditional German/Eastern-European rite
//   Sefard    — Hasidic (Nusach Ari / Nusach Sefard, Polish origin)
//   Mizrach   — Edut HaMizrach (Syrian/Iraqi/North-African Sephardic rite)
//
class BirchatHamazon {

    static function getPages(nusach as Number) as Array<String> {
        var pages = [] as Array<String>;

        // ── 0. Opening: Shir HaMaalot (Shabbat/Yom Tov) ─────────────────────
        pages.add("| ");
        pages.add(
            " \n" +
            "    \n" +
            " \n\n" +
            "   \n" +
            " \n" +
            "  \n" +
            "    "
        );
        pages.add(
            "   \n" +
            " \n\n" +
            "   \n" +
            " \n\n" +
            " \n" +
            " "
        );
        pages.add(
            "  \n" +
            "  \n" +
            "  \n" +
            " "
        );

        // ── 1. Zimmun (leader's call — said when 3+ adults present) ──────────
        pages.add("|");
        pages.add(getZimmun(nusach));
        pages.add(
            "  \n" +
            " \n\n" +
            "   "
        );

        // ── 2. First Bracha — Birkat HaZon (same across all nuschaos) ─────────
        pages.add("| ");
        pages.add(
            "  \n" +
            "  \n" +
            "   \n" +
            "  \n" +
            ""
        );
        pages.add(
            "  \n" +
            " \n" +
            "  \n\n" +
            " \n" +
            "   \n" +
            "   \n" +
            " "
        );
        pages.add(
            "  \n" +
            "    \n" +
            "  \n" +
            " \n" +
            "   \n\n" +
            "  \n" +
            "  "
        );

        // ── 3. Second Bracha — Birkat HaAretz (nusach variants) ───────────────
        pages.add("| ");
        pages.add(getBirchatHaaretzOpening(nusach));
        pages.add(getBirchatHaaretzMiddle(nusach));
        pages.add(getBirchatHaaretzClosing(nusach));

        // ── 4. Third Bracha — Boneh Yerushalayim (nusach variants) ───────────
        pages.add("| ");
        pages.add(getBonehOpening(nusach));
        pages.add(getBonehMiddle(nusach));
        pages.add(getBonehClosing(nusach));

        // ── 5. Fourth Bracha — HaTov VeHaMeitiv (same core text) ─────────────
        pages.add("| ");
        pages.add(
            "  \n" +
            "  \n" +
            "  \n" +
            " \n" +
            " \n" +
            "  "
        );
        pages.add(
            "  \n" +
            " \n" +
            " \n" +
            "  \n" +
            "   \n" +
            "  "
        );
        pages.add(
            "   \n" +
            "  \n" +
            " \n" +
            " \n" +
            " \n" +
            " \n" +
            "  \n" +
            "  \n" +
            " "
        );
        pages.add(
            "  \n" +
            " \n\n" +
            "  \n" +
            " "
        );

        // ── 6. Harachaman prayers ─────────────────────────────────────────────
        pages.add("|");
        pages.add(getHarachaman1(nusach));
        pages.add(getHarachaman2(nusach));
        pages.add(getHarachaman3(nusach));

        // ── 7. Closing — Oseh Shalom & Psalm verses ───────────────────────────
        pages.add(getClosing(nusach));

        return pages;
    }

    // ─────────────────────────────────────────────────────────────────────────
    // Zimmun
    // ─────────────────────────────────────────────────────────────────────────
    //
    // The "birshut" formula differs between traditions:
    //   Ashkenaz / Sefard — "   "
    //                        (with permission of our masters and teachers)
    //   Edut HaMizrach    — "   
    //                         "
    //                        (with permission of the Omnipresent, the Torah,
    //                         and those seated here)

    private static function getZimmun(nusach as Number) as String {
        var opening =
            "\n\n" +
            " \n\n" +
            "   \n" +
            "  \n\n";

        if (nusach == NUSACH_MIZRACH) {
            return opening +
                " \n" +
                " \n" +
                " \n" +
                "  ";
        } else {
            // Ashkenaz and Sefard
            return opening +
                " \n" +
                " \n" +
                "  ";
        }
    }

    // ─────────────────────────────────────────────────────────────────────────
    // Second Bracha sections
    // ─────────────────────────────────────────────────────────────────────────

    private static function getBirchatHaaretzOpening(nusach as Number) as String {
        // Ashkenaz and Sefard include "   "
        // Edut HaMizrach places the covenant mention after " "
        var common =
            "   \n" +
            " \n" +
            "\n" +
            "  \n" +
            "";
        return common;
    }

    private static function getBirchatHaaretzMiddle(nusach as Number) as String {
        if (nusach == NUSACH_MIZRACH) {
            // Edut HaMizrach: covenant mention after Torah
            return
                " \n" +
                " \n" +
                " \n" +
                "  \n\n" +
                "  \n" +
                " \n" +
                " \n" +
                "   \n" +
                "\n" +
                "  \n" +
                "  \n" +
                " ";
        } else {
            // Ashkenaz and Sefard: covenant mention before Torah
            return
                " \n" +
                " \n" +
                " \n" +
                "  \n\n" +
                " \n" +
                " \n" +
                "  \n" +
                "  \n" +
                "   \n" +
                "\n" +
                "  ";
        }
    }

    private static function getBirchatHaaretzClosing(nusach as Number) as String {
        var closing =
            "   \n" +
            "  \n" +
            " \n" +
            " \n" +
            "   \n" +
            " \n\n";

        if (nusach == NUSACH_ASHKENAZ) {
            closing += "  \n" +
                       "   \n" +
                       "  \n" +
                       "  \n\n" +
                       "  \n" +
                       "   ";
        } else if (nusach == NUSACH_SEFARD) {
            closing += "  \n" +
                       "   \n" +
                       "  \n" +
                       "  \n\n" +
                       "  \n" +
                       "   ";
        } else {
            // Edut HaMizrach — slightly different verse citation
            closing += "  \n" +
                       "   \n" +
                       "  \n" +
                       "  \n\n" +
                       "  \n" +
                       "   ";
        }
        return closing;
    }

    // ─────────────────────────────────────────────────────────────────────────
    // Third Bracha — Boneh Yerushalayim
    // ─────────────────────────────────────────────────────────────────────────

    private static function getBonehOpening(nusach as Number) as String {
        return
            "   \n" +
            "  \n" +
            "  \n" +
            "   \n" +
            "   \n" +
            "\n" +
            "  \n" +
            "\n" +
            "  ";
    }

    private static function getBonehMiddle(nusach as Number) as String {
        if (nusach == NUSACH_MIZRACH) {
            return
                " \n" +
                " \n" +
                " \n" +
                "\n" +
                "   \n" +
                "  \n\n" +
                "  \n" +
                " \n" +
                "    \n" +
                "  \n" +
                "  \n" +
                " \n" +
                " ";
        } else {
            // Ashkenaz and Sefard share this formulation
            return
                " \n" +
                " \n" +
                " \n" +
                "\n" +
                "   \n" +
                "  \n\n" +
                "  \n" +
                " \n" +
                "  \n" +
                " \n" +
                "  \n" +
                "  \n" +
                " \n" +
                " ";
        }
    }

    private static function getBonehClosing(nusach as Number) as String {
        var s =
            "   \n" +
            " \n\n";

        // Shabbat insert — Retzeh (said every Shabbat)
        s +=
            " \n" +
            " \n" +
            "\n" +
            " \n" +
            "\n" +
            " \n" +
            " \n\n";

        s +=
            " \n" +
            " \n" +
            " \n\n" +
            "  \n";

        if (nusach == NUSACH_ASHKENAZ) {
            s += "  \n" +
                 "";
        } else if (nusach == NUSACH_SEFARD) {
            s += "  \n" +
                 "";
        } else {
            // Edut HaMizrach
            s += " \n" +
                 "";
        }
        return s;
    }

    // ─────────────────────────────────────────────────────────────────────────
    // Harachaman prayers
    // ─────────────────────────────────────────────────────────────────────────

    private static function getHarachaman1(nusach as Number) as String {
        return
            "   \n" +
            " \n\n" +
            "  \n" +
            " \n\n" +
            "  \n" +
            " \n" +
            "  \n" +
            " \n" +
            "  \n" +
            " ";
    }

    private static function getHarachaman2(nusach as Number) as String {
        var s =
            "  \n" +
            "\n\n" +
            "  \n" +
            "  \n" +
            " \n" +
            " \n\n" +
            "   \n" +
            " \n" +
            " \n" +
            "  \n" +
            " ";

        if (nusach == NUSACH_SEFARD) {
            // Nusach Sefard adds mention of Eliyahu HaNavi
            s += "\n\n" +
                 "   \n" +
                 "  \n" +
                 " \n" +
                 " \n" +
                 " \n" +
                 " ";
        }
        return s;
    }

    private static function getHarachaman3(nusach as Number) as String {
        var s =
            "  \n" +
            "   \n" +
            "   \n\n" +
            "   \n" +
            " \n" +
            " \n" +
            "   \n\n" +
            "  \n" +
            "  \n" +
            "  ";

        if (nusach == NUSACH_MIZRACH) {
            // Edut HaMizrach traditionally adds this blessing
            s += "\n\n" +
                 "   \n" +
                 "   ";
        }
        return s;
    }

    // ─────────────────────────────────────────────────────────────────────────
    // Closing verses
    // ─────────────────────────────────────────────────────────────────────────

    private static function getClosing(nusach as Number) as String {
        var s =
            "  \n" +
            "   \n" +
            "  \n" +
            " \n\n" +
            "   \n" +
            "   \n\n" +
            "  \n" +
            "   \n" +
            " \n\n" +
            "   \n" +
            "  \n\n" +
            "  \n" +
            "   \n\n" +
            "   \n" +
            "\n" +
            "  ";

        if (nusach == NUSACH_ASHKENAZ || nusach == NUSACH_SEFARD) {
            s += "\n\n" +
                 "   \n" +
                 "   \n" +
                 "  ";
        }

        s += "\n\n" +
             "   \n" +
             "    ";

        return s;
    }
}
