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
            "שיר המעלות\n" +
            "בשוב ה׳ את שיבת ציון\n" +
            "היינו כחלמים\n\n" +
            "אז ימלא שחוק פינו\n" +
            "ולשוננו רנה\n" +
            "אז יאמרו בגוים\n" +
            "הגדיל ה׳ לעשות עם אלה"
        );
        pages.add(
            "הגדיל ה׳ לעשות עמנו\n" +
            "היינו שמחים\n\n" +
            "שובה ה׳ את שביתנו\n" +
            "כאפיקים בנגב\n\n" +
            "הזרעים בדמעה\n" +
            "ברנה יקצרו"
        );
        pages.add(
            "הלוך ילך ובכה\n" +
            "נשא משך הזרע\n" +
            "בא יבוא ברנה\n" +
            "נשא אלמתיו"
        );

        // ── 1. Zimmun (leader's call — said when 3+ adults present) ──────────
        pages.add(getZimmun(nusach));
        pages.add(
            "ברוך שאכלנו משלו\n" +
            "ובטובו חיינו\n\n" +
            "ברוך הוא וברוך שמו"
        );

        // ── 2. First Bracha — Birkat HaZon (same across all nuschaos) ─────────
        pages.add(
            "ברוך אתה ה׳\n" +
            "אלהינו מלך העולם\n" +
            "הזן את העולם כלו\n" +
            "בטובו בחן בחסד\n" +
            "וברחמים"
        );
        pages.add(
            "הוא נותן לחם\n" +
            "לכל בשר\n" +
            "כי לעולם חסדו\n\n" +
            "ובטובו הגדול\n" +
            "תמיד לא חסר לנו\n" +
            "ואל יחסר לנו מזון\n" +
            "לעולם ועד"
        );
        pages.add(
            "בעבור שמו הגדול\n" +
            "כי הוא אל זן ומפרנס\n" +
            "לכל ומטיב לכל\n" +
            "ומכין מזון\n" +
            "לכל בריותיו אשר ברא\n\n" +
            "ברוך אתה ה׳\n" +
            "הזן את הכל"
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
            "ברוך אתה ה׳\n" +
            "אלהינו מלך העולם\n" +
            "האל אבינו מלכנו\n" +
            "אדירנו בוראנו\n" +
            "גאלנו יוצרנו\n" +
            "קדושנו קדוש יעקב"
        );
        pages.add(
            "רוענו רועה ישראל\n" +
            "המלך הטוב\n" +
            "והמטיב לכל\n" +
            "שבכל יום ויום\n" +
            "הוא הטיב הוא מטיב\n" +
            "הוא ייטיב לנו"
        );
        pages.add(
            "הוא גמלנו הוא גומלנו\n" +
            "הוא יגמלנו לעד\n" +
            "לחן ולחסד\n" +
            "ולרחמים ולרוח\n" +
            "הצלה והצלחה\n" +
            "ברכה וישועה\n" +
            "נחמה פרנסה וכלכלה\n" +
            "ורחמים וחיים ושלום\n" +
            "וכל טוב"
        );
        pages.add(
            "ומכל טוב לעולם\n" +
            "אל יחסרנו\n\n" +
            "ברוך אתה ה׳\n" +
            "הטוב והמטיב"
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
    //   Ashkenaz / Sefard — "ברשות מרנן ורבנן ורבותי"
    //                        (with permission of our masters and teachers)
    //   Edut HaMizrach    — "ברשות המקום וברשות התורה
    //                        וברשות המסבין"
    //                        (with permission of the Omnipresent, the Torah,
    //                         and those seated here)

    private static function getZimmun(nusach as Number) as String {
        var opening =
            "זמון\n\n" +
            "רבותי נברך\n\n" +
            "יהי שם ה׳ מברך\n" +
            "מעתה ועד עולם\n\n";

        if (nusach == NUSACH_MIZRACH) {
            return opening +
                "ברשות המקום\n" +
                "וברשות התורה\n" +
                "וברשות המסבין\n" +
                "נברך שאכלנו משלו";
        } else {
            // Ashkenaz and Sefard
            return opening +
                "ברשות מרנן\n" +
                "ורבנן ורבותי\n" +
                "נברך שאכלנו משלו";
        }
    }

    // ─────────────────────────────────────────────────────────────────────────
    // Second Bracha sections
    // ─────────────────────────────────────────────────────────────────────────

    private static function getBirchatHaaretzOpening(nusach as Number) as String {
        // Ashkenaz and Sefard include "ועל בריתך שחתמת בבשרנו"
        // Edut HaMizrach places the covenant mention after "ועל תורתך"
        var common =
            "נודה לך ה׳ אלהינו\n" +
            "על שהנחלת\n" +
            "לאבותינו\n" +
            "ארץ חמדה טובה\n" +
            "ורחבה";
        return common;
    }

    private static function getBirchatHaaretzMiddle(nusach as Number) as String {
        if (nusach == NUSACH_MIZRACH) {
            // Edut HaMizrach: covenant mention after Torah
            return
                "ועל שהוצאתנו\n" +
                "ה׳ אלהינו\n" +
                "מארץ מצרים\n" +
                "ופדיתנו מבית עבדים\n\n" +
                "ועל תורתך שלמדתנו\n" +
                "ועל בריתך\n" +
                "שחתמת בבשרנו\n" +
                "ועל חיים חן וחסד\n" +
                "שחוננתנו\n" +
                "ועל אכילת מזון\n" +
                "שאתה זן ומפרנס\n" +
                "אותנו תמיד";
        } else {
            // Ashkenaz and Sefard: covenant mention before Torah
            return
                "ועל שהוצאתנו\n" +
                "ה׳ אלהינו\n" +
                "מארץ מצרים\n" +
                "ופדיתנו מבית עבדים\n\n" +
                "ועל בריתך\n" +
                "שחתמת בבשרנו\n" +
                "ועל תורתך שלמדתנו\n" +
                "ועל חקיך שהודעתנו\n" +
                "ועל חיים חן וחסד\n" +
                "שחוננתנו\n" +
                "ועל אכילת מזון";
        }
    }

    private static function getBirchatHaaretzClosing(nusach as Number) as String {
        var closing =
            "ועל הכל ה׳ אלהינו\n" +
            "אנחנו מודים לך\n" +
            "ומברכים אותך\n" +
            "יתברך שמך\n" +
            "בפי כל חי תמיד\n" +
            "לעולם ועד\n\n";

        if (nusach == NUSACH_ASHKENAZ) {
            closing += "ככתוב ואכלת ושבעת\n" +
                       "וברכת את ה׳ אלהיך\n" +
                       "על הארץ הטבה\n" +
                       "אשר נתן לך\n\n" +
                       "ברוך אתה ה׳\n" +
                       "על הארץ ועל המזון";
        } else if (nusach == NUSACH_SEFARD) {
            closing += "ככתוב ואכלת ושבעת\n" +
                       "וברכת את ה׳ אלהיך\n" +
                       "על הארץ הטבה\n" +
                       "אשר נתן לך\n\n" +
                       "ברוך אתה ה׳\n" +
                       "על הארץ ועל המזון";
        } else {
            // Edut HaMizrach — slightly different verse citation
            closing += "ככתוב ואכלת ושבעת\n" +
                       "וברכת את ה׳ אלהיך\n" +
                       "על הארץ הטבה\n" +
                       "אשר נתן לך\n\n" +
                       "ברוך אתה ה׳\n" +
                       "על הארץ ועל המזון";
        }
        return closing;
    }

    // ─────────────────────────────────────────────────────────────────────────
    // Third Bracha — Boneh Yerushalayim
    // ─────────────────────────────────────────────────────────────────────────

    private static function getBonehOpening(nusach as Number) as String {
        return
            "רחם נא ה׳ אלהינו\n" +
            "על ישראל עמך\n" +
            "ועל ירושלים עירך\n" +
            "ועל ציון משכן כבודך\n" +
            "ועל מלכות בית דוד\n" +
            "משיחך\n" +
            "ועל הבית הגדול\n" +
            "והקדוש\n" +
            "שנקרא שמך עליו";
    }

    private static function getBonehMiddle(nusach as Number) as String {
        if (nusach == NUSACH_MIZRACH) {
            return
                "אלהינו אבינו\n" +
                "רענו זוננו\n" +
                "פרנסנו וכלכלנו\n" +
                "והרויחנו\n" +
                "והרוח לנו ה׳ אלהינו\n" +
                "מהרה מכל צרותינו\n\n" +
                "ונא אל תצריכנו\n" +
                "ה׳ אלהינו\n" +
                "לא לידי מתנת בשר ודם\n" +
                "ולא לידי הלואתם\n" +
                "כי אם לידך\n" +
                "המלאה הפתוחה\n" +
                "הקדושה והרחבה";
        } else {
            // Ashkenaz and Sefard share this formulation
            return
                "אלהינו אבינו\n" +
                "רענו זוננו\n" +
                "פרנסנו וכלכלנו\n" +
                "והרויחנו\n" +
                "והרוח לנו ה׳ אלהינו\n" +
                "מהרה מכל צרותינו\n\n" +
                "ונא אל תצריכנו\n" +
                "ה׳ אלהינו\n" +
                "לא לידי מתנת\n" +
                "בשר ודם\n" +
                "ולא לידי הלואתם\n" +
                "כי אם לידך\n" +
                "המלאה הפתוחה\n" +
                "הקדושה והרחבה";
        }
    }

    private static function getBonehClosing(nusach as Number) as String {
        var s =
            "שלא נבוש ולא נכלם\n" +
            "לעולם ועד\n\n";

        // Shabbat insert — Retzeh (said every Shabbat)
        s +=
            "רצה והחליצנו\n" +
            "ה׳ אלהינו\n" +
            "במצותיך\n" +
            "ובמצות יום\n" +
            "השביעי\n" +
            "השבת הגדול\n" +
            "והקדוש הזה\n\n";

        s +=
            "ובנה ירושלים\n" +
            "עיר הקדש\n" +
            "במהרה בימינו\n\n" +
            "ברוך אתה ה׳\n";

        if (nusach == NUSACH_ASHKENAZ) {
            s += "בונה ברחמיו ירושלים\n" +
                 "אמן";
        } else if (nusach == NUSACH_SEFARD) {
            s += "בונה ברחמיו ירושלים\n" +
                 "אמן";
        } else {
            // Edut HaMizrach
            s += "בונה ירושלים\n" +
                 "אמן";
        }
        return s;
    }

    // ─────────────────────────────────────────────────────────────────────────
    // Harachaman prayers
    // ─────────────────────────────────────────────────────────────────────────

    private static function getHarachaman1(nusach as Number) as String {
        return
            "הרחמן הוא ימלך עלינו\n" +
            "לעולם ועד\n\n" +
            "הרחמן הוא יתברך\n" +
            "בשמים ובארץ\n\n" +
            "הרחמן הוא ישתבח\n" +
            "לדור דורים\n" +
            "ויתפאר בנו לעד\n" +
            "ולנצח נצחים\n" +
            "ויתהדר בנו לעד\n" +
            "ולעולמי עולמים";
    }

    private static function getHarachaman2(nusach as Number) as String {
        var s =
            "הרחמן הוא יפרנסנו\n" +
            "בכבוד\n\n" +
            "הרחמן הוא ישבר\n" +
            "עלנו מעל צוארנו\n" +
            "והוא יוליכנו\n" +
            "קוממיות לארצנו\n\n" +
            "הרחמן הוא ישלח לנו\n" +
            "ברכה מרבה\n" +
            "בבית הזה\n" +
            "ועל שלחן זה\n" +
            "שאכלנו עליו";

        if (nusach == NUSACH_SEFARD) {
            // Nusach Sefard adds mention of Eliyahu HaNavi
            s += "\n\n" +
                 "הרחמן הוא ישלח לנו\n" +
                 "את אליהו הנביא\n" +
                 "זכור לטוב\n" +
                 "ויבשר לנו\n" +
                 "בשורות טובות\n" +
                 "ישועות ונחמות";
        }
        return s;
    }

    private static function getHarachaman3(nusach as Number) as String {
        var s =
            "הרחמן הוא יברך\n" +
            "את בעל הבית הזה\n" +
            "ואת בעלת הבית הזה\n\n" +
            "הרחמן הוא יברך אותי\n" +
            "ואת אשתי\n" +
            "ואת זרעי\n" +
            "ואת כל אשר לי\n\n" +
            "הרחמן הוא יברך\n" +
            "את מדינת ישראל\n" +
            "ראשית צמיחת גאלתנו";

        if (nusach == NUSACH_MIZRACH) {
            // Edut HaMizrach traditionally adds this blessing
            s += "\n\n" +
                 "הרחמן הוא ישלח ברכה\n" +
                 "והצלחה בכל מעשה ידינו";
        }
        return s;
    }

    // ─────────────────────────────────────────────────────────────────────────
    // Closing verses
    // ─────────────────────────────────────────────────────────────────────────

    private static function getClosing(nusach as Number) as String {
        var s =
            "עשה שלום במרומיו\n" +
            "הוא יעשה שלום עלינו\n" +
            "ועל כל ישראל\n" +
            "ואמרו אמן\n\n" +
            "יראו את ה׳ קדשיו\n" +
            "כי אין מחסור ליראיו\n\n" +
            "כפירים רשו ורעבו\n" +
            "ודרשי ה׳ לא יחסרו\n" +
            "כל טוב\n\n" +
            "הודו לה׳ כי טוב\n" +
            "כי לעולם חסדו\n\n" +
            "פותח את ידך\n" +
            "ומשביע לכל חי רצון\n\n" +
            "ברוך הגבר אשר יבטח\n" +
            "בה׳\n" +
            "והיה ה׳ מבטחו";

        if (nusach == NUSACH_ASHKENAZ || nusach == NUSACH_SEFARD) {
            s += "\n\n" +
                 "נער הייתי גם זקנתי\n" +
                 "ולא ראיתי צדיק נעזב\n" +
                 "וזרעו מבקש לחם";
        }

        s += "\n\n" +
             "ה׳ עז לעמו יתן\n" +
             "ה׳ יברך את עמו בשלום";

        return s;
    }
}
