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
import Toybox.Lang;
import Toybox.WatchUi;
import Toybox.System;
using Toybox.Background;
import Toybox.PersistedContent;

class YourSugarInRangeApp extends Application.AppBase {


    private var dataChanged as Number?;
    private var httpErrorCode as Number?;
    private var wasTempEvent = false;
    private var sgvData as Array<Dictionary<String, Object> > = [] as Array<Dictionary<String, Object>>;

    function getWasTempEvent() as Boolean {
        if (wasTempEvent) {
            wasTempEvent = false;
            return true;
        } else {
            return false;
        }
    }

    function getSgvData() as Array<Dictionary> {
        return sgvData;
    }

    function getHttpErrorCode() as Number? {
        if (sgvData.size() == 0) {
            return httpErrorCode;
        }
        return null;
    }

    function initialize() {
        AppBase.initialize();
    }

    function onStart(state as Dictionary?) as Void {
        var dataTmp = Storage.getValue("sgvData");
        var flag = Storage.getValue("dataChanged");

        if (dataTmp != null) {
            sgvData = dataTmp;
        }
        if (flag != null) {
            dataChanged = flag;
        }

    }

    function onStop(state as Dictionary?) as Void {
    }

    function getInitialView() {
        if(Toybox.System has :ServiceDelegate) {
    		Background.registerForTemporalEvent(new Time.Duration(5 * 60));
    	} else {
    		System.println("****background not available on this device****");
    	}

        return [new YourSugarInRangeView()];
    }

    function getServiceDelegate(){
        return [new JsonTransaction()];
    }

    function onBackgroundData(data as Application.PersistableType) as Void {

        if (data != null) {
            if (data instanceof Dictionary && (data as Dictionary).hasKey("httpErrorCode")) {
                httpErrorCode = (data as Dictionary).get("httpErrorCode") as Number;
            } else {
                httpErrorCode = null;

                if (data instanceof Array) {
                    var newData = data as Array<Dictionary>;

                    // On ne remplace les données que si la réponse contient
                    // au moins une mesure valide (avec la clé "sgv")
                    if (newData.size() != 0 && newData[0].hasKey("sgv")) {
                        sgvData = newData;
                        dataChanged = newData[0].get("date") as Number;
                        Storage.setValue("sgvData", sgvData);
                        Storage.setValue("dataChanged", dataChanged);
                    }
                }
            }
            // sinon : on garde silencieusement les anciennes sgvData/dataChanged
        }
        // si data == null (échec réseau/timeout) : on garde aussi les anciennes données

        wasTempEvent = true;
        WatchUi.requestUpdate();
    }

    function onSettingsChanged() as Void {
        Properties.setValue("maxGoodSgv", Properties.getValue("maxGoodSgvSetting").toNumber());
        Properties.setValue("minGoodSgv", Properties.getValue("minGoodSgvSetting").toNumber());

        wasTempEvent = true;
        WatchUi.requestUpdate();
    }
}

function getApp() as YourSugarInRangeApp {
    return Application.getApp() as YourSugarInRangeApp;
}
