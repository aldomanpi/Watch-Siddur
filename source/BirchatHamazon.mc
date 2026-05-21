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
        pages.add(
            "יר לת\n" +
            "ב ה׳ ת ית ן\n" +
            "ינ ים\n\n" +
            "ז א חק ינ\n" +
            "נ ה\n" +
            "ז אר ם\n" +
            "יל ה׳ ת ם ה"
        );
        pages.add(
            "יל ה׳ ת נ\n" +
            "ינ ים\n\n" +
            "ה ה׳ ת ינ\n" +
            "יים ב\n\n" +
            "ים ה\n" +
            "ה ר"
        );
        pages.add(
            "ל  ה\n" +
            "א  ע\n" +
            "א בא ה\n" +
            "א יו"
        );

        // ── 1. Zimmun (leader's call — said when 3+ adults present) ──────────
        pages.add(getZimmun(nusach));
        pages.add(
            "ר נ \n" +
            "טב ינ\n\n" +
            "ר הא ר מ"
        );

        // ── 2. First Bracha — Birkat HaZon (same across all nuschaos) ─────────
        pages.add(
            "ר ה ה׳\n" +
            "ינ  עם\n" +
            "ן ת עם \n" +
            "טב ן ד\n" +
            "ים"
        );
        pages.add(
            "הא נן ם\n" +
            "ל ר\n" +
            "י עם \n\n" +
            "טב דל\n" +
            "יד א ר נ\n" +
            "ל ר נ זן\n" +
            "עם ד"
        );
        pages.add(
            "בר מ דל\n" +
            "י הא ל ן ס\n" +
            "ל יב ל\n" +
            "ין זן\n" +
            "ל יו ר א\n\n" +
            "ר ה ה׳\n" +
            "ן ת ל"
        );

        // ── 3. Second Bracha — Birkat HaAretz (nusach variants) ───────────────
        pages.add(getBirchatHaaretzOpening(nusach));
        pages.add(getBirchatHaaretzMiddle(nusach));
        pages.add(getBirchatHaaretzClosing(nusach));

        // ── 4. Third Bracha — Boneh Yerushalayim (nusach variants) ───────────
        pages.add(getBonehOpening(nusach));
        pages.add(getBonehMiddle(nusach));
        pages.add(getBonehClosing(nusach));

        // ── 5. Fourth Bracha — HaTov VeHaMeitiv (same core text) ─────────────
        pages.add(
            "ר ה ה׳\n" +
            "ינ  עם\n" +
            "ל ינ נ\n" +
            "ינ נ\n" +
            "נ ינ\n" +
            "דנ ד ב"
        );
        pages.add(
            "רנ רה ל\n" +
            " ב\n" +
            "יב ל\n" +
            "ל ים ים\n" +
            "הא יב הא יב\n" +
            "הא ייב נ"
        );
        pages.add(
            "הא נ הא גנ\n" +
            "הא נ ד\n" +
            "ן ד\n" +
            "ים ח\n" +
            "ה ה\n" +
            "ה יה\n" +
            "ה ה ה\n" +
            "ים ים לם\n" +
            "ל טב"
        );
        pages.add(
            "ל טב עם\n" +
            "ל נ\n\n" +
            "ר ה ה׳\n" +
            "ב יב"
        );

        // ── 6. Harachaman prayers ─────────────────────────────────────────────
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
    //   Ashkenaz / Sefard — "ת ן ן י"
    //                        (with permission of our masters and teachers)
    //   Edut HaMizrach    — "ת קם ת ה
    //                        ת ין"
    //                        (with permission of the Omnipresent, the Torah,
    //                         and those seated here)

    private static function getZimmun(nusach as Number) as String {
        var opening =
            "ן\n\n" +
            "י \n\n" +
            "י ם ה׳ \n" +
            "ה ד עם\n\n";

        if (nusach == NUSACH_MIZRACH) {
            return opening +
                "ת קם\n" +
                "ת ה\n" +
                "ת ין\n" +
                " נ ";
        } else {
            // Ashkenaz and Sefard
            return opening +
                "ת ן\n" +
                "ן י\n" +
                " נ ";
        }
    }

    // ─────────────────────────────────────────────────────────────────────────
    // Second Bracha sections
    // ─────────────────────────────────────────────────────────────────────────

    private static function getBirchatHaaretzOpening(nusach as Number) as String {
        // Ashkenaz and Sefard include "ועל בריתך שחתמת בבשרנו"
        // Edut HaMizrach places the covenant mention after "ועל תורתך"
        var common =
            "נה  ה׳ ינ\n" +
            "ל \n" +
            "בינ\n" +
            "ץ ה טה\n" +
            "ה";
        return common;
    }

    private static function getBirchatHaaretzMiddle(nusach as Number) as String {
        if (nusach == NUSACH_MIZRACH) {
            // Edut HaMizrach: covenant mention after Torah
            return
                "ל האנ\n" +
                "ה׳ ינ\n" +
                "ץ ם\n" +
                "ינ ית ים\n\n" +
                "ל  נ\n" +
                "ל י\n" +
                " נ\n" +
                "ל ים ן ד\n" +
                "חנ\n" +
                "ל ית זן\n" +
                "ה ן ס\n" +
                "אנ יד";
        } else {
            // Ashkenaz and Sefard: covenant mention before Torah
            return
                "ל האנ\n" +
                "ה׳ ינ\n" +
                "ץ ם\n" +
                "ינ ית ים\n\n" +
                "ל י\n" +
                " נ\n" +
                "ל  נ\n" +
                "ל י הנ\n" +
                "ל ים ן ד\n" +
                "חנ\n" +
                "ל ית זן";
        }
    }

    private static function getBirchatHaaretzClosing(nusach as Number) as String {
        var closing =
            "ל ל ה׳ ינ\n" +
            "נ מים \n" +
            "ים א\n" +
            " \n" +
            "י ל י יד\n" +
            "עם ד\n\n";

        if (nusach == NUSACH_ASHKENAZ) {
            closing += "תב  \n" +
                       " ת ה׳ י\n" +
                       "ל ץ ה\n" +
                       "ר ן \n\n" +
                       "ר ה ה׳\n" +
                       "ל ץ ל זן";
        } else if (nusach == NUSACH_SEFARD) {
            closing += "תב  \n" +
                       " ת ה׳ י\n" +
                       "ל ץ ה\n" +
                       "ר ן \n\n" +
                       "ר ה ה׳\n" +
                       "ל ץ ל זן";
        } else {
            // Edut HaMizrach — slightly different verse citation
            closing += "תב  \n" +
                       " ת ה׳ י\n" +
                       "ל ץ ה\n" +
                       "ר ן \n\n" +
                       "ר ה ה׳\n" +
                       "ל ץ ל זן";
        }
        return closing;
    }

    // ─────────────────────────────────────────────────────────────────────────
    // Third Bracha — Boneh Yerushalayim
    // ─────────────────────────────────────────────────────────────────────────

    private static function getBonehOpening(nusach as Number) as String {
        return
            "ם א ה׳ ינ\n" +
            "ל ל \n" +
            "ל רם י\n" +
            "ל ן ן ב\n" +
            "ל כת ית ד\n" +
            "י\n" +
            "ל ת דל\n" +
            "ד\n" +
            "א  יו";
    }

    private static function getBonehMiddle(nusach as Number) as String {
        if (nusach == NUSACH_MIZRACH) {
            return
                "ינ ינ\n" +
                "נ זנ\n" +
                "נ נ\n" +
                "ינ\n" +
                "ח נ ה׳ ינ\n" +
                "ה ל רינ\n\n" +
                "א ל ינ\n" +
                "ה׳ ינ\n" +
                "א יי ת ר ם\n" +
                "א יי ם\n" +
                "י ם \n" +
                "ה תה\n" +
                "דה ה";
        } else {
            // Ashkenaz and Sefard share this formulation
            return
                "ינ ינ\n" +
                "נ זנ\n" +
                "נ נ\n" +
                "ינ\n" +
                "ח נ ה׳ ינ\n" +
                "ה ל רינ\n\n" +
                "א ל ינ\n" +
                "ה׳ ינ\n" +
                "א יי ת\n" +
                "ר ם\n" +
                "א יי ם\n" +
                "י ם \n" +
                "ה תה\n" +
                "דה ה";
        }
    }

    private static function getBonehClosing(nusach as Number) as String {
        var s =
            "א ב א ם\n" +
            "עם ד\n\n";

        // Shabbat insert — Retzeh (said every Shabbat)
        s +=
            "ה ינ\n" +
            "ה׳ ינ\n" +
            "י\n" +
            "ת ים\n" +
            "יי\n" +
            "ת דל\n" +
            "ד ה\n\n";

        s +=
            "ה רם\n" +
            "יר \n" +
            "ה ינ\n\n" +
            "ר ה ה׳\n";

        if (nusach == NUSACH_ASHKENAZ) {
            s += "ה יו רם\n" +
                 "ן";
        } else if (nusach == NUSACH_SEFARD) {
            s += "ה יו רם\n" +
                 "ן";
        } else {
            // Edut HaMizrach
            s += "ה רם\n" +
                 "ן";
        }
        return s;
    }

    // ─────────────────────────────────────────────────────────────────────────
    // Harachaman prayers
    // ─────────────────────────────────────────────────────────────────────────

    private static function getHarachaman1(nusach as Number) as String {
        return
            "ן הא  ינ\n" +
            "עם ד\n\n" +
            "ן הא \n" +
            "ם ץ\n\n" +
            "ן הא ח\n" +
            "דר ים\n" +
            "ר נ ד\n" +
            "ח ים\n" +
            "ר נ ד\n" +
            "עי עים";
    }

    private static function getHarachaman2(nusach as Number) as String {
        var s =
            "ן הא נ\n" +
            "בד\n\n" +
            "ן הא ר\n" +
            "נ ל אנ\n" +
            "הא יינ\n" +
            "קת נ\n\n" +
            "ן הא ח נ\n" +
            "ה ה\n" +
            "ת ה\n" +
            "ל ן ה\n" +
            "נ יו";

        if (nusach == NUSACH_SEFARD) {
            // Nusach Sefard adds mention of Eliyahu HaNavi
            s += "\n\n" +
                 "ן הא ח נ\n" +
                 "ת ה יא\n" +
                 "כר ב\n" +
                 "יר נ\n" +
                 "רת טבת\n" +
                 "עת מת";
        }
        return s;
    }

    private static function getHarachaman3(nusach as Number) as String {
        var s =
            "ן הא \n" +
            "ת ל ת ה\n" +
            "ת ת ת ה\n\n" +
            "ן הא  אי\n" +
            "ת י\n" +
            "ת י\n" +
            "ת ל ר י\n\n" +
            "ן הא \n" +
            "ת ית ל\n" +
            "אית ית נ";

        if (nusach == NUSACH_MIZRACH) {
            // Edut HaMizrach traditionally adds this blessing
            s += "\n\n" +
                 "ן הא ח ה\n" +
                 "ה ל ה ינ";
        }
        return s;
    }

    // ─────────────────────────────────────────────────────────────────────────
    // Closing verses
    // ─────────────────────────────────────────────────────────────────────────

    private static function getClosing(nusach as Number) as String {
        var s =
            "ה לם ריו\n" +
            "הא ה לם ינ\n" +
            "ל ל ל\n" +
            "ר ן\n\n" +
            "רא ת ה׳ יו\n" +
            "י ין סר ייו\n\n" +
            "יים  ב\n" +
            "י ה׳ א ר\n" +
            "ל טב\n\n" +
            "הד ה׳ י טב\n" +
            "י עם \n\n" +
            " ת \n" +
            "י ל י צן\n\n" +
            "ר ר ר ח\n" +
            "ה׳\n" +
            "ה ה׳ ח";

        if (nusach == NUSACH_ASHKENAZ || nusach == NUSACH_SEFARD) {
            s += "\n\n" +
                 "ר יי ם י\n" +
                 "א יי יק ב\n" +
                 "ע  ם";
        }

        s += "\n\n" +
             "ה׳ ז  ן\n" +
             "ה׳  ת  לם";

        return s;
    }
}
