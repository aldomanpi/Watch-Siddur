import Toybox.Lang;
import Toybox.WatchUi;

// Birchas HaMazon — Grace After Meals.
//
// The text is NOT stored in code.  It lives in an on-demand JSON resource
// (resources/jsonData/birchas_hamazon.json) as one page-array per nusach, so it
// is only loaded into memory while the prayer is being viewed and is freed when
// the viewer closes.  This keeps peak RAM bounded as more tefillos are added.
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
        var data = WatchUi.loadResource(Rez.JsonData.birchasHamazon) as Array;
        return data[nusach] as Array<String>;
    }
}
