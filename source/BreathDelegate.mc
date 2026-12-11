import Toybox.Lang;
import Toybox.System;
import Toybox.WatchUi;

// START starts or stops the timer; BACK exits before the start, then records laps.
class BreathDelegate extends WatchUi.BehaviorDelegate {
    private var _model as BreathSession;

    function initialize(model as BreathSession) {
        BehaviorDelegate.initialize();
        _model = model;
    }

    function onSelect() as Boolean {
        if (_model.overlay == OVERLAY_STOP) {
            return true;
        }
        if (_model.state == STATE_RECORDING) {
            _model.pause(method(:showStopMenu));
        } else if (_model.state == STATE_READY) {
            _model.start();
        }
        return true;
    }

    function showStopMenu() as Void {
        var menu = new WatchUi.Menu2({ :title => Rez.Strings.ActivityName });
        menu.addItem(new WatchUi.MenuItem(Rez.Strings.MenuResume, null, :resume, null));
        menu.addItem(new WatchUi.MenuItem(Rez.Strings.MenuSave, null, :save, null));
        menu.addItem(new WatchUi.MenuItem(Rez.Strings.MenuDiscard, null, :discard, null));
        WatchUi.pushView(menu, new StopMenuDelegate(_model), WatchUi.SLIDE_UP);
    }

    function onBack() as Boolean {
        if (_model.state == STATE_READY) {
            return false;
        }
        if (_model.overlay != OVERLAY_STOP) {
            _model.lap();
        }
        return true;
    }

    // On touchscreens only the buttons start, stop and lap, as in the native activities.
    function onTap(event as WatchUi.ClickEvent) as Boolean {
        return true;
    }

    function onSwipe(event as WatchUi.SwipeEvent) as Boolean {
        return _model.state != STATE_READY;
    }
}

// BACK resumes.
class StopMenuDelegate extends WatchUi.Menu2InputDelegate {
    private var _model as BreathSession;

    function initialize(model as BreathSession) {
        Menu2InputDelegate.initialize();
        _model = model;
    }

    function onSelect(item as WatchUi.MenuItem) as Void {
        var id = item.getId();
        if (id == :save) {
            _model.save();
            WatchUi.switchToView(new SummaryView(_model), new SummaryDelegate(), WatchUi.SLIDE_UP);
        } else if (id == :discard) {
            WatchUi.pushView(new WatchUi.Confirmation(loadString(Rez.Strings.ConfirmDiscard)),
                new DiscardDelegate(_model), WatchUi.SLIDE_UP);
        } else {
            onBack();
        }
    }

    function onBack() as Void {
        WatchUi.popView(WatchUi.SLIDE_DOWN);
        _model.start();
    }
}

class DiscardDelegate extends WatchUi.ConfirmationDelegate {
    private var _model as BreathSession;

    function initialize(model as BreathSession) {
        ConfirmationDelegate.initialize();
        _model = model;
    }

    function onResponse(response as WatchUi.Confirm) as Boolean {
        if (response == WatchUi.CONFIRM_YES) {
            _model.discard();
            System.exit();
        }
        return true;
    }
}

class SummaryDelegate extends WatchUi.BehaviorDelegate {
    function initialize() {
        BehaviorDelegate.initialize();
    }

    function onSelect() as Boolean {
        System.exit();
        return true;
    }

    function onBack() as Boolean {
        System.exit();
        return true;
    }
}
