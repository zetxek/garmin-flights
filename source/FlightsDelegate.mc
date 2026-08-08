// FlightsDelegate.mc
// Input delegate for FlightsView.
// Maps watch hardware buttons and touch gestures to view actions.

import Toybox.Lang;
import Toybox.WatchUi;

class FlightsDelegate extends WatchUi.BehaviorDelegate {

    var _view as FlightsView;

    function initialize(view as FlightsView) {
        BehaviorDelegate.initialize();
        _view = view;
    }

    // UP button (or swipe up): go to previous flight
    function onPreviousPage() as Boolean {
        _view.prevFlight();
        return true;
    }

    // DOWN button (or swipe down): go to next flight
    function onNextPage() as Boolean {
        _view.nextFlight();
        return true;
    }

    // SELECT / tap: toggle between list and detail view
    function onSelect() as Boolean {
        _view.toggleDetail();
        return true;
    }

    // BACK / long-press BACK: exit the app
    function onBack() as Boolean {
        WatchUi.popView(WatchUi.SLIDE_RIGHT);
        return true;
    }

    // Touch tap (round watches): same as SELECT
    function onTap(evt as WatchUi.ClickEvent) as Boolean {
        _view.toggleDetail();
        return true;
    }
}
