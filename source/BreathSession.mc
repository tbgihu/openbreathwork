import Toybox.Activity;
import Toybox.ActivityMonitor;
import Toybox.ActivityRecording;
import Toybox.Attention;
import Toybox.Lang;
import Toybox.Sensor;
import Toybox.System;
import Toybox.Timer;
import Toybox.WatchUi;

enum SessionState {
    STATE_READY,
    STATE_RECORDING,
    STATE_PAUSED,
    STATE_DONE
}

enum Overlay {
    OVERLAY_NONE,
    OVERLAY_START,
    OVERLAY_STOP
}

const LAP_BANNER_TICKS = 4; // seconds
const OVERLAY_MS = 800;

// The watch records heart rate, respiration and stress itself for a
// Training/Breathing session, so the app only reads them for display.
class BreathSession {
    var state as SessionState = STATE_READY;
    var heartRate as Number or Null = null;
    var respRate as Number or Null = null;
    var stress as Number or Null = null;

    // For the summary screen.
    var stressStart as Number or Null = null;
    var stressEnd as Number or Null = null;
    var avgHr as Number or Null = null;
    var elapsedMs as Number = 0;

    var lapNumber as Number = 0;
    var lapMs as Number = 0;
    var lapBannerTicks as Number = 0;

    var overlay as Overlay = OVERLAY_NONE;

    private var _session as ActivityRecording.Session or Null = null;
    private var _timer as Timer.Timer;
    private var _overlayTimer as Timer.Timer;
    private var _overlayDone as Method or Null = null;
    private var _lapStartMs as Number = 0;

    function initialize() {
        _timer = new Timer.Timer();
        _overlayTimer = new Timer.Timer();
    }

    function begin() as Void {
        Sensor.setEnabledSensors([Sensor.SENSOR_HEARTRATE] as Array<Sensor.SensorType>);
        onTick();
        _timer.start(method(:onTick), 1000, true);
    }

    // If the system closes the app mid-session, keep the activity.
    function shutdown() as Void {
        _timer.stop();
        _overlayTimer.stop();
        if (_session != null) {
            save();
        }
    }

    function onTick() as Void {
        heartRate = Sensor.getInfo().heartRate;
        var info = ActivityMonitor.getInfo();
        respRate = (info has :respirationRate) ? valid(info.respirationRate, 1, 99) : null;
        stress = (info has :stressScore) ? valid(info.stressScore, 0, 100) : null;
        if (state == STATE_RECORDING && stress != null) {
            if (stressStart == null) {
                stressStart = stress;
            }
            stressEnd = stress;
        }
        if (lapBannerTicks > 0) {
            lapBannerTicks--;
        }
        WatchUi.requestUpdate();
    }

    // Timer time, excluding pauses.
    function timerMs() as Number {
        if (state == STATE_DONE) {
            return elapsedMs;
        }
        if (state != STATE_READY) {
            var info = Activity.getActivityInfo();
            if (info != null && info.timerTime != null) {
                return info.timerTime as Number;
            }
        }
        return 0;
    }

    // First start, or Resume.
    function start() as Void {
        var session = _session;
        if (session == null) {
            if (state != STATE_READY) {
                return;
            }
            session = ActivityRecording.createSession({
                :name => WatchUi.loadResource(Rez.Strings.ActivityName) as String,
                :sport => Activity.SPORT_TRAINING,
                :subSport => Activity.SUB_SPORT_BREATHING
            });
            _session = session;
        }
        if (!session.isRecording()) {
            session.start();
        }
        state = STATE_RECORDING;
        showOverlay(OVERLAY_START, null);
        alert(Attention.TONE_START, 300);
    }

    // Stops the timer; done runs once the stop overlay has been shown.
    function pause(done as Method) as Void {
        var session = _session;
        if (session != null && session.isRecording()) {
            session.stop();
            state = STATE_PAUSED;
            lapBannerTicks = 0;
            showOverlay(OVERLAY_STOP, done);
            alert(Attention.TONE_STOP, 300);
        }
    }

    private function showOverlay(kind as Overlay, done as Method or Null) as Void {
        _overlayTimer.stop();
        overlay = kind;
        _overlayDone = done;
        _overlayTimer.start(method(:endOverlay), OVERLAY_MS, false);
        WatchUi.requestUpdate();
    }

    function endOverlay() as Void {
        overlay = OVERLAY_NONE;
        WatchUi.requestUpdate();
        var done = _overlayDone;
        _overlayDone = null;
        if (done != null) {
            done.invoke();
        }
    }

    function lap() as Void {
        var session = _session;
        if (session != null && state == STATE_RECORDING) {
            session.addLap();
            var now = timerMs();
            lapNumber++;
            lapMs = now - _lapStartMs;
            _lapStartMs = now;
            lapBannerTicks = LAP_BANNER_TICKS;
            alert(Attention.TONE_LAP, 150);
            WatchUi.requestUpdate();
        }
    }

    function save() as Void {
        var session = _session;
        if (session == null) {
            return;
        }
        _session = null;
        if (session.isRecording()) {
            session.stop();
        }
        var info = Activity.getActivityInfo();
        if (info != null) {
            var t = info.timerTime;
            elapsedMs = t != null ? t : 0;
            avgHr = info.averageHeartRate;
        }
        session.save();
        state = STATE_DONE;
        _timer.stop();
        alert(Attention.TONE_SUCCESS, 300);
    }

    function discard() as Void {
        var session = _session;
        if (session == null) {
            return;
        }
        _session = null;
        if (session.isRecording()) {
            session.stop();
        }
        session.discard();
        state = STATE_DONE;
        _timer.stop();
    }

    private function valid(value as Number or Null, lo as Number, hi as Number) as Number or Null {
        return (value != null && value >= lo && value <= hi) ? value : null;
    }

    private function alert(tone as Attention.Tone, vibeMs as Number) as Void {
        var settings = System.getDeviceSettings();
        if ((Attention has :playTone) && settings.tonesOn) {
            Attention.playTone(tone);
        }
        if ((Attention has :vibrate) && settings.vibrateOn) {
            Attention.vibrate([new Attention.VibeProfile(100, vibeMs)] as Array<Attention.VibeProfile>);
        }
    }
}
