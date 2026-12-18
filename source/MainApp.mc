import Toybox.Application;
import Toybox.WatchUi;

class MainApp extends Application.AppBase {

    function initialize() {
        AppBase.initialize();
    }

    function getInitialView() {
        return [ new UVIndexView() ];
    }
}
