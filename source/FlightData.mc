// FlightData.mc
// Data model representing a single aircraft/flight observed overhead.
// Fields are designed to match a real ADS-B / flight-tracking API response
// so that swapping mock data for a live provider requires minimal changes.

import Toybox.Lang;

class FlightData {

    // ICAO 24-bit address or callsign used as a unique identifier
    var callsign   as String;

    // Origin and destination airport IATA codes (e.g. "JFK", "LHR")
    var origin     as String;
    var destination as String;

    // Current altitude in feet (pressure altitude)
    var altitude   as Number;

    // Ground speed in knots
    var speed      as Number;

    // Vertical speed in feet per minute (positive = climbing)
    var verticalSpeed as Number;

    // True track / heading in degrees (0–359)
    var heading    as Number;

    // Airline ICAO code or name (e.g. "BAW", "British Airways")
    var airline    as String;

    // Aircraft ICAO type designator (e.g. "B738", "A320")
    var planeType  as String;

    function initialize(
        callsign    as String,
        origin      as String,
        destination as String,
        altitude    as Number,
        speed       as Number,
        verticalSpeed as Number,
        heading     as Number,
        airline     as String,
        planeType   as String
    ) {
        self.callsign      = callsign;
        self.origin        = origin;
        self.destination   = destination;
        self.altitude      = altitude;
        self.speed         = speed;
        self.verticalSpeed = verticalSpeed;
        self.heading       = heading;
        self.airline       = airline;
        self.planeType     = planeType;
    }

    // Returns a short summary string suitable for a list entry.
    function toShortString() as String {
        return callsign + " " + origin + "→" + destination;
    }
}
