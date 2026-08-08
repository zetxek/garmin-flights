// GarminFlightsBackground.mc
// Background service delegate.
// In a future release this service will wake periodically, fetch fresh
// flight data from a live provider, and cache it so the foreground app
// can display up-to-date results immediately on launch.

import Toybox.Application.Storage;
import Toybox.Background;
import Toybox.Lang;
import Toybox.System;

(:background)
class GarminFlightsBackground extends System.ServiceDelegate {

    function initialize() {
        ServiceDelegate.initialize();
    }

    // Called by the system when the background task runs.
    // Currently a no-op placeholder – real implementation will make a
    // Communications.makeWebRequest() call and store results in Storage.
    function onTemporalEvent() as Void {
        // TODO: Replace with live API call when provider is integrated.
        // Example:
        //   var params = { "lat" => lat, "lon" => lon, "fov" => 50 };
        //   Communications.makeWebRequest(API_URL, params, options, method(:onReceive));
        Background.exit(null);
    }
}
