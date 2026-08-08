// MockFlightProvider.mc
// Supplies realistic-looking mock flight data so the app can be fully
// exercised before a live internet provider is integrated.
//
// When integrating a real provider (e.g. FlightRadar24 / OpenSky Network):
//   1. Replace getMockFlights() with an async network request.
//   2. Parse the JSON response into FlightData objects using the same fields.
//   3. Deliver results via the same callback mechanism used in FlightsView.

import Toybox.Lang;

class MockFlightProvider {

    // Returns an array of FlightData objects simulating aircraft overhead.
    // Data reflects a busy airspace with a mix of short-haul and long-haul
    // flights to give the UI a realistic appearance.
    static function getMockFlights() as Array<FlightData> {
        return [
            new FlightData(
                "BAW117",    // callsign
                "LHR",       // origin
                "JFK",       // destination
                37000,       // altitude (ft)
                480,         // speed (kts)
                0,           // vertical speed (fpm)
                275,         // heading (degrees)
                "British Airways",
                "B77W"       // Boeing 777-300ER
            ),
            new FlightData(
                "DLH456",
                "FRA",
                "ORD",
                35000,
                470,
                -200,
                260,
                "Lufthansa",
                "A359"       // Airbus A350-900
            ),
            new FlightData(
                "UAE203",
                "DXB",
                "LAX",
                39000,
                490,
                0,
                295,
                "Emirates",
                "B77W"
            ),
            new FlightData(
                "RYR8822",
                "DUB",
                "BCN",
                28000,
                420,
                -800,
                185,
                "Ryanair",
                "B738"       // Boeing 737-800
            ),
            new FlightData(
                "EZY3301",
                "LGW",
                "AMS",
                22000,
                380,
                1200,
                45,
                "easyJet",
                "A320"
            ),
            new FlightData(
                "AFR1680",
                "CDG",
                "MAD",
                31000,
                440,
                -100,
                210,
                "Air France",
                "A321"       // Airbus A321
            ),
            new FlightData(
                "IBE3171",
                "MAD",
                "GRU",
                38000,
                475,
                0,
                240,
                "Iberia",
                "A332"       // Airbus A330-200
            ),
            new FlightData(
                "TAP901",
                "LIS",
                "YYZ",
                36000,
                460,
                50,
                285,
                "TAP Air Portugal",
                "A321XLR"
            )
        ] as Array<FlightData>;
    }
}
