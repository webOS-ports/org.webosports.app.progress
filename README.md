# org.webosports.app.progress

A shared **progress dashboard** for LuneOS: one entry in the notification list
that shows how far a background job — a download, an install — has got, and goes
away when it is done, has failed, or the process behind it is gone. It looks and
behaves like the system's own notification rows (icon, title, detail line and a
bar), the same way Waydroid shows its Android download.

It is **generic**: the app itself knows nothing about any particular job. A job
launches it with the path of a JSON *state file* it keeps current, and the
dashboard renders whatever that file says. One installed app serves every job
(the Widevine CDM installer is the first user; HP Palm Mojo / PDK frameworks can
follow).

## Launching it

```sh
luna-send -n 1 luna://com.webos.applicationManager/launch \
  '{"id":"org.webosports.app.progress",
    "params":{"state":"/run/<your-job>/progress.json"}}'
```

## The state file

The job rewrites the file **whole** on every update (write a temp file and
`rename()` it over the old one, so a reader never sees half of one). Fields:

| field      | meaning                                                        |
|------------|----------------------------------------------------------------|
| `state`    | `active`, `done`, or `failed` (the dashboard closes on the last two) |
| `title`    | the job's name, e.g. `Streaming DRM (Widevine)`                |
| `detail`   | optional line under the title; auto-derived from the bytes if absent |
| `percent`  | 0–100, or `-1`/absent for an indeterminate (sweeping) bar      |
| `received` | bytes done so far (optional)                                   |
| `total`    | bytes expected (optional)                                      |
| `icon`     | optional icon path, overriding the app's default download icon |
| `pid`      | the job's pid; the dashboard closes itself if that process is gone |

## How it is built

The dashboard UI lives in `LuneOS.Components.ProgressDashboard`
([luneos-components](https://github.com/webOS-ports/luneos-components)); this
app is only the window host. A launched app's primary window is always a card,
so the primary window here is never shown — it exists only to hold the app — and
the dashboard is a *secondary* `_WEBOS_WINDOW_TYPE_FLOATING` window, which the
card shell docks into the notification list. This is the sound recorder's
`RecordingDashboard` pattern, without a card.

## Licence

GPL-3.0-only. See [COPYING](COPYING).
