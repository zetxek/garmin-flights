# garmin-flights

See information about flights flying over you, directly on your Garmin watch.

## Supported devices

| Device | Status |
|--------|--------|
| Fenix 8 / 8S / 8 Solar | ✅ |
| Fenix 7 / 7S / 7X | ✅ |
| Forerunner 965 / 265 | ✅ |
| vívoactive 5 | ✅ |

## Features

When the app is opened it immediately shows flights currently overhead with:

| Field | Description |
|-------|-------------|
| **Callsign** | Flight identifier |
| **From / To** | Origin and destination IATA airport codes |
| **Altitude** | Pressure altitude in feet |
| **Speed** | Ground speed in knots |
| **Vertical speed** | Rate of climb/descent in fpm |
| **Heading** | True track in degrees |
| **Airline** | Airline name |
| **Plane type** | ICAO aircraft type designator |

### Navigation

| Input | Action |
|-------|--------|
| UP / swipe up | Previous flight |
| DOWN / swipe down | Next flight |
| SELECT / tap | Toggle list ↔ detail view |
| BACK | Exit app |

## Architecture

```
source/
├── GarminFlightsApp.mc        # Application entry point
├── GarminFlightsBackground.mc # Background service (future live updates)
├── FlightData.mc              # Flight data model
├── MockFlightProvider.mc      # Mock data (replace with live API later)
├── FlightsView.mc             # Main view (list + detail)
└── FlightsDelegate.mc         # Button / touch input handler

resources/
├── strings/strings.xml        # Localised strings
└── drawables/drawables.xml    # App icon declaration

manifest.xml                   # ConnectIQ app manifest
monkey.jungle                  # Build configuration
```

## Data provider

The app currently ships with **mock data** (`MockFlightProvider`) that mirrors
the structure of real ADS-B / flight-tracking API responses.

To integrate a live provider (e.g. OpenSky Network or FlightRadar24):

1. Add your API endpoint URL and credentials (or API key) to `source/`.
2. In `FlightsView.startLoading()`, replace the `Timer`-based mock call with
   a `Communications.makeWebRequest()` call to your endpoint.
3. Parse the JSON response into `FlightData` objects – all fields already
   match typical ADS-B data formats.
4. Optionally, move the periodic refresh into `GarminFlightsBackground` so
   data is pre-fetched in the background.

## Building

Requires the [Garmin Connect IQ SDK](https://developer.garmin.com/connect-iq/sdk/).

```bash
# Compile for Fenix 8
monkeyc -o garmin-flights.prg -f monkey.jungle -y developer_key.der -d fenix8

# Run in the simulator
connectiq
monkeydo garmin-flights.prg fenix8
```
