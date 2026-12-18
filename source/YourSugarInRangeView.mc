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
import Toybox.PersistedContent;
import Toybox.System;
using Toybox.Time;
using Toybox.Time.Gregorian;
import Toybox.WatchUi;
import Toybox.Communications;
import Toybox.ActivityMonitor;
import Toybox.SensorHistory;
import Toybox.Activity;
import Toybox.Weather;
import Toybox.Position;

class YourSugarInRangeView extends WatchUi.WatchFace {

    private const GAUGE_START_ANGLE = 220;
    private const GAUGE_END_ANGLE = 315;

    private var hourView;
    private var minutesView;
    private var dateView;
    private var sugarView;
    private var sugarArrowView;
    private var heartRateView;
    private var stepsView;
    private var batteryLabelView;
    private var ageView;
    private var app;
    private var sgvGraphView;
    private var weatherIconView;
    private var tempLabelView;
    private var deltaView;
    private var stepsIconView;

    function initialize() {
        WatchFace.initialize();
        app = Application.getApp();
    }

    function onLayout(dc as Dc) as Void {
        setLayout(Rez.Layouts.WatchFace(dc));
        sgvGraphView = View.findDrawableById("SgvGraphId") as SgvGraph;
        hourView = View.findDrawableById("HourLabel") as Text;
        minutesView = View.findDrawableById("MinuteLabel") as Text;
        dateView = View.findDrawableById("DateLabel") as Text;
        sugarView = View.findDrawableById("SugarLabel") as Text;
        sugarArrowView = View.findDrawableById("SugarArrow") as Text;
        heartRateView = View.findDrawableById("HeartRateLabel") as Text;
        stepsView = View.findDrawableById("StepsLabel") as Text;
        stepsIconView = View.findDrawableById("FootprintIcon") as Text;
        batteryLabelView = View.findDrawableById("BatteryLabel") as Text;
        ageView = View.findDrawableById("AgeLabel") as Text;
        weatherIconView = View.findDrawableById("WeatherIconId") as Bitmap;
        tempLabelView = View.findDrawableById("TempLabel") as Text;
        deltaView = View.findDrawableById("DeltaLabel") as Text;
    }

    function onShow() as Void {
    }

    function onUpdate(dc as Dc) as Void {
        var width = dc.getWidth();
        var height = dc.getHeight();
        
        var iconSizeW = (width >= 300) ? 40 : 24;
        var iconSizeH = (height >= 300) ? 20 : 12;

        var sgvData = app.getSgvData() as Array<Dictionary>;

        //Définition Heures
        var now = Gregorian.info(Time.now(), Time.FORMAT_MEDIUM);
    
        var hourNum = now.hour;

        if(Properties.getValue("is12HourFormat")) {
            hourNum = hourNum % 12;
            hourNum = (hourNum == 0) ? 12 : hourNum;
        }

        var hours = hourNum.format("%02d");
        var minutes = now.min.format("%02d");

        var date = now.day.format("%02d");
        var month = now.month;
        var dateString = Lang.format("$1$\n$2$", [month, date]);

        //Info coeur
        var activityInfo = Activity.getActivityInfo();
        var heartRate = "--";

        if (activityInfo != null && activityInfo.currentHeartRate != null) {
            heartRate = activityInfo.currentHeartRate.format("%d");
        }

        heartRateView.setText(heartRate);

        //Batterie :
        var stats = System.getSystemStats();
        var batteryPct = stats.battery;

        var batteryX = ((width * 0.27) - (iconSizeW / 2)).toNumber();   // centré horizontalement (icône de 24px de large)
        var batteryY = (height * 0.82 ).toNumber() ;      // 40px depuis le bas
        batteryLabelView.setText(batteryPct.format("%d") + "%");

        //Info sucre
        var sugar = "--";
        var sugarArrowStr = "x";
        var ageStr = "--";
        var deltaStr = "--";

        sgvGraphView.updateSgv(dc, sgvData);

        if (sgvData != null && sgvData.size() != 0 && sgvData[0].hasKey("sgv")) {

            var dataChanged = Storage.getValue("dataChanged");
            
            if (dataChanged != null) {
                var curr_time = Time.now().value().toLong() * (1000 as Long);
                var time_diff = curr_time - dataChanged;
                var ageMinutes = (time_diff / (60 * 1000)).toNumber();

                ageStr = ageMinutes > 99 ? "+99min" : ageMinutes.format("%d") + "min";

                var threshold = 20; // minutes

                if (ageMinutes < threshold) {
                    switch(sgvData[0].get("direction")) {
                        case "Flat":
                            sugarArrowStr = "→";
                            break;
                        case "FortyFiveUp":
                            sugarArrowStr = "↗";
                            break;
                        case "FortyFiveDown":
                            sugarArrowStr = "↘";
                            break;
                        case "SingleUp":
                            sugarArrowStr = "↑";
                            break;
                        case "SingleDown":
                            sugarArrowStr = "↓";
                            break;
                        case "DoubleUp":
                            sugarArrowStr = "↑↑";
                            break;
                        case "DoubleDown":
                            sugarArrowStr = "↓↓";
                            break;
                        default:
                            sugarArrowStr = "x";
                    }

                    var sgvValue = sgvData[0].get("sgv");

                    if (sgvValue != null) {
                        sugar = (sgvValue as Number).format("%d");
                        
                        // Calcul du delta
                        var delta = computeDelta(sgvData, sgvValue as Number);
                        if (delta != null) {
                            var sign = delta >= 0 ? "+" : "";
                            deltaStr = sign + delta.format("%d");
                        }

                    }
                } else {
                    sugarArrowStr = "x";
                }
            }
        }

        sugarView.setText(sugar);
        sugarArrowView.setText(sugarArrowStr);
        ageView.setText(ageStr);
        deltaView.setText(deltaStr);

        hourView.setText(hours);
        minutesView.setText(minutes);
        dateView.setText(dateString);
        View.onUpdate(dc);

        //Séparateurs
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
        dc.setPenWidth(1);

        dc.drawLine(width * 0.1, height * 0.45, width * 0.9, height * 0.45);
        dc.drawLine(width * 0.5, height * 0.45, width * 0.5, height * 0.70);
        dc.drawLine(width * 0.15, height * 0.7, width * 0.85, height * 0.70);


        drawFlag(dc, width, height);

        //Info pas
        var stepInfo = ActivityMonitor.getInfo();
        var steps = 0;

        if (stepInfo != null && stepInfo.steps != null) {
            steps = stepInfo.steps;
        }

        stepsView.setText(steps.format("%d"));
        stepsIconView.setLocation(width * 0.73 - (iconSizeW / 2), height * 0.80);

        //météo
        var conditions = Weather.getCurrentConditions();
        var temp = "--";
        var weatherIcon = null;

        if (conditions != null) {
            if (conditions.temperature != null) {
                temp = conditions.temperature.format("%d") + "°";
            }

            weatherIcon = mapConditionToIcon(conditions.condition, isNightTime());
        }
        if (weatherIcon != null) {
            weatherIconView.setBitmap(weatherIcon);
            weatherIconView.setLocation(width / 2 - (iconSizeW / 2), height * 0.80);
        }
        tempLabelView.setText(temp);
        drawBatteryIcon(dc, iconSizeW, iconSizeH, batteryX, batteryY, batteryPct);

        drawSunGauge(dc);

        var httpErrorCode = app.getHttpErrorCode();
        if (httpErrorCode != null) {
            drawHttpError(dc, width, height, httpErrorCode);
        }
    }

    private function drawHttpError(dc as Dc, screenWidth as Number, screenHeight as Number, errorCode as Number) as Void {
        var graphX = screenWidth / 2;
        var graphY = screenHeight < 230 ? screenHeight * 0.45 : screenHeight * 0.50;
        var graphWidth = screenWidth * 0.45;

        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
        var errorText = Lang.format("$1$\n$2$", ["HTTP Error", errorCode.format("%d")]);
        dc.drawText(graphX + graphWidth / 2, graphY,
            Graphics.FONT_XTINY, errorText, Graphics.TEXT_JUSTIFY_CENTER);
    }

    private function drawFlag(dc as Dc, screenWidth as Number, screenHeight as Number) as Void {
        var flagStyle = Properties.getValue("flagStyle");
        var flagColors = [Graphics.COLOR_DK_BLUE, Graphics.COLOR_WHITE, Graphics.COLOR_DK_RED];

        if (flagStyle == 1) {
            flagColors = [Graphics.COLOR_DK_GREEN, Graphics.COLOR_WHITE, Graphics.COLOR_DK_RED];
        } else if (flagStyle == 2) {
            flagColors = [Graphics.COLOR_BLACK, Graphics.COLOR_DK_RED, Graphics.COLOR_YELLOW];
        } else if (flagStyle == 3) {
            flagColors = [0xB22234, Graphics.COLOR_WHITE, 0xB22234, Graphics.COLOR_WHITE, 0x3C3B6E];
        } else if (flagStyle == 4 || flagStyle == 6) {
            flagColors = [0x012169, Graphics.COLOR_WHITE, 0xC8102E, Graphics.COLOR_WHITE, 0x012169];
        } else if (flagStyle == 5) {
            flagColors = [Graphics.COLOR_DK_RED, Graphics.COLOR_YELLOW, Graphics.COLOR_DK_RED];
        } else if (flagStyle == 7) {
            flagColors = [0xE40303, 0xFF8C00, 0xFFED00, 0x008026, 0x004DFF, 0x750787];
        }

        dc.setPenWidth(3);
        for (var stripe = 0; stripe < flagColors.size(); stripe++) {
            dc.setColor(flagColors[stripe], Graphics.COLOR_TRANSPARENT);
            var xStart = screenWidth * 0.2 + (screenWidth * 0.6 * stripe / flagColors.size());
            var xEnd = screenWidth * 0.2 + (screenWidth * 0.6 * (stripe + 1) / flagColors.size());
            dc.drawLine(xStart, screenHeight * 0.15, xEnd, screenHeight * 0.15);
        }
    }

    function drawBatteryIcon(dc as Dc, sizeW as Number, sizeH as Number, x as Number, y as Number, pct as Float) as Void {
        var width = sizeW;
        var height = sizeH;
        var borderWidth = 2;
        var plotWidth = 2;
        var plotHeight = 6;

        // Couleur selon niveau
        var fillColor = Colors.BATTERY_GOOD;
        if (pct <= 20) {
            fillColor = Colors.BATTERY_LOW;
        } else if (pct <= 50) {
            fillColor = Colors.BATTERY_MEDIUM;
        }

        // Contour du corps de la batterie
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
        dc.setPenWidth(borderWidth);
        dc.drawRoundedRectangle(x, y, width, height, 2);

        // Petite borne (+) à droite
        dc.fillRectangle(x + width, y + (height - plotHeight) / 2, plotWidth, plotHeight);

        // Remplissage proportionnel au %
        var innerPadding = borderWidth + 1;
        var innerWidth = width - (innerPadding * 2);
        var fillWidth = (innerWidth * (pct / 100.0)).toNumber();

        dc.setColor(fillColor, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(x + innerPadding, y + innerPadding, fillWidth, height - (innerPadding * 2));
    }

    function onHide() as Void {
        
    }

    function onExitSleep() as Void {
    }

    function onEnterSleep() as Void {
    }

    function isNightTime() as Boolean {
        var location = getLocationOrDefault();
        var now = Time.now();

        var sunrise = Weather.getSunrise(location, now);
        var sunset = Weather.getSunset(location, now);

        if (sunrise == null || sunset == null) {
            return false;
        }

        return (now.lessThan(sunrise) || now.greaterThan(sunset));
    }

    function mapConditionToIcon(condition as Number, isNight as Boolean) as ResourceId {
        switch (condition) {
            case Weather.CONDITION_CLEAR:
            case Weather.CONDITION_FAIR:
                return isNight ? Rez.Drawables.WeatherNight : Rez.Drawables.WeatherSun;

            case Weather.CONDITION_PARTLY_CLOUDY:
            case Weather.CONDITION_MOSTLY_CLOUDY:
                return isNight ? Rez.Drawables.WeatherNightCloud : Rez.Drawables.WeatherSunCloud;

            case Weather.CONDITION_CLOUDY:
                return Rez.Drawables.WeatherCloud;

            case Weather.CONDITION_RAIN:
            case Weather.CONDITION_LIGHT_RAIN:
            case Weather.CONDITION_HEAVY_RAIN:
            case Weather.CONDITION_SCATTERED_SHOWERS:
                return Rez.Drawables.WeatherRain;

            case Weather.CONDITION_THUNDERSTORMS:
            case Weather.CONDITION_SCATTERED_THUNDERSTORMS:
                return Rez.Drawables.WeatherStorm;

            default:
                return Rez.Drawables.WeatherCloud; // fallback générique
        }
    }

    function timeToFraction(moment as Time.Moment) as Float {
        var info = Gregorian.info(moment, Time.FORMAT_SHORT);
        return (info.hour * 60 + info.min).toFloat() / (24 * 60);
    }

    function angleForFraction(fraction as Float) as Float {
        return GAUGE_START_ANGLE + fraction * (GAUGE_END_ANGLE - GAUGE_START_ANGLE);
    }

    function drawSunGauge(dc as Dc) as Void {
        
        var location = getLocationOrDefault();
        var now = Time.now();

        var sunrise = Weather.getSunrise(location, now);
        var sunset = Weather.getSunset(location, now);

        if (sunrise == null || sunset == null) {
            return;
        }

        var width = dc.getWidth();
        var height = dc.getHeight();
        var centerX = width / 2;
        var centerY = height / 2;
        var radius = width / 2 -1 ;

        var paddingLabel = (width >= 300) ? 40 : 24;
        var paddingGauge = (width >= 300) ? 0 : 0;
        var sizeDot = (width >= 300) ? 7 : 3;

        var nowFrac = timeToFraction(now);
        var sunriseFrac = timeToFraction(sunrise);
        var sunsetFrac = timeToFraction(sunset);

        var sunriseAngle = angleForFraction(sunriseFrac);
        var sunsetAngle = angleForFraction(sunsetFrac);

        dc.setPenWidth(sizeDot);

        // Segment nuit (avant le lever)
        dc.setColor(Colors.NIGHT_BLUE, Graphics.COLOR_TRANSPARENT);
        dc.drawArc(centerX, centerY, radius - paddingGauge, Graphics.ARC_COUNTER_CLOCKWISE, GAUGE_START_ANGLE, sunriseAngle);

        // Segment jour
        dc.setColor(Colors.DAY_YELLOW, Graphics.COLOR_TRANSPARENT);
        dc.drawArc(centerX, centerY, radius - paddingGauge, Graphics.ARC_COUNTER_CLOCKWISE, sunriseAngle, sunsetAngle);

        // Segment nuit (après le coucher)
        dc.setColor(Colors.NIGHT_BLUE, Graphics.COLOR_TRANSPARENT);
        dc.drawArc(centerX, centerY, radius - paddingGauge, Graphics.ARC_COUNTER_CLOCKWISE, sunsetAngle, GAUGE_END_ANGLE);

        // Point représentant l'heure actuelle
        var nowAngleRad = Math.toRadians(angleForFraction(nowFrac));
        var dotX = centerX + ((radius - paddingGauge) * Math.cos(nowAngleRad)).toNumber();
        var dotY = centerY - ((radius - paddingGauge) * Math.sin(nowAngleRad)).toNumber();

        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
        dc.fillCircle(dotX, dotY, sizeDot);

        // Label du prochain événement solaire
        var isDaytime = (nowFrac >= sunriseFrac && nowFrac < sunsetFrac);
        var nextEvent;

        if (isDaytime) {
            nextEvent = sunset;

        } else if (nowFrac < sunriseFrac) {
            nextEvent = sunrise;

        } else {
            // après le coucher : prochain lever = demain
            var tomorrow = now.add(new Time.Duration(24 * 60 * 60));
            nextEvent = Weather.getSunrise(location, tomorrow);

        }

        if (nextEvent != null) {
            var eventInfo = Gregorian.info(nextEvent, Time.FORMAT_SHORT);
            var eventTimeStr = eventInfo.hour.format("%02d") + ":" + eventInfo.min.format("%02d");

            dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
            dc.drawText(centerX, height - paddingLabel, Graphics.FONT_XTINY, eventTimeStr, Graphics.TEXT_JUSTIFY_CENTER);
        }
    }

    function getLocationOrDefault() as Position.Location {
        var activityInfo = Activity.getActivityInfo();

        if (activityInfo != null && activityInfo.currentLocation != null) {
            return activityInfo.currentLocation;
        }

        // Fallback : Paris, France
        return new Position.Location({
            :latitude => 48.8566,
            :longitude => 2.3522,
            :format => :degrees
        });
    }

    function computeDelta(sgvData as Array<Dictionary>, currentSgv as Number) as Number? {
        var curr_time = Time.now().value().toLong() * (1000 as Long);
        var targetTime = curr_time - (10 * 60 * 1000);

        var bestDiff = null;
        var bestValue = null;

        for (var i = 0; i < sgvData.size(); i++) {
            var ts = sgvData[i].get("date") as Number;
            var val = sgvData[i].get("sgv") as Number;

            if (ts == null || val == null) {
                continue;
            }

            var diff = (ts - targetTime).abs();

            if (bestDiff == null || diff < bestDiff) {
                bestDiff = diff;
                bestValue = val;
            }
        }

        // Tolérance : si la mesure la plus proche est à plus de 5 minutes
        // de la cible (10min), on considère la donnée trop imprécise
        if (bestValue == null || bestDiff > (5 * 60 * 1000)) {
            return null;
        }

        return currentSgv - bestValue;
    }
}
