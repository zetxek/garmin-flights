// FlightsView.mc
// Main watch-face view that lists flights overhead.
// On first draw it triggers data loading (mock or network) and renders
// a paginated list of flights with full detail for the selected item.

import Toybox.Graphics;
import Toybox.Lang;
import Toybox.WatchUi;
import Toybox.Timer;

class FlightsView extends WatchUi.View {

    // All flights returned by the provider
    var _flights     as Array<FlightData> or Null;

    // Index of the flight currently shown in detail
    var _selectedIdx as Number;

    // UI state: :loading | :list | :detail | :error
    var _state       as Symbol;

    // Error message to display when _state == :error
    var _errorMsg    as String;

    // Timer used to simulate an async network request with mock data
    var _loadTimer   as Timer.Timer or Null;

    function initialize() {
        View.initialize();
        _flights     = null;
        _selectedIdx = 0;
        _state       = :loading;
        _errorMsg    = "";
        _loadTimer   = null;
    }

    function onLayout(dc as Dc) as Void {
        // No XML layout; we draw everything manually to keep full control
        // over the limited watch screen real estate.
    }

    function onShow() as Void {
        // Kick off the (mock) data load when the view becomes visible.
        startLoading();
    }

    function onHide() as Void {
        if (_loadTimer != null) {
            (_loadTimer as Timer.Timer).stop();
            _loadTimer = null;
        }
    }

    // Simulate async loading: after a short delay deliver mock data.
    // Replace this method body with a real Communications.makeWebRequest()
    // call when integrating a live provider.
    function startLoading() as Void {
        _state = :loading;
        WatchUi.requestUpdate();

        _loadTimer = new Timer.Timer();
        // 800 ms simulated network latency
        (_loadTimer as Timer.Timer).start(method(:onMockDataReady), 800, false);
    }

    // Called when mock data is "ready" (timer fires).
    function onMockDataReady() as Void {
        _loadTimer = null;
        _flights     = MockFlightProvider.getMockFlights();
        _selectedIdx = 0;
        _state       = (_flights != null && (_flights as Array<FlightData>).size() > 0)
                        ? :list
                        : :noFlights;
        WatchUi.requestUpdate();
    }

    // Public: called by the delegate to advance to the next flight.
    function nextFlight() as Void {
        if (_flights == null) { return; }
        var count = (_flights as Array<FlightData>).size();
        if (count == 0) { return; }
        _selectedIdx = (_selectedIdx + 1) % count;
        _state = :detail;
        WatchUi.requestUpdate();
    }

    // Public: called by the delegate to go back to the previous flight.
    function prevFlight() as Void {
        if (_flights == null) { return; }
        var count = (_flights as Array<FlightData>).size();
        if (count == 0) { return; }
        _selectedIdx = (_selectedIdx - 1 + count) % count;
        _state = :detail;
        WatchUi.requestUpdate();
    }

    // Public: toggle between list overview and single-flight detail.
    function toggleDetail() as Void {
        if (_state == :list || _state == :detail) {
            _state = (_state == :detail) ? :list : :detail;
            WatchUi.requestUpdate();
        }
    }

    // -----------------------------------------------------------------------
    // Drawing
    // -----------------------------------------------------------------------

    function onUpdate(dc as Dc) as Void {
        dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_BLACK);
        dc.clear();

        if (_state == :loading) {
            drawLoading(dc);
        } else if (_state == :noFlights) {
            drawNoFlights(dc);
        } else if (_state == :error) {
            drawError(dc);
        } else if (_state == :detail && _flights != null) {
            drawDetail(dc, (_flights as Array<FlightData>)[_selectedIdx]);
        } else {
            drawList(dc);
        }
    }

    // ---- Loading spinner / text ----
    function drawLoading(dc as Dc) as Void {
        var cx = dc.getWidth()  / 2;
        var cy = dc.getHeight() / 2;
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
        dc.drawText(cx, cy - 10, Graphics.FONT_SMALL,
                    WatchUi.loadResource(Rez.Strings.Loading) as String,
                    Graphics.TEXT_JUSTIFY_CENTER);
    }

    // ---- No flights ----
    function drawNoFlights(dc as Dc) as Void {
        var cx = dc.getWidth()  / 2;
        var cy = dc.getHeight() / 2;
        dc.setColor(Graphics.COLOR_LT_GRAY, Graphics.COLOR_TRANSPARENT);
        dc.drawText(cx, cy - 10, Graphics.FONT_SMALL,
                    WatchUi.loadResource(Rez.Strings.NoFlights) as String,
                    Graphics.TEXT_JUSTIFY_CENTER);
    }

    // ---- Error ----
    function drawError(dc as Dc) as Void {
        var cx = dc.getWidth()  / 2;
        var cy = dc.getHeight() / 2;
        dc.setColor(Graphics.COLOR_RED, Graphics.COLOR_TRANSPARENT);
        dc.drawText(cx, cy - 10, Graphics.FONT_SMALL,
                    WatchUi.loadResource(Rez.Strings.ErrorNetwork) as String,
                    Graphics.TEXT_JUSTIFY_CENTER);
        dc.setColor(Graphics.COLOR_LT_GRAY, Graphics.COLOR_TRANSPARENT);
        dc.drawText(cx, cy + 16, Graphics.FONT_XTINY, _errorMsg,
                    Graphics.TEXT_JUSTIFY_CENTER);
    }

    // ---- Flight list (overview) ----
    function drawList(dc as Dc) as Void {
        if (_flights == null) { return; }
        var flights = _flights as Array<FlightData>;
        var w   = dc.getWidth();
        var h   = dc.getHeight();
        var cx  = w / 2;

        // Header
        dc.setColor(Graphics.COLOR_BLUE, Graphics.COLOR_TRANSPARENT);
        dc.drawText(cx, 4, Graphics.FONT_XTINY,
                    WatchUi.loadResource(Rez.Strings.FlightHeader) as String,
                    Graphics.TEXT_JUSTIFY_CENTER);

        // Draw up to 5 flights; highlight the selected one
        var lineH   = 28;
        var startY  = 28;
        var maxRows = 5;
        var count   = flights.size() < maxRows ? flights.size() : maxRows;

        for (var i = 0; i < count; i++) {
            var flight = flights[i];
            var y      = startY + i * lineH;
            var isSelected = (i == _selectedIdx);

            if (isSelected) {
                dc.setColor(Graphics.COLOR_DK_BLUE, Graphics.COLOR_DK_BLUE);
                dc.fillRectangle(2, y - 2, w - 4, lineH - 2);
            }

            dc.setColor(isSelected ? Graphics.COLOR_WHITE : Graphics.COLOR_LT_GRAY,
                        Graphics.COLOR_TRANSPARENT);
            dc.drawText(6, y, Graphics.FONT_XTINY,
                        flight.callsign + "  " + flight.origin + "→" + flight.destination,
                        Graphics.TEXT_JUSTIFY_LEFT);

            dc.setColor(isSelected ? Graphics.COLOR_YELLOW : Graphics.COLOR_DK_GRAY,
                        Graphics.COLOR_TRANSPARENT);
            dc.drawText(w - 6, y, Graphics.FONT_XTINY,
                        flight.altitude.toString() + "ft",
                        Graphics.TEXT_JUSTIFY_RIGHT);
        }

        // Scroll hint
        if (flights.size() > maxRows) {
            dc.setColor(Graphics.COLOR_DK_GRAY, Graphics.COLOR_TRANSPARENT);
            dc.drawText(cx, h - 18, Graphics.FONT_XTINY,
                        "↕ " + flights.size().toString() + " flights",
                        Graphics.TEXT_JUSTIFY_CENTER);
        }

        // Tap hint
        dc.setColor(Graphics.COLOR_DK_GRAY, Graphics.COLOR_TRANSPARENT);
        dc.drawText(cx, h - 4, Graphics.FONT_XTINY, "tap for detail",
                    Graphics.TEXT_JUSTIFY_CENTER);
    }

    // ---- Single flight detail ----
    function drawDetail(dc as Dc, f as FlightData) as Void {
        var w  = dc.getWidth();
        var cx = w / 2;
        var y  = 4;
        var lh = 22; // line height

        // Callsign / route header
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
        dc.drawText(cx, y, Graphics.FONT_SMALL,
                    f.callsign, Graphics.TEXT_JUSTIFY_CENTER);
        y += lh + 2;

        // Route
        dc.setColor(Graphics.COLOR_BLUE, Graphics.COLOR_TRANSPARENT);
        dc.drawText(cx, y, Graphics.FONT_XTINY,
                    f.origin + " → " + f.destination,
                    Graphics.TEXT_JUSTIFY_CENTER);
        y += lh;

        // Separator
        dc.setColor(Graphics.COLOR_DK_GRAY, Graphics.COLOR_TRANSPARENT);
        dc.drawLine(10, y, w - 10, y);
        y += 6;

        // Data rows
        drawRow(dc, y, "ALT",  f.altitude.toString()      + " ft");   y += lh;
        drawRow(dc, y, "SPD",  f.speed.toString()         + " kts");  y += lh;
        drawRow(dc, y, "VSPD", f.verticalSpeed.toString() + " fpm");  y += lh;
        drawRow(dc, y, "HDG",  f.heading.toString()       + "°");     y += lh;
        drawRow(dc, y, "ARLN", f.airline);                             y += lh;
        drawRow(dc, y, "TYPE", f.planeType);

        // Pagination hint
        if (_flights != null) {
            var total = (_flights as Array<FlightData>).size();
            dc.setColor(Graphics.COLOR_DK_GRAY, Graphics.COLOR_TRANSPARENT);
            dc.drawText(cx, dc.getHeight() - 16, Graphics.FONT_XTINY,
                        (_selectedIdx + 1).toString() + "/" + total.toString(),
                        Graphics.TEXT_JUSTIFY_CENTER);
        }
    }

    // Helper: draw a label+value row
    function drawRow(dc as Dc, y as Number, label as String, value as String) as Void {
        var w = dc.getWidth();
        dc.setColor(Graphics.COLOR_DK_GRAY, Graphics.COLOR_TRANSPARENT);
        dc.drawText(6, y, Graphics.FONT_XTINY, label, Graphics.TEXT_JUSTIFY_LEFT);
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
        dc.drawText(w - 6, y, Graphics.FONT_XTINY, value, Graphics.TEXT_JUSTIFY_RIGHT);
    }
}
