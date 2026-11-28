project(org.webosports.app.progress)
cmake_minimum_required(VERSION 3.5)

include(webOS/webOS)
webos_modules_init(1 0 0 QUALIFIER RC3)
webos_component(1 0 0)

set(APP_DIR ${WEBOS_INSTALL_WEBOS_APPLICATIONSDIR}/org.webosports.app.progress)

# Pure QML app: install the payload, nothing to compile. The UI itself is
# LuneOS.Components.ProgressDashboard (from luneos-components); this app only
# gives it the floating window the card shell docks into the notification list.
install(DIRECTORY qml DESTINATION ${APP_DIR})
install(FILES appinfo.json icon.png DESTINATION ${APP_DIR})
