import Toybox.Graphics;
import Toybox.Lang;
import Toybox.System;
import Toybox.WatchUi;

const ACCENT = 0x00AAFF;
const VALUE_FONTS = [Graphics.FONT_NUMBER_MEDIUM, Graphics.FONT_NUMBER_MILD, Graphics.FONT_LARGE, Graphics.FONT_MEDIUM];
const CENTER = Graphics.TEXT_JUSTIFY_CENTER;

function formatTime(ms as Number) as String {
    var s = ms / 1000;
    if (s >= 3600) {
        return Lang.format("$1$:$2$:$3$", [s / 3600, (s / 60 % 60).format("%02d"), (s % 60).format("%02d")]);
    }
    return Lang.format("$1$:$2$", [s / 60, (s % 60).format("%02d")]);
}

function formatValue(value as Number or Null) as String {
    return value != null ? value.format("%d") : "--";
}

function loadString(id as ResourceId) as String {
    return WatchUi.loadResource(id) as String;
}

// Largest font, from VALUE_FONTS[first] down, in which text is at most maxW wide.
function fitWidth(dc as Graphics.Dc, text as String, first as Number, maxW as Number) as Graphics.FontType {
    for (var i = first; i < VALUE_FONTS.size() - 1; i++) {
        if (dc.getTextWidthInPixels(text, VALUE_FONTS[i]) <= maxW) {
            return VALUE_FONTS[i];
        }
    }
    return VALUE_FONTS[VALUE_FONTS.size() - 1];
}

class BreathView extends WatchUi.View {
    private var _model as BreathSession;
    private var _labelTimer as String;
    private var _labelHr as String;
    private var _labelResp as String;
    private var _labelStress as String;
    private var _labelLap as String;
    private var _labelLapTime as String;
    private var _name as String;
    private var _activityIcon as BitmapResource;
    private var _phoneOn as BitmapResource;
    private var _phoneOff as BitmapResource;

    private var _s as Screen or Null = null;
    private var _value as Number = 0;  // index into VALUE_FONTS for the data fields
    private var _pad as Number = 0;    // space between a field and a divider
    private var _gap as Number = 0;    // space between a label and its value

    function initialize(model as BreathSession) {
        View.initialize();
        _model = model;
        _labelTimer = loadString(Rez.Strings.LabelTimer);
        _labelHr = loadString(Rez.Strings.LabelHr);
        _labelResp = loadString(Rez.Strings.LabelResp);
        _labelStress = loadString(Rez.Strings.LabelStress);
        _labelLap = loadString(Rez.Strings.LabelLap);
        _labelLapTime = loadString(Rez.Strings.LabelLapTime);
        _name = loadString(Rez.Strings.AppName);
        _activityIcon = WatchUi.loadResource(Rez.Drawables.ActivityIcon) as BitmapResource;
        _phoneOn = WatchUi.loadResource(Rez.Drawables.PhoneOn) as BitmapResource;
        _phoneOff = WatchUi.loadResource(Rez.Drawables.PhoneOff) as BitmapResource;
    }

    function onLayout(dc as Graphics.Dc) as Void {
        var s = new Screen(dc);
        _s = s;
        _pad = s.h * 4 / 100;
        _gap = inkHeight(Graphics.FONT_XTINY) * 4 / 5;
        // The largest value font in which every field fits with even margins.
        var label = inkHeight(Graphics.FONT_XTINY);
        for (_value = 0; _value < VALUE_FONTS.size() - 1; _value++) {
            var f = VALUE_FONTS[_value];
            var block = label + _gap + inkHeight(f);
            if (s.mono) {
                if (block <= s.h - s.top - 2 * _pad - s.h * 8 / 100
                        && dc.getTextWidthInPixels("188", f) <= s.cx - 2 * _pad
                        && block <= s.top - _pad - s.h * 6 / 100) {
                    break;
                }
                continue;
            }
            var y1 = s.h * 34 / 100;
            var midTop = s.cy - block / 2;
            var valueTop = y1 - _pad - inkHeight(f);
            if (block <= s.h - 2 * y1 - 2 * _pad
                    && valueTop - _gap - label >= s.h * 8 / 100
                    && dc.getTextWidthInPixels("188", f) <= s.halfWidthOver(midTop, midTop + block) - 2 * _pad
                    && dc.getTextWidthInPixels("00:00", f) <= 2 * (s.halfWidth(valueTop) - _pad)) {
                break;
            }
        }
    }

    function onUpdate(dc as Graphics.Dc) as Void {
        var s = _s as Screen;
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_BLACK);
        dc.clear();
        if (_model.overlay != OVERLAY_NONE) {
            drawOverlay(dc, s, _model.overlay == OVERLAY_START);
        } else if (_model.state == STATE_READY) {
            drawPreStart(dc, s);
        } else if (_model.lapBannerTicks > 0) {
            drawLapBanner(dc, s);
        } else if (s.mono) {
            drawFieldsInstinct(dc, s);
        } else {
            drawFields(dc, s);
        }
    }

    // Timer started / stopped: coloured ring along the screen edge, play or stop symbol.
    private function drawOverlay(dc as Graphics.Dc, s as Screen, started as Boolean) as Void {
        var size = s.w < s.h ? s.w : s.h;
        var ring = size * 4 / 100;
        var cy = s.cy;
        var g = size * 17 / 100; // half the height of the symbol
        dc.setColor(s.color(started ? Graphics.COLOR_GREEN : Graphics.COLOR_RED), Graphics.COLOR_TRANSPARENT);
        dc.setPenWidth(ring);
        if (s.hasSub) {
            // Instinct: the ring in the subscreen, the symbol in the space below it.
            dc.drawCircle(s.subX + s.subSize / 2, s.subY + s.subSize / 2, s.subSize / 2 - ring / 2);
            cy = (s.top + s.h) / 2;
            g = (s.h - s.top) * 28 / 100;
        } else if (s.rect) {
            dc.drawRoundedRectangle(ring / 2, ring / 2, s.w - ring, s.h - ring, size * 10 / 100);
        } else {
            dc.drawCircle(s.cx, s.cy, size / 2 - ring / 2);
        }
        dc.setPenWidth(1);

        if (started) {
            var x = s.cx - g * 2 / 3;
            dc.fillPolygon([[x, cy - g], [x, cy + g], [x + g * 2 * 87 / 100, cy]] as Array<Graphics.Point2D>);
        } else {
            var q = g * 85 / 100;
            dc.fillRectangle(s.cx - q, cy - q, q * 2, q * 2);
        }
    }

    // Like the native start screen: phone status, activity icon and name, then a light
    // band with the clock, the battery and the timer at 0:00.
    private function drawPreStart(dc as Graphics.Dc, s as Screen) as Void {
        var phone = System.getDeviceSettings().phoneConnected ? _phoneOn : _phoneOff;
        var bandY = s.h * 64 / 100;
        var nameY = s.h * 52 / 100;
        if (s.hasSub) {
            var subCy = s.subY + s.subSize / 2;
            drawCentered(dc, phone, s.subX + s.subSize / 2, subCy);
            drawCentered(dc, _activityIcon, s.subX / 2, subCy);
            bandY = s.h * 62 / 100;
            nameY = (s.top + bandY) / 2;
        } else {
            drawCentered(dc, phone, s.cx, s.h * 13 / 100);
            drawCentered(dc, _activityIcon, s.cx, s.h * 32 / 100);
        }

        var nameFont = Graphics.FONT_LARGE;
        var nameW = 2 * s.halfWidth(nameY) - 2 * _pad;
        if (dc.getTextWidthInPixels(_name, nameFont) > nameW) {
            nameFont = dc.getTextWidthInPixels(_name, Graphics.FONT_MEDIUM) <= nameW ? Graphics.FONT_MEDIUM : Graphics.FONT_SMALL;
        }
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
        drawInk(dc, s.cx, nameY - inkHeight(nameFont) / 2, nameFont, _name, CENTER);

        dc.setColor(Graphics.COLOR_LT_GRAY, Graphics.COLOR_LT_GRAY);
        dc.fillRectangle(0, bandY, s.w, s.h - bandY);

        // Clock and battery above the timer, centred together in the band.
        var clockFont = Graphics.FONT_SMALL;
        var clockInk = inkHeight(clockFont);
        var bottom = s.h - (s.rect ? s.h * 5 / 100 : s.h * 8 / 100);
        var bandTop = bandY + _pad;
        var timerFont = VALUE_FONTS[VALUE_FONTS.size() - 1];
        var timerInk = 0;
        for (var i = 0; i < VALUE_FONTS.size(); i++) {
            var f = VALUE_FONTS[i];
            timerInk = inkHeight(f);
            var timerTop = bandTop + (bottom - bandTop + clockInk + _gap - timerInk) / 2;
            var width = dc.getTextWidthInPixels("0:00", f) + dc.getTextWidthInPixels("00", Graphics.FONT_XTINY);
            if (clockInk + _gap + timerInk <= bottom - bandTop && width <= 2 * (s.halfWidth(timerTop + timerInk) - _pad)) {
                timerFont = f;
                break;
            }
        }
        var blockTop = bandTop + (bottom - bandTop - clockInk - _gap - timerInk) / 2;

        var clock = clockText();
        var clockW = dc.getTextWidthInPixels(clock, clockFont);
        var battW = s.w * 8 / 100;
        var x0 = s.cx - (clockW + _gap + battW) / 2;
        dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_TRANSPARENT);
        drawInk(dc, x0, blockTop, clockFont, clock, Graphics.TEXT_JUSTIFY_LEFT);
        drawBattery(dc, x0 + clockW + _gap, blockTop + clockInk / 2, battW, s.mono);

        // 0:00 with the hundredths raised, like the native timer.
        var timerTop = blockTop + clockInk + _gap;
        var supW = dc.getTextWidthInPixels("00", Graphics.FONT_XTINY);
        var mainW = dc.getTextWidthInPixels("0:00", timerFont);
        var mx = s.cx - (mainW + supW) / 2;
        dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_TRANSPARENT);
        drawInk(dc, mx, timerTop, timerFont, "0:00", Graphics.TEXT_JUSTIFY_LEFT);
        drawInk(dc, mx + mainW + 1, timerTop, Graphics.FONT_XTINY, "00", Graphics.TEXT_JUSTIFY_LEFT);
    }

    private function drawCentered(dc as Graphics.Dc, b as BitmapResource, x as Number, y as Number) as Void {
        dc.drawBitmap(x - b.getWidth() / 2, y - b.getHeight() / 2, b);
    }

    private function clockText() as String {
        var t = System.getClockTime();
        var hour = t.hour;
        if (!System.getDeviceSettings().is24Hour) {
            hour = hour % 12;
            if (hour == 0) {
                hour = 12;
            }
        }
        return Lang.format("$1$:$2$", [hour, t.min.format("%02d")]);
    }

    private function drawBattery(dc as Graphics.Dc, x as Number, cy as Number, bw as Number, mono as Boolean) as Void {
        var pct = System.getSystemStats().battery;
        var bh = bw / 2;
        var t = bw / 14 > 1 ? bw / 14 : 1;
        var y = cy - bh / 2;
        dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(x, y, bw, bh);
        dc.fillRectangle(x + bw, y + bh / 4, t + 1, bh - bh / 2);
        dc.setColor(Graphics.COLOR_LT_GRAY, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(x + t, y + t, bw - 2 * t, bh - 2 * t);
        var fill = pct > 20 ? Graphics.COLOR_DK_GREEN : Graphics.COLOR_RED;
        dc.setColor(mono ? Graphics.COLOR_BLACK : fill, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(x + 2 * t, y + 2 * t, ((bw - 4 * t) * pct / 100).toNumber(), bh - 4 * t);
    }

    // Timer / Heart Rate | Resp. Rate / Stress, like the native four-field layout.
    private function drawFields(dc as Graphics.Dc, s as Screen) as Void {
        var f = VALUE_FONTS[_value];
        var label = inkHeight(Graphics.FONT_XTINY);
        var value = inkHeight(f);
        var block = label + _gap + value;
        var y1 = s.h * 34 / 100;
        var y2 = s.h - y1;
        var midTop = s.cy - block / 2;
        var colX = s.halfWidthOver(midTop, midTop + block) / 2;

        dc.setColor(Graphics.COLOR_DK_GRAY, Graphics.COLOR_TRANSPARENT);
        dc.drawLine(0, y1, s.w, y1);
        dc.drawLine(0, y2, s.w, y2);
        dc.drawLine(s.cx, y1, s.cx, y2);

        var timer = formatTime(_model.timerMs());
        var timerTop = y1 - _pad - value;
        var timerFont = fitWidth(dc, timer, _value, 2 * (s.halfWidth(timerTop) - _pad));
        drawLabel(dc, s.cx, timerTop - _gap - label, _labelTimer);
        drawValue(dc, s.cx, y1 - _pad - inkHeight(timerFont), timerFont, timer);

        drawLabel(dc, s.cx - colX, midTop, _labelHr);
        drawValue(dc, s.cx - colX, midTop + label + _gap, f, formatValue(_model.heartRate));
        drawLabel(dc, s.cx + colX, midTop, _labelResp);
        drawValue(dc, s.cx + colX, midTop + label + _gap, f, formatValue(_model.respRate));

        drawValue(dc, s.cx, y2 + _pad, f, formatValue(_model.stress));
        drawLabel(dc, s.cx, y2 + _pad + value + _gap, _labelStress);
    }

    // Instinct: heart rate in the subscreen, the timer beside it, respiration and stress below.
    private function drawFieldsInstinct(dc as Graphics.Dc, s as Screen) as Void {
        var f = VALUE_FONTS[_value];
        var label = inkHeight(Graphics.FONT_XTINY);
        var value = inkHeight(f);
        var block = label + _gap + value;

        var hrFont = Graphics.FONT_NUMBER_MILD;
        var hr = formatValue(_model.heartRate);
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
        drawInk(dc, s.subX + s.subSize / 2, s.subY + (s.subSize - inkHeight(hrFont)) / 2, hrFont, hr, CENTER);

        var timer = formatTime(_model.timerMs());
        var timerFont = fitWidth(dc, timer, _value, s.subX - 2 * _pad);
        var topY = (s.top - block) / 2 + s.h * 3 / 100;
        drawLabel(dc, s.subX / 2, topY, _labelTimer);
        drawValue(dc, s.subX / 2, topY + label + _gap + value - inkHeight(timerFont), timerFont, timer);

        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
        dc.drawLine(0, s.top + _pad / 2, s.w, s.top + _pad / 2);
        var bottomTop = s.top + _pad / 2 + (s.h - s.top - _pad / 2 - s.h * 6 / 100 - block) / 2;
        dc.drawLine(s.cx, s.top + _pad / 2, s.cx, s.h);
        drawLabel(dc, s.w / 4, bottomTop, _labelResp);
        drawValue(dc, s.w / 4, bottomTop + label + _gap, f, formatValue(_model.respRate));
        drawLabel(dc, s.w * 3 / 4, bottomTop, _labelStress);
        drawValue(dc, s.w * 3 / 4, bottomTop + label + _gap, f, formatValue(_model.stress));
    }

    private function drawLabel(dc as Graphics.Dc, x as Number, y as Number, text as String) as Void {
        dc.setColor(Graphics.COLOR_LT_GRAY, Graphics.COLOR_TRANSPARENT);
        drawInk(dc, x, y, Graphics.FONT_XTINY, text, CENTER);
    }

    private function drawValue(dc as Graphics.Dc, x as Number, y as Number, f as Graphics.FontType, text as String) as Void {
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
        drawInk(dc, x, y, f, text, CENTER);
    }

    private function drawLapBanner(dc as Graphics.Dc, s as Screen) as Void {
        var time = formatTime(_model.lapMs);
        var timeFont = Graphics.FONT_NUMBER_HOT;
        var timeInk = inkHeight(timeFont);
        var space = s.h * 6 / 100;
        var mid = (s.top + s.h) / 2;
        if (dc.getTextWidthInPixels(time, timeFont) > 2 * (s.halfWidth(mid - timeInk / 2) - _pad)) {
            timeFont = fitWidth(dc, time, 0, 2 * (s.halfWidth(mid - timeInk / 2) - _pad));
            timeInk = inkHeight(timeFont);
        }
        var timeTop = mid - timeInk / 2;
        dc.setColor(s.color(ACCENT), Graphics.COLOR_TRANSPARENT);
        drawInk(dc, s.cx, timeTop - space - inkHeight(Graphics.FONT_MEDIUM), Graphics.FONT_MEDIUM,
            _labelLap + " " + _model.lapNumber, CENTER);
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
        drawInk(dc, s.cx, timeTop, timeFont, time, CENTER);
        dc.setColor(Graphics.COLOR_LT_GRAY, Graphics.COLOR_TRANSPARENT);
        drawInk(dc, s.cx, timeTop + timeInk + space, Graphics.FONT_XTINY, _labelLapTime, CENTER);
    }
}

class SummaryView extends WatchUi.View {
    private var _title as String;
    private var _labels as Array<String>;
    private var _values as Array<String>;

    function initialize(model as BreathSession) {
        View.initialize();
        _title = loadString(Rez.Strings.ActivityName);
        _labels = [
            loadString(Rez.Strings.SumTime),
            loadString(Rez.Strings.SumAvgHr),
            loadString(Rez.Strings.SumStress)
        ];
        _values = [
            formatTime(model.elapsedMs),
            formatValue(model.avgHr),
            formatValue(model.stressStart) + " > " + formatValue(model.stressEnd)
        ];
    }

    function onUpdate(dc as Graphics.Dc) as Void {
        var s = new Screen(dc);
        var font = Graphics.FONT_SMALL;
        var ink = inkHeight(font);
        var step = ink * 2;
        // Keep 8% of the height free above and below the rows.
        var room = s.h - s.top - s.h * 16 / 100 - ink;
        if (_labels.size() * step > room) {
            step = room / _labels.size();
        }
        var gap = s.w * 3 / 100;
        var top = s.top + (s.h - s.top - (_labels.size() + 1) * step + step - ink) / 2;

        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_BLACK);
        dc.clear();
        dc.setColor(s.color(ACCENT), Graphics.COLOR_TRANSPARENT);
        drawInk(dc, s.cx, top, font, _title, CENTER);
        for (var i = 0; i < _labels.size(); i++) {
            var y = top + (i + 1) * step;
            dc.setColor(Graphics.COLOR_LT_GRAY, Graphics.COLOR_TRANSPARENT);
            drawInk(dc, s.cx - gap, y + ink - inkHeight(Graphics.FONT_TINY), Graphics.FONT_TINY, _labels[i],
                Graphics.TEXT_JUSTIFY_RIGHT);
            dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
            drawInk(dc, s.cx + gap, y, font, _values[i], Graphics.TEXT_JUSTIFY_LEFT);
        }
    }
}
