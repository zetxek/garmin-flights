// GarminFlightsApp.mc
// Main application entry point for the Garmin Flights watch app.
// On launch, it initiates a network request (or uses mock data) to retrieve
// flights over the user's current location and presents them on screen.

import Toybox.Application;
import Toybox.Lang;
import Toybox.WatchUi;

class GarminFlightsApp extends Application.AppBase {

    function initialize() {
        AppBase.initialize();
    }

    // onStart is called when the app becomes active.
    function onStart(state as Dictionary?) as Void {
    }

    // onStop is called when the app is about to stop.
    function onStop(state as Dictionary?) as Void {
    }

    // Return the initial view and delegate pair.
    function getInitialView() as [WatchUi.Views] or [WatchUi.Views, WatchUi.InputDelegates] {
        var view = new FlightsView();
        var delegate = new FlightsDelegate(view);
        return [view, delegate];
    }
}

function getApp() as GarminFlightsApp {
    return Application.getApp() as GarminFlightsApp;
}
