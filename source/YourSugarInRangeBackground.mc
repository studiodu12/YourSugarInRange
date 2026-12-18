/* Copyright (C) 2024 Illya Byelkin
   Copyright (C) 2026 StudioDu12
   Modified in 2026 by StudioDu12.
   
   This program is free software: you can redistribute it and/or modify
   it under the terms of the GNU General Public License as published by
   the Free Software Foundation, either version 3 of the License, or
   (at your option) any later version.
   
   This program is distributed in the hope that it will be useful,
   but WITHOUT ANY WARRANTY; without even the implied warranty of
   MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
   GNU General Public License for more details.
   
   You should have received a copy of the GNU General Public License
   along with this program.  If not, see <https://www.gnu.org/licenses/>. */
import Toybox.Application;
import Toybox.Graphics;
import Toybox.Lang;
import Toybox.WatchUi;
import Toybox.Time;
import Toybox.Math;

class SgvGraph extends WatchUi.Drawable {

    private const Y_MIN = 50;
    private const Y_MAX_DEFAULT = 200;
    private const Y_MARGIN = 10; // marge visuelle au-dessus du max affiché
    private var rectX as Number;
    private var rectY as Number;
    private var rectW as Number;
    private var rectH as Number;
    private var width as Number;
    private var height as Number;
    private var maxGoodSgv as Number;
    private var minGoodSgv as Number;
    private var timeWindow as Number;
    private var rawData as Array<Dictionary> = [];
    var app;

    function initialize(params as Dictionary) {
        Drawable.initialize(params);
        app = Application.getApp();

        var settings = System.getDeviceSettings();
        width = settings.screenWidth;
        height = settings.screenHeight;
        
        rectX = (width / 2)+ 2 as Number;
        rectY = height * 0.45 as Number;
        rectW = width * 0.45 as Number;
        rectH = height * 0.25 as Number;

        maxGoodSgv = Properties.getValue("maxGoodSgv");
        minGoodSgv = Properties.getValue("minGoodSgv");
        timeWindow = Properties.getValue("timeWindow")* 60 * 1000;
    }

    function updateSgv(dc as Dc, sgvData as Array<Dictionary>) as Void {

        maxGoodSgv = Properties.getValue("maxGoodSgv");
        minGoodSgv = Properties.getValue("minGoodSgv");
        timeWindow = Properties.getValue("timeWindow")* 60 * 1000;


        var curr_time = Time.now().value().toLong() * (1000 as Long);
        var filtered = [];

        for (var i = 0; i < sgvData.size(); i++) {
            var sugar = sgvData[i].get("sgv") as Number;
            var timeStamp = sgvData[i].get("date") as Number;

            if (sugar == null || timeStamp == null) {
                continue;
            }

            if (curr_time - timeStamp <= timeWindow) {
                filtered.add({"time" => timeStamp, "sgv" => sugar});
            }
        }
        rawData = filtered;
    }

    /**
     * Convertit une valeur de glucose en coordonnée Y à l'intérieur
     * du rectangle, avec Y_MIN fixe et yMax dynamique.
    */
    private function scaleY(sgv as Number, yMax as Number) as Number {
        var clamped = sgv;
        if (clamped < Y_MIN) { clamped = Y_MIN; }
        if (clamped > yMax) { clamped = yMax; }

        var ratio = (clamped - Y_MIN).toFloat() / (yMax - Y_MIN);
        return rectY + rectH - (ratio * rectH).toNumber();
    }

    function draw(dc as Dc) as Void {

        var graphColor = Properties.getValue("graphColor");

        // Fond du rectangle
        dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(rectX, rectY, rectW, rectH);

        // yMax dynamique : 200 par défaut, plus si des valeurs dépassent
        var yMax = Y_MAX_DEFAULT;
        for (var i = 0; i < rawData.size(); i++) {
            var sugar = rawData[i].get("sgv") as Number;
            if (sugar > yMax) {
                yMax = sugar;
            }
        }
        yMax += Y_MARGIN;

        // Lignes de référence
        dc.setColor(Graphics.COLOR_DK_GRAY, Graphics.COLOR_TRANSPARENT);
        dc.setPenWidth(width <= 240 ? 2 : 1);

        var yLow = scaleY(minGoodSgv, yMax);
        var yHigh = scaleY(maxGoodSgv, yMax);

        dc.drawLine(rectX, yLow, rectX + rectW, yLow);
        dc.drawLine(rectX, yHigh, rectX + rectW, yHigh);

        var style = Properties.getValue("style");
        var graphThickness = Properties.getValue("graphThickness");

        if (style == 0) {
            // Points de mesure
            var curr_time = Time.now().value().toLong() * (1000 as Long);

            for (var i = 0; i < rawData.size(); i++) {
                var timeStamp = rawData[i].get("time") as Number;
                var sugar = rawData[i].get("sgv") as Number;

                var age = curr_time - timeStamp;
                if (age < 0 || age > timeWindow) {
                    continue;
                }

                var xRatio = 1.0 - (age.toFloat() / timeWindow);
                var x = rectX + (xRatio * rectW).toNumber();
                var y = scaleY(sugar, yMax);
                dc.setColor(graphColor, Graphics.COLOR_TRANSPARENT);
                dc.fillCircle(x, y, graphThickness);
            }
        }
        else if (style == 1) {
            // Courbe
            var curr_time = Time.now().value().toLong() * 1000l;
            var maxGap = 11 * 60 * 1000; // au-delà de 11 min, on coupe la ligne

            var prevX = 0;
            var prevY = 0;
            var prevTime = 0;
            var hasPrevTime = false;

            dc.setColor(graphColor, Graphics.COLOR_TRANSPARENT);
            dc.setPenWidth(graphThickness);

            for (var i = 0; i < rawData.size(); i++) {
                var timeStamp = rawData[i].get("time") as Number;
                var sugar = rawData[i].get("sgv") as Number;

                var age = curr_time - timeStamp;
                if (age < 0 || age > timeWindow) {
                    continue;
                }

                var xRatio = 1.0 - (age.toFloat() / timeWindow);
                var x = rectX + (xRatio * rectW).toNumber();
                var y = scaleY(sugar, yMax);

                if (hasPrevTime && (prevTime - timeStamp).abs() <= maxGap) {
                    dc.drawLine(prevX, prevY, x, y);
                } else {
                    dc.drawPoint(x, y); // début d'un segment ou mesure isolée
                }

                prevX = x;
                prevY = y;
                prevTime = timeStamp;
                hasPrevTime = true;
            }
        }
    }
}
