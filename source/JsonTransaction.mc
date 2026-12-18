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
using Toybox.Background;
using Toybox.System as Sys;
import Toybox.Lang;
import Toybox.PersistedContent;
import Toybox.Application;

(:background)
class JsonTransaction extends Toybox.System.ServiceDelegate {

	function initialize() {
		Sys.ServiceDelegate.initialize();
	}
	
function onTemporalEvent() {
    try {
        var valuesInScreen = Properties.getValue("valuesInScreen");
	    var ip = Properties.getValue("serverIp");
	    var port = Properties.getValue("serverPort");
	    var url = "http://" + ip + ":" + port + "/sgv.json?brief_mode=Y&count=" + valuesInScreen;
	    makeRequest(url);
    } catch (ex) {
        System.println("Erreur onTemporalEvent : " + ex.getErrorMessage());
        ex.printStackTrace();
        Background.exit({"httpErrorCode" => -1});
    }
}

    function onReceive(responseCode as Number, data as Null or Dictionary or String or PersistedContent.Iterator) as Void {
        if (responseCode == 200 && data != null) {
            Background.exit(data);
        } else {
            System.println("Response: " + responseCode);
            Background.exit({"httpErrorCode" => responseCode});
        }
    }

    function makeRequest(url as String) as Void {
        var options = {
            :method => Communications.HTTP_REQUEST_METHOD_GET,
            :responseType => Communications.HTTP_RESPONSE_CONTENT_TYPE_JSON
        };

        try {
            Communications.makeWebRequest(url, {}, options, method(:onReceive));
        } catch (ex) {
            System.println("Erreur makeWebRequest : " + ex.getErrorMessage());
            ex.printStackTrace();
            Background.exit({"httpErrorCode" => -1});
        }
    }
}
