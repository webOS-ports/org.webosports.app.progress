/*
 * (c) 2026 Herman van Hazendonk <github.com@herrie.org>
 *
 * This program is free software: you can redistribute it and/or modify it
 * under the terms of the GNU General Public License version 3, as published
 * by the Free Software Foundation.
 *
 * This program is distributed in the hope that it will be useful, but
 * WITHOUT ANY WARRANTY; without even the implied warranties of
 * MERCHANTABILITY, SATISFACTORY QUALITY, or FITNESS FOR A PARTICULAR
 * PURPOSE.  See the GNU General Public License for more details.
 *
 * You should have received a copy of the GNU General Public License along
 * with this program.  If not, see <http://www.gnu.org/licenses/>.
 */

import QtQuick 2.12

import Eos.Window 0.1
import LunaNext.Common 0.1
import LuneOS.Components 1.0
import LuneOS.Service 1.0
import LuneOS.System 1.0

/*
 * The shared progress dashboard: one entry in the notification list that shows
 * how far a background job has got, and goes away when it is done, has failed,
 * or its process is gone. Generic - any installer launches it with the path of
 * a JSON state file it keeps current (ProgressDashboard documents the shape):
 *
 *   luna-send -n 1 luna://com.webos.applicationManager/launch \
 *     '{"id":"org.webosports.app.progress",
 *       "params":{"state":"/run/<your-job>/progress.json"}}'
 *
 * A launched app's primary window is always a card (the card shell only takes
 * _WEBOS_WINDOW_TYPE_CARD surfaces, NotificationsMergedModel only takes
 * _WEBOS_WINDOW_TYPE_FLOATING ones). So the primary window here is never shown
 * - it exists only to hold the app - and the dashboard is a SECONDARY floating
 * window, which the shell docks into the notification list at LuneOS_dashheight.
 * This is the sound recorder's pattern (RecordingDashboard), without a card.
 */
WebOSWindow {
    id: appWindow

    property string stateFile: ""

    // Never mapped: no surface, so the card shell has no card to show.
    width: 1
    height: 1
    visible: false
    windowType: "_WEBOS_WINDOW_TYPE_CARD"
    color: "transparent"

    // The state file to watch is handed over as a launch parameter, so one
    // installed app serves every job (Widevine now, others later).
    LaunchParams {
        window: appWindow
        onLaunched: function(params) {
            if (params && params.state)
                appWindow.stateFile = params.state;
        }
    }

    // Tapping the row opens the job's own app, when its state file names one
    // (launchId/launchParams); the dashboard content has no luna-service, so
    // the launch is made here. Jobs that set no launchId get no tap.
    LunaService {
        id: service
        name: "org.webosports.app.progress"
    }

    WebOSWindow {
        id: dash

        width: Settings.displayWidth
        height: Units.gu(7)
        windowType: "_WEBOS_WINDOW_TYPE_FLOATING"
        color: "transparent"
        // Stay unmapped until the dashboard properties - and the job's icon -
        // are known. The shell reads LuneOS_icon (the notification-bar icon)
        // only when the surface first shows: map before the first state is read
        // and the bar gets our generic icon instead of the job's; map before
        // the dashboard properties are set and it is taken for a full card. So
        // show() runs once, from the first state the content reads.
        visible: false
        property bool _shown: false

        function show(iconUrl) {
            if (_shown)
                return;
            _shown = true;
            dash.setWindowProperty("LuneOS_window", "dashboard");
            dash.setWindowProperty("LuneOS_metrics", "units");
            dash.setWindowProperty("LuneOS_dashheight", "7");
            dash.setWindowProperty("LuneOS_icon",
                iconUrl && iconUrl !== "" ? iconUrl
                                          : Qt.resolvedUrl("../icon.png").toString());
            dash.visible = true;
        }

        ProgressDashboard {
            anchors.fill: parent
            stateFile: appWindow.stateFile
            defaultIcon: Qt.resolvedUrl("../icon.png")
            // The first state read sets jobIcon (the job's icon, or defaultIcon)
            // - that is when the window maps, so the shell takes the job's icon.
            onJobIconChanged: dash.show(String(jobIcon))
            onFinished: Qt.quit()
            onTapped: {
                if (launchId !== "")
                    service.call("luna://com.webos.applicationManager/launch",
                                 JSON.stringify({ "id": launchId, "params": launchParams }),
                                 undefined, undefined);
            }
        }
    }
}
