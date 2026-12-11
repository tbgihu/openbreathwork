import Toybox.Application;
import Toybox.Lang;
import Toybox.WatchUi;

class OpenBreathworkApp extends Application.AppBase {
    private var _model as BreathSession;

    function initialize() {
        AppBase.initialize();
        _model = new BreathSession();
    }

    function onStart(state as Dictionary or Null) as Void {
        _model.begin();
    }

    function onStop(state as Dictionary or Null) as Void {
        _model.shutdown();
    }

    function getInitialView() as [WatchUi.Views] or [WatchUi.Views, WatchUi.InputDelegates] {
        return [new BreathView(_model), new BreathDelegate(_model)];
    }
}
