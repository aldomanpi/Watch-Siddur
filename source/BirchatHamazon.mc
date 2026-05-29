import Toybox.Lang;
import Toybox.WatchUi;

// Birchas HaMazon — Grace After Meals.
//
// The text is NOT stored in code.  It lives in on-demand JSON resources
// (resources/jsonData/birchas_hamazon_<nusach>.json), one record per nusach, so
// only the nusach being viewed is loaded into memory, and it is freed when the
// viewer closes.  This keeps peak RAM bounded as more tefillos are added.
//
// The human-editable source is tools/prayer-src/birchas_hamazon.mc; regenerate
// the JSON with:
//   python3 tools/gen_prayer_json.py \
//       tools/prayer-src/birchas_hamazon.mc BirchatHamazon \
//       resources/jsonData/birchas_hamazon.json
//
// Pages use Private Use Area (U+E000+) code points; a "|" prefix marks a section
// header.  See lib/garmin-hebrew-library for the rendering details.
class BirchatHamazon {

    static function getPages(nusach as Number) as Array<String> {
        var id = Rez.JsonData.birchasHamazonAshkenaz;
        if (nusach == NUSACH_SEFARD) {
            id = Rez.JsonData.birchasHamazonSefard;
        } else if (nusach == NUSACH_MIZRACH) {
            id = Rez.JsonData.birchasHamazonMizrach;
        }
        return WatchUi.loadResource(id) as Array<String>;
    }
}
