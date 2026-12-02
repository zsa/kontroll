# Mic indicator

A key turns red whenever any app is using your microphone, and your normal lighting
comes back when the app lets go of it.

It answers "is my mic live?" without looking for a menu bar dot or a taskbar icon.

## Files

| File | For | Tested |
|---|---|---|
| `mic-light.lua` | macOS ([Hammerspoon](https://www.hammerspoon.org) 1) | Yes: Voyager and Moonlander, macOS, Kontroll 2.0.0 |
| `mic-light.ps1` | Windows (PowerShell) | Not yet |
| `mic-light` | Linux (bash, with PipeWire or PulseAudio) | Not yet |

If you try one of the untested versions, corrections are welcome.

## Requirements

- A Voyager or Moonlander. The script sets RGB LEDs, which Kontroll can't do on the
  ErgoDox EZ.
- Kontroll 2.0 or later. On Linux, install the udev rules first (see
  [Prerequisites](../../README.md#prerequisites)).
- macOS: Hammerspoon 1 (0.9.92 or later). Hammerspoon 2 uses JavaScript instead of
  Lua, so this script won't run in it.
- Linux: the `pactl` command. On Ubuntu and Debian it's in `pulseaudio-utils`, which
  works with PipeWire too.

## One thing to know first

You can't light one key and keep your normal lighting on the rest. Setting any LED
switches the keyboard to its API lighting mode, and every key the script hasn't set
goes dark. So while the mic is on, you see one red key on a dark keyboard.

To turn the whole keyboard red instead, each script has a commented-out line that
uses `set-rgb-all`.

## Settings

All three scripts start with the same settings:

| Setting | Default | What it does |
|---|---|---|
| `KONTROLL` | (varies) | Full path to Kontroll |
| `LED` | `17` | The key to light, by its LED number |
| `COLOR` | `ff0000` | A hex code without `#` |
| `RELIGHT` | `10` | Seconds between re-lighting the key while the mic is on (see below) |

## Set it up

### macOS

1. Find Kontroll's full path with `which kontroll`. Hammerspoon doesn't use your
   shell's `PATH` or understand `~`.
2. Open Hammerspoon's config (menu bar icon, then **Open Config**) and add
   `mic-light.lua` to the end of `init.lua`.
3. Change the settings at the top, then choose **Reload Config**.

To test it, start a recording in Voice Memos. The key turns red within a second or
two, and goes back when you stop.

The script reads the flag macOS keeps for each audio device that says whether any
app is using it, so it needs no microphone permission.

### Windows

Save `mic-light.ps1` in a folder of its own, such as
`%LOCALAPPDATA%\kb-recipes`, and change the settings at the top (`$Kontroll` only if
`kontroll.exe` isn't in `%USERPROFILE%\kontroll` or on your `PATH`). Then run it:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File "$env:LOCALAPPDATA\kb-recipes\mic-light.ps1"
```

It checks the registry every 1.5 seconds, where Windows records which apps are
using the microphone.

### Linux

Save `mic-light` as `~/.local/bin/mic-light`, change the settings at the top, and
run it:

```bash
chmod +x ~/.local/bin/mic-light
~/.local/bin/mic-light
```

It uses `pactl subscribe` to hear about recording streams as they start and stop.
Streams that record from a "monitor" source (what your speakers play, which is what
screen recorders use) don't count.

## Good to know

- **A muted call still counts.** Most call apps keep the mic open when you mute
  yourself. The light shows that an app can hear you, not that you're unmuted.
- **On a Mac, only one program can have the keyboard open at a time.** While Keymapp
  is connected to the keyboard, Kontroll fails with "exclusive access and device
  already open". If another Kontroll command is running at that moment, the
  Hammerspoon script tries again, for up to two seconds.
- **It re-lights the key every 10 seconds while the mic is on.** `restore-rgb-leds`
  from any other script turns the key off too, and this brings it back.
- **On a Mac, a headset may count while it's only playing sound.** macOS tracks each
  device as a whole.

## More

The full walkthrough, including how to start the Windows and Linux scripts at
login, is at
[writewithout.ink/recipes/mic-indicator](https://writewithout.ink/recipes/mic-indicator/).
To find a key's LED number, there's a clickable
[LED index map](https://writewithout.ink/tools/led-map/).
