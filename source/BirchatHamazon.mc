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
            "שִׁיר הַמַּעֲלוֹת\n" +
            "בְּשׁוּב ה׳ אֶת שִׁיבַת צִיּוֹן\n" +
            "הָיִינוּ כְּחֹלְמִים\n\n" +
            "אָז יִמָּלֵא שְׂחוֹק פִּינוּ\n" +
            "וּלְשׁוֹנֵנוּ רִנָּה\n" +
            "אָז יֹאמְרוּ בַגּוֹיִם\n" +
            "הִגְדִּיל ה׳ לַעֲשׂוֹת עִם אֵלֶּה"
        );
        pages.add(
            "הִגְדִּיל ה׳ לַעֲשׂוֹת עִמָּנוּ\n" +
            "הָיִינוּ שְׂמֵחִים\n\n" +
            "שׁוּבָה ה׳ אֶת שְׁבִיתֵנוּ\n" +
            "כַּאֲפִיקִים בַּנֶּגֶב\n\n" +
            "הַזֹּרְעִים בְּדִמְעָה\n" +
            "בְּרִנָּה יִקְצֹרוּ"
        );
        pages.add(
            "הָלוֹךְ יֵלֵךְ וּבָכֹה\n" +
            "נֹשֵׂא מֶשֶׁךְ הַזָּרַע\n" +
            "בֹּא יָבוֹא בְרִנָּה\n" +
            "נֹשֵׂא אֲלֻמֹּתָיו"
        );

        // ── 1. Zimmun (leader's call — said when 3+ adults present) ──────────
        pages.add(getZimmun(nusach));
        pages.add(
            "בָּרוּךְ שֶׁאָכַלְנוּ מִשֶּׁלּוֹ\n" +
            "וּבְטוּבוֹ חָיִינוּ\n\n" +
            "בָּרוּךְ הוּא וּבָרוּךְ שְׁמוֹ"
        );

        // ── 2. First Bracha — Birkat HaZon (same across all nuschaos) ─────────
        pages.add(
            "בָּרוּךְ אַתָּה ה׳\n" +
            "אֱלֹהֵינוּ מֶלֶךְ הָעוֹלָם\n" +
            "הַזָּן אֶת הָעוֹלָם כֻּלּוֹ\n" +
            "בְּטוּבוֹ בְּחֵן בְּחֶסֶד\n" +
            "וּבְרַחֲמִים"
        );
        pages.add(
            "הוּא נוֹתֵן לֶחֶם\n" +
            "לְכָל בָּשָׂר\n" +
            "כִּי לְעוֹלָם חַסְדּוֹ\n\n" +
            "וּבְטוּבוֹ הַגָּדוֹל\n" +
            "תָּמִיד לֹא חָסַר לָנוּ\n" +
            "וְאַל יֶחְסַר לָנוּ מָזוֹן\n" +
            "לְעוֹלָם וָעֶד"
        );
        pages.add(
            "בַּעֲבוּר שְׁמוֹ הַגָּדוֹל\n" +
            "כִּי הוּא אֵל זָן וּמְפַרְנֵס\n" +
            "לַכֹּל וּמֵטִיב לַכֹּל\n" +
            "וּמֵכִין מָזוֹן\n" +
            "לְכָל בְּרִיּוֹתָיו אֲשֶׁר בָּרָא\n\n" +
            "בָּרוּךְ אַתָּה ה׳\n" +
            "הַזָּן אֶת הַכֹּל"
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
            "בָּרוּךְ אַתָּה ה׳\n" +
            "אֱלֹהֵינוּ מֶלֶךְ הָעוֹלָם\n" +
            "הָאֵל אָבִינוּ מַלְכֵּנוּ\n" +
            "אַדִּירֵנוּ בּוֹרְאֵנוּ\n" +
            "גֹּאֲלֵנוּ יוֹצְרֵנוּ\n" +
            "קְדוֹשֵׁנוּ קְדוֹשׁ יַעֲקֹב"
        );
        pages.add(
            "רוֹעֵנוּ רוֹעֵה יִשְׂרָאֵל\n" +
            "הַמֶּלֶךְ הַטּוֹב\n" +
            "וְהַמֵּטִיב לַכֹּל\n" +
            "שֶׁבְּכָל יוֹם וָיוֹם\n" +
            "הוּא הֵטִיב הוּא מֵטִיב\n" +
            "הוּא יֵיטִיב לָנוּ"
        );
        pages.add(
            "הוּא גְמָלָנוּ הוּא גוֹמְלֵנוּ\n" +
            "הוּא יִגְמְלֵנוּ לָעַד\n" +
            "לְחֵן וּלְחֶסֶד\n" +
            "וּלְרַחֲמִים וּלְרֶוַח\n" +
            "הַצָּלָה וְהַצְלָחָה\n" +
            "בְּרָכָה וִישׁוּעָה\n" +
            "נֶחָמָה פַּרְנָסָה וְכַלְכָּלָה\n" +
            "וְרַחֲמִים וְחַיִּים וְשָׁלוֹם\n" +
            "וְכָל טוֹב"
        );
        pages.add(
            "וּמִכָּל טוּב לְעוֹלָם\n" +
            "אַל יְחַסְּרֵנוּ\n\n" +
            "בָּרוּךְ אַתָּה ה׳\n" +
            "הַטּוֹב וְהַמֵּטִיב"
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
    //   Ashkenaz / Sefard — "בִּרְשׁוּת מָרָנָן וְרַבָּנָן וְרַבּוֹתַי"
    //                        (with permission of our masters and teachers)
    //   Edut HaMizrach    — "בִּרְשׁוּת הַמָּקוֹם וּבִרְשׁוּת הַתּוֹרָה
    //                        וּבִרְשׁוּת הַמְּסֻבִּין"
    //                        (with permission of the Omnipresent, the Torah,
    //                         and those seated here)

    private static function getZimmun(nusach as Number) as String {
        var opening =
            "זִמּוּן\n\n" +
            "רַבּוֹתַי נְבָרֵךְ\n\n" +
            "יְהִי שֵׁם ה׳ מְבֹרָךְ\n" +
            "מֵעַתָּה וְעַד עוֹלָם\n\n";

        if (nusach == NUSACH_MIZRACH) {
            return opening +
                "בִּרְשׁוּת הַמָּקוֹם\n" +
                "וּבִרְשׁוּת הַתּוֹרָה\n" +
                "וּבִרְשׁוּת הַמְּסֻבִּין\n" +
                "נְבָרֵךְ שֶׁאָכַלְנוּ מִשֶּׁלּוֹ";
        } else {
            // Ashkenaz and Sefard
            return opening +
                "בִּרְשׁוּת מָרָנָן\n" +
                "וְרַבָּנָן וְרַבּוֹתַי\n" +
                "נְבָרֵךְ שֶׁאָכַלְנוּ מִשֶּׁלּוֹ";
        }
    }

    // ─────────────────────────────────────────────────────────────────────────
    // Second Bracha sections
    // ─────────────────────────────────────────────────────────────────────────

    private static function getBirchatHaaretzOpening(nusach as Number) as String {
        // Ashkenaz and Sefard include "ועל בריתך שחתמת בבשרנו"
        // Edut HaMizrach places the covenant mention after "ועל תורתך"
        var common =
            "נוֹדֶה לְּךָ ה׳ אֱלֹהֵינוּ\n" +
            "עַל שֶׁהִנְחַלְתָּ\n" +
            "לַאֲבוֹתֵינוּ\n" +
            "אֶרֶץ חֶמְדָּה טוֹבָה\n" +
            "וּרְחָבָה";
        return common;
    }

    private static function getBirchatHaaretzMiddle(nusach as Number) as String {
        if (nusach == NUSACH_MIZRACH) {
            // Edut HaMizrach: covenant mention after Torah
            return
                "וְעַל שֶׁהוֹצֵאתָנוּ\n" +
                "ה׳ אֱלֹהֵינוּ\n" +
                "מֵאֶרֶץ מִצְרַיִם\n" +
                "וּפְדִיתָנוּ מִבֵּית עֲבָדִים\n\n" +
                "וְעַל תּוֹרָתְךָ שֶׁלִּמַּדְתָּנוּ\n" +
                "וְעַל בְּרִיתְךָ\n" +
                "שֶׁחָתַמְתָּ בִּבְשָׂרֵנוּ\n" +
                "וְעַל חַיִּים חֵן וָחֶסֶד\n" +
                "שֶׁחוֹנַנְתָּנוּ\n" +
                "וְעַל אֲכִילַת מָזוֹן\n" +
                "שָׁאַתָּה זָן וּמְפַרְנֵס\n" +
                "אוֹתָנוּ תָּמִיד";
        } else {
            // Ashkenaz and Sefard: covenant mention before Torah
            return
                "וְעַל שֶׁהוֹצֵאתָנוּ\n" +
                "ה׳ אֱלֹהֵינוּ\n" +
                "מֵאֶרֶץ מִצְרַיִם\n" +
                "וּפְדִיתָנוּ מִבֵּית עֲבָדִים\n\n" +
                "וְעַל בְּרִיתְךָ\n" +
                "שֶׁחָתַמְתָּ בִּבְשָׂרֵנוּ\n" +
                "וְעַל תּוֹרָתְךָ שֶׁלִּמַּדְתָּנוּ\n" +
                "וְעַל חֻקֶּיךָ שֶׁהוֹדַעְתָּנוּ\n" +
                "וְעַל חַיִּים חֵן וָחֶסֶד\n" +
                "שֶׁחוֹנַנְתָּנוּ\n" +
                "וְעַל אֲכִילַת מָזוֹן";
        }
    }

    private static function getBirchatHaaretzClosing(nusach as Number) as String {
        var closing =
            "וְעַל הַכֹּל ה׳ אֱלֹהֵינוּ\n" +
            "אֲנַחְנוּ מוֹדִים לָךְ\n" +
            "וּמְבָרְכִים אוֹתָךְ\n" +
            "יִתְבָּרַךְ שִׁמְךָ\n" +
            "בְּפִי כָּל חַי תָּמִיד\n" +
            "לְעוֹלָם וָעֶד\n\n";

        if (nusach == NUSACH_ASHKENAZ) {
            closing += "כַּכָּתוּב וְאָכַלְתָּ וְשָׂבָעְתָּ\n" +
                       "וּבֵרַכְתָּ אֶת ה׳ אֱלֹהֶיךָ\n" +
                       "עַל הָאָרֶץ הַטֹּבָה\n" +
                       "אֲשֶׁר נָתַן לָךְ\n\n" +
                       "בָּרוּךְ אַתָּה ה׳\n" +
                       "עַל הָאָרֶץ וְעַל הַמָּזוֹן";
        } else if (nusach == NUSACH_SEFARD) {
            closing += "כַּכָּתוּב וְאָכַלְתָּ וְשָׂבָעְתָּ\n" +
                       "וּבֵרַכְתָּ אֶת ה׳ אֱלֹהֶיךָ\n" +
                       "עַל הָאָרֶץ הַטֹּבָה\n" +
                       "אֲשֶׁר נָתַן לָךְ\n\n" +
                       "בָּרוּךְ אַתָּה ה׳\n" +
                       "עַל הָאָרֶץ וְעַל הַמָּזוֹן";
        } else {
            // Edut HaMizrach — slightly different verse citation
            closing += "כַּכָּתוּב וְאָכַלְתָּ וְשָׂבָעְתָּ\n" +
                       "וּבֵרַכְתָּ אֶת ה׳ אֱלֹהֶיךָ\n" +
                       "עַל הָאָרֶץ הַטֹּבָה\n" +
                       "אֲשֶׁר נָתַן לָךְ\n\n" +
                       "בָּרוּךְ אַתָּה ה׳\n" +
                       "עַל הָאָרֶץ וְעַל הַמָּזוֹן";
        }
        return closing;
    }

    // ─────────────────────────────────────────────────────────────────────────
    // Third Bracha — Boneh Yerushalayim
    // ─────────────────────────────────────────────────────────────────────────

    private static function getBonehOpening(nusach as Number) as String {
        return
            "רַחֵם נָא ה׳ אֱלֹהֵינוּ\n" +
            "עַל יִשְׂרָאֵל עַמֶּךָ\n" +
            "וְעַל יְרוּשָׁלַיִם עִירֶךָ\n" +
            "וְעַל צִיּוֹן מִשְׁכַּן כְּבוֹדֶךָ\n" +
            "וְעַל מַלְכוּת בֵּית דָּוִד\n" +
            "מְשִׁיחֶךָ\n" +
            "וְעַל הַבַּיִת הַגָּדוֹל\n" +
            "וְהַקָּדוֹשׁ\n" +
            "שֶׁנִּקְרָא שִׁמְךָ עָלָיו";
    }

    private static function getBonehMiddle(nusach as Number) as String {
        if (nusach == NUSACH_MIZRACH) {
            return
                "אֱלֹהֵינוּ אָבִינוּ\n" +
                "רְעֵנוּ זוּנֵנוּ\n" +
                "פַּרְנְסֵנוּ וְכַלְכְּלֵנוּ\n" +
                "וְהַרְוִיחֵנוּ\n" +
                "וְהַרְוַח לָנוּ ה׳ אֱלֹהֵינוּ\n" +
                "מְהֵרָה מִכָּל צָרוֹתֵינוּ\n\n" +
                "וְנָא אַל תַּצְרִיכֵנוּ\n" +
                "ה׳ אֱלֹהֵינוּ\n" +
                "לֹא לִידֵי מַתְּנַת בָּשָׂר וָדָם\n" +
                "וְלֹא לִידֵי הַלְוָאָתָם\n" +
                "כִּי אִם לְיָדְךָ\n" +
                "הַמְּלֵאָה הַפְּתוּחָה\n" +
                "הַקְּדוֹשָׁה וְהָרְחָבָה";
        } else {
            // Ashkenaz and Sefard share this formulation
            return
                "אֱלֹהֵינוּ אָבִינוּ\n" +
                "רְעֵנוּ זוּנֵנוּ\n" +
                "פַּרְנְסֵנוּ וְכַלְכְּלֵנוּ\n" +
                "וְהַרְוִיחֵנוּ\n" +
                "וְהַרְוַח לָנוּ ה׳ אֱלֹהֵינוּ\n" +
                "מְהֵרָה מִכָּל צָרוֹתֵינוּ\n\n" +
                "וְנָא אַל תַּצְרִיכֵנוּ\n" +
                "ה׳ אֱלֹהֵינוּ\n" +
                "לֹא לִידֵי מַתְּנַת\n" +
                "בָּשָׂר וָדָם\n" +
                "וְלֹא לִידֵי הַלְוָאָתָם\n" +
                "כִּי אִם לְיָדְךָ\n" +
                "הַמְּלֵאָה הַפְּתוּחָה\n" +
                "הַקְּדוֹשָׁה וְהָרְחָבָה";
        }
    }

    private static function getBonehClosing(nusach as Number) as String {
        var s =
            "שֶׁלֹּא נֵבוֹשׁ וְלֹא נִכָּלֵם\n" +
            "לְעוֹלָם וָעֶד\n\n";

        // Shabbat insert — Retzeh (said every Shabbat)
        s +=
            "רְצֵה וְהַחֲלִיצֵנוּ\n" +
            "ה׳ אֱלֹהֵינוּ\n" +
            "בְּמִצְוֹתֶיךָ\n" +
            "וּבְמִצְוַת יוֹם\n" +
            "הַשְּׁבִיעִי\n" +
            "הַשַּׁבָּת הַגָּדוֹל\n" +
            "וְהַקָּדוֹשׁ הַזֶּה\n\n";

        s +=
            "וּבְנֵה יְרוּשָׁלַיִם\n" +
            "עִיר הַקֹּדֶשׁ\n" +
            "בִּמְהֵרָה בְיָמֵינוּ\n\n" +
            "בָּרוּךְ אַתָּה ה׳\n";

        if (nusach == NUSACH_ASHKENAZ) {
            s += "בּוֹנֵה בְרַחֲמָיו יְרוּשָׁלָיִם\n" +
                 "אָמֵן";
        } else if (nusach == NUSACH_SEFARD) {
            s += "בּוֹנֵה בְרַחֲמָיו יְרוּשָׁלַיִם\n" +
                 "אָמֵן";
        } else {
            // Edut HaMizrach
            s += "בּוֹנֵה יְרוּשָׁלַיִם\n" +
                 "אָמֵן";
        }
        return s;
    }

    // ─────────────────────────────────────────────────────────────────────────
    // Harachaman prayers
    // ─────────────────────────────────────────────────────────────────────────

    private static function getHarachaman1(nusach as Number) as String {
        return
            "הָרַחֲמָן הוּא יִמְלֹךְ עָלֵינוּ\n" +
            "לְעוֹלָם וָעֶד\n\n" +
            "הָרַחֲמָן הוּא יִתְבָּרַךְ\n" +
            "בַּשָּׁמַיִם וּבָאָרֶץ\n\n" +
            "הָרַחֲמָן הוּא יִשְׁתַּבַּח\n" +
            "לְדוֹר דּוֹרִים\n" +
            "וְיִתְפָּאַר בָּנוּ לָעַד\n" +
            "וּלְנֵצַח נְצָחִים\n" +
            "וְיִתְהַדַּר בָּנוּ לָעַד\n" +
            "וּלְעוֹלְמֵי עוֹלָמִים";
    }

    private static function getHarachaman2(nusach as Number) as String {
        var s =
            "הָרַחֲמָן הוּא יְפַרְנְסֵנוּ\n" +
            "בְּכָבוֹד\n\n" +
            "הָרַחֲמָן הוּא יִשְׁבֹּר\n" +
            "עֻלֵּנוּ מֵעַל צַוָּארֵנוּ\n" +
            "וְהוּא יוֹלִיכֵנוּ\n" +
            "קוֹמְמִיּוּת לְאַרְצֵנוּ\n\n" +
            "הָרַחֲמָן הוּא יִשְׁלַח לָנוּ\n" +
            "בְּרָכָה מְרֻבָּה\n" +
            "בַּבַּיִת הַזֶּה\n" +
            "וְעַל שֻׁלְחָן זֶה\n" +
            "שֶׁאָכַלְנוּ עָלָיו";

        if (nusach == NUSACH_SEFARD) {
            // Nusach Sefard adds mention of Eliyahu HaNavi
            s += "\n\n" +
                 "הָרַחֲמָן הוּא יִשְׁלַח לָנוּ\n" +
                 "אֶת אֵלִיָּהוּ הַנָּבִיא\n" +
                 "זָכוּר לַטּוֹב\n" +
                 "וִיבַשֶּׂר לָנוּ\n" +
                 "בְּשׂוֹרוֹת טוֹבוֹת\n" +
                 "יְשׁוּעוֹת וְנֶחָמוֹת";
        }
        return s;
    }

    private static function getHarachaman3(nusach as Number) as String {
        var s =
            "הָרַחֲמָן הוּא יְבָרֵךְ\n" +
            "אֶת בַּעַל הַבַּיִת הַזֶּה\n" +
            "וְאֶת בַּעֲלַת הַבַּיִת הַזֶּה\n\n" +
            "הָרַחֲמָן הוּא יְבָרֵךְ אוֹתִי\n" +
            "וְאֶת אִשְׁתִּי\n" +
            "וְאֶת זַרְעִי\n" +
            "וְאֶת כָּל אֲשֶׁר לִי\n\n" +
            "הָרַחֲמָן הוּא יְבָרֵךְ\n" +
            "אֶת מְדִינַת יִשְׂרָאֵל\n" +
            "רֵאשִׁית צְמִיחַת גְּאֻלָּתֵנוּ";

        if (nusach == NUSACH_MIZRACH) {
            // Edut HaMizrach traditionally adds this blessing
            s += "\n\n" +
                 "הָרַחֲמָן הוּא יִשְׁלַח בְּרָכָה\n" +
                 "וְהַצְלָחָה בְּכָל מַעֲשֵׂה יָדֵינוּ";
        }
        return s;
    }

    // ─────────────────────────────────────────────────────────────────────────
    // Closing verses
    // ─────────────────────────────────────────────────────────────────────────

    private static function getClosing(nusach as Number) as String {
        var s =
            "עֹשֶׂה שָׁלוֹם בִּמְרוֹמָיו\n" +
            "הוּא יַעֲשֶׂה שָׁלוֹם עָלֵינוּ\n" +
            "וְעַל כָּל יִשְׂרָאֵל\n" +
            "וְאִמְרוּ אָמֵן\n\n" +
            "יְראוּ אֶת ה׳ קְדֹשָׁיו\n" +
            "כִּי אֵין מַחְסוֹר לִירֵאָיו\n\n" +
            "כְּפִירִים רָשׁוּ וְרָעֵבוּ\n" +
            "וְדֹרְשֵׁי ה׳ לֹא יַחְסְרוּ\n" +
            "כָל טוֹב\n\n" +
            "הוֹדוּ לַה׳ כִּי טוֹב\n" +
            "כִּי לְעוֹלָם חַסְדּוֹ\n\n" +
            "פּוֹתֵחַ אֶת יָדֶךָ\n" +
            "וּמַשְׂבִּיעַ לְכָל חַי רָצוֹן\n\n" +
            "בָּרוּךְ הַגֶּבֶר אֲשֶׁר יִבְטַח\n" +
            "בַּה׳\n" +
            "וְהָיָה ה׳ מִבְטַחוֹ";

        if (nusach == NUSACH_ASHKENAZ || nusach == NUSACH_SEFARD) {
            s += "\n\n" +
                 "נַעַר הָיִיתִי גַּם זָקַנְתִּי\n" +
                 "וְלֹא רָאִיתִי צַדִּיק נֶעֱזָב\n" +
                 "וְזַרְעוֹ מְבַקֶּשׁ לָחֶם";
        }

        s += "\n\n" +
             "ה׳ עֹז לְעַמּוֹ יִתֵּן\n" +
             "ה׳ יְבָרֵךְ אֶת עַמּוֹ בַשָּׁלוֹם";

        return s;
    }
}
