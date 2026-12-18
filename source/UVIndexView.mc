import Toybox.Communications;
import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Position;
import Toybox.WatchUi;

class UVIndexView extends WatchUi.View {

    private var _status = "Getting GPS...";
    private var _uvText = "--";
    private var _riskText = "";
    private var _lastUpdated = "";

    function initialize() {
        View.initialize();
    }

    function onShow() {
        _status = "Getting GPS...";
        WatchUi.requestUpdate();
        Position.enableLocationEvents(Position.LOCATION_ONE_SHOT, method(:onPosition));
    }

    function onPosition(info as Position.Info) as Void {
        if (info == null || info.position == null) {
            _status = "GPS unavailable";
            WatchUi.requestUpdate();
            return;
        }

        // Position.Location.toDegrees() returns Double coordinates.
        var coords = info.position.toDegrees();
        var latitude = coords[0];
        var longitude = coords[1];

        _status = "Loading UV...";
        WatchUi.requestUpdate();
        requestUv(latitude, longitude);
    }

    private function requestUv(latitude as Lang.Numeric, longitude as Lang.Numeric) as Void {
        var url = "https://api.open-meteo.com/v1/forecast?latitude="
            + latitude.format("%.4f")
            + "&longitude=" + longitude.format("%.4f")
            + "&current=uv_index&timezone=auto";

        var options = {
            :method => Communications.HTTP_REQUEST_METHOD_GET,
            :responseType => Communications.HTTP_RESPONSE_CONTENT_TYPE_JSON
        };

        Communications.makeWebRequest(url, null, options, method(:onUvResponse));
    }

    function onUvResponse(responseCode as Number, data as Dictionary?) as Void {
        if (responseCode != 200 || data == null || !data.hasKey("current")) {
            _status = "Network error";
            WatchUi.requestUpdate();
            return;
        }

        var current = data["current"] as Dictionary;
        if (!current.hasKey("uv_index") || current["uv_index"] == null) {
            _status = "UV unavailable";
            WatchUi.requestUpdate();
            return;
        }

        // JSON decimal values are floating-point values, not integer Number values.
        var uv = current["uv_index"] as Lang.Numeric;
        _uvText = uv.format("%.1f");
        _riskText = riskCategory(uv);

        _lastUpdated = "";
        if (current.hasKey("time") && current["time"] != null) {
            var timeText = current["time"].toString();
            // Open-Meteo returns local ISO time; show just HH:mm to fit the watch.
            if (timeText.length() >= 16) {
                _lastUpdated = "Updated " + timeText.substring(11, 16);
            }
        }

        _status = "Current UV index";
        WatchUi.requestUpdate();
    }

    private function riskCategory(uv as Lang.Numeric) as String {
        if (uv < 3) {
            return "LOW";
        } else if (uv < 6) {
            return "MODERATE";
        } else if (uv < 8) {
            return "HIGH";
        } else if (uv < 11) {
            return "VERY HIGH";
        }
        return "EXTREME";
    }

    function onUpdate(dc as Graphics.Dc) as Void {
        var width = dc.getWidth();
        var height = dc.getHeight();
        var centerX = width / 2;
        var centerY = height / 2;

        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_BLACK);
        dc.clear();

        dc.drawText(centerX, centerY - 75, Graphics.FONT_MEDIUM,
            "UV INDEX", Graphics.TEXT_JUSTIFY_CENTER);
        dc.drawText(centerX, centerY - 30, Graphics.FONT_NUMBER_HOT,
            _uvText, Graphics.TEXT_JUSTIFY_CENTER);

        if (_riskText != "") {
            dc.drawText(centerX, centerY + 35, Graphics.FONT_MEDIUM,
                _riskText, Graphics.TEXT_JUSTIFY_CENTER);
        }

        dc.drawText(centerX, centerY + 75, Graphics.FONT_SMALL,
            _status, Graphics.TEXT_JUSTIFY_CENTER);

        if (_lastUpdated != "") {
            dc.drawText(centerX, centerY + 98, Graphics.FONT_XTINY,
                _lastUpdated, Graphics.TEXT_JUSTIFY_CENTER);
        }
    }
}
