import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Math;
import Toybox.System;
import Toybox.WatchUi;

// Digits and capitals end on the baseline. In the watch fonts their tops lie within a
// few pixels of a quarter of the line height, or of the descent, whichever is less.
function inkTop(font as Graphics.FontType) as Number {
    var quarter = Graphics.getFontHeight(font) / 4;
    var descent = Graphics.getFontDescent(font) + 2;
    return quarter < descent ? quarter : descent;
}

function inkHeight(font as Graphics.FontType) as Number {
    return Graphics.getFontAscent(font) + 1 - inkTop(font);
}

// Draws text so that its digits and capitals start at y.
function drawInk(dc as Graphics.Dc, x as Number, y as Number, font as Graphics.FontType, text as String,
        justify as Number) as Void {
    dc.drawText(x, y - inkTop(font), font, text, justify);
}

// Screen shape, and the area the Instinct's round subscreen takes from it.
class Screen {
    var w as Number;
    var h as Number;
    var cx as Number;
    var cy as Number;
    var round as Boolean;
    var rect as Boolean;
    // Instinct: monochrome, with a round subscreen in the top right corner.
    var mono as Boolean;
    var hasSub as Boolean = false;
    var subX as Number = 0;
    var subY as Number = 0;
    var subSize as Number = 0;
    // First row below the subscreen (0 elsewhere).
    var top as Number = 0;

    function initialize(dc as Graphics.Dc) {
        w = dc.getWidth();
        h = dc.getHeight();
        cx = w / 2;
        cy = h / 2;
        var shape = System.getDeviceSettings().screenShape;
        round = shape == System.SCREEN_SHAPE_ROUND;
        rect = shape == System.SCREEN_SHAPE_RECTANGLE;
        mono = shape == System.SCREEN_SHAPE_SEMI_OCTAGON;
        if (mono && (WatchUi has :getSubscreen)) {
            var b = WatchUi.getSubscreen();
            if (b != null && b.x != null && b.y != null && b.width != null) {
                hasSub = true;
                subX = b.x as Number;
                subY = b.y as Number;
                subSize = b.width as Number;
                top = subY + subSize;
            }
        }
    }

    // Half the width of the screen at height y.
    function halfWidth(y as Number) as Number {
        if (round) {
            var d = (y - cy).abs();
            return d >= cx ? 0 : Math.sqrt(cx * cx - d * d).toNumber();
        }
        if (mono) {
            // Octagon: the corners are cut at 45 degrees.
            var cut = w * 18 / 100 - (y < cy ? y : h - y);
            return cut > 0 ? cx - cut : cx;
        }
        return cx;
    }

    // Narrowest half width over the rows y0..y1.
    function halfWidthOver(y0 as Number, y1 as Number) as Number {
        var a = halfWidth(y0);
        var b = halfWidth(y1);
        return a < b ? a : b;
    }

    function color(c as Graphics.ColorType) as Graphics.ColorType {
        return mono ? Graphics.COLOR_WHITE : c;
    }
}
