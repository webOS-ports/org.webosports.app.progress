Progress
========

Summary
-------
The shared LuneOS progress dashboard: a notification-list row driven by a JSON state file.

The Summary line above is read by webos_modules_init (webOS.cmake) as the
project summary, and configure stops without it: keep the heading and keep it
to one line.

A shared **progress dashboard** for LuneOS: one entry in the notification list
that shows how far a background job — a download, an install — has got, and goes
away when it is done, has failed, or the process behind it is gone. It looks and
behaves like the system's own notification rows (icon, title, detail line and a
bar), the same way Waydroid shows its Android download.

It is **generic**: the app itself knows nothing about any particular job. A job
launches it with the path of a JSON *state file* it keeps current, and the
dashboard renders whatever that file says. One installed app serves every job
(the Widevine CDM installer and Waydroid's Android download are the first
users).

Launching it
------------

    luna-send -n 1 luna://com.webos.applicationManager/launch \
      '{"id":"org.webosports.app.progress",
        "params":{"state":"/run/<your-job>/progress.json"}}'

The state file
--------------

The job rewrites the file **whole** on every update (write a temp file and
`rename()` it over the old one, so a reader never sees half of one). Fields:

| field          | meaning                                                      |
|----------------|--------------------------------------------------------------|
| `state`        | `active`, `done`, or `failed` (the dashboard closes on the last two) |
| `title`        | the job's name, e.g. `Downloading Android`                   |
| `detail`       | optional line under the title; auto-derived from the bytes if absent |
| `percent`      | 0–100, or `-1`/absent for an indeterminate (sweeping) bar    |
| `received`     | bytes done so far (optional)                                 |
| `total`        | bytes expected (optional)                                    |
| `icon`         | optional icon path, overriding the app's default download icon |
| `launchId`     | optional app id; when set the row is tappable and opens it   |
| `launchParams` | optional params object for that launch                       |
| `pid`          | the job's pid; the dashboard closes itself if that process is gone |

Several jobs can run at once: each state file gets an entry of its own, and the
app ends with the last of them.

How it is built
---------------

The dashboard UI lives in `LuneOS.Components.ProgressDashboard`
(luneos-components); this app is only the window host. A launched app's primary
window is always a card, so the primary window here is never shown — it exists
only to hold the app — and the dashboard is a *secondary*
`_WEBOS_WINDOW_TYPE_FLOATING` window, which the card shell docks into the
notification list. This is the sound recorder's `RecordingDashboard` pattern,
without a card.

Licence
-------

GPL-3.0-only. See [COPYING](COPYING).
