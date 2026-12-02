# Focus timer

A row of keys fills in, one key at a time, over a focus session. When the session
ends, the whole keyboard flashes green three times and your normal lighting comes
back.

It's a timer you can see out of the corner of your eye, without a window or a menu
bar icon to check.

## Files

| File | For | Tested |
|---|---|---|
| `kb-focus` | macOS (bash) | Yes: Voyager and Moonlander, macOS, Kontroll 2.0.0 |
| `kb-focus` | Linux (bash) | Not yet |
| `kb-focus.ps1` | Windows (PowerShell) | Not yet |
| `kb-focus.ahk` | Windows, a hotkey for `kb-focus.ps1` ([AutoHotkey](https://www.autohotkey.com) v2) | Not yet |

If you try one of the untested versions, corrections are welcome.

## Requirements

- A Voyager or Moonlander. The script sets RGB LEDs, which Kontroll can't do on the
  ErgoDox EZ.
- Kontroll 2.0 or later. On Linux, install the udev rules first (see
  [Prerequisites](../../README.md#prerequisites)).

## Set it up (macOS and Linux)

1. Save `kb-focus` in a folder you keep scripts in, such as `~/bin`.
2. Open it and change the settings at the top:

   ```bash
   KONTROLL="/usr/local/bin/kontroll"      # from `which kontroll`
   LEDS=(0 1 2 3 4 5 26 27 28 29 30 31)    # Voyager top row
   ```

   Use the full path to Kontroll: launchers and keyboard shortcuts don't see your
   shell's `PATH`. `LEDS` is the keys to fill, in order. The top rows, left to
   right, are:

   | Keyboard | Top row |
   |---|---|
   | Voyager | `0 1 2 3 4 5 26 27 28 29 30 31` |
   | Moonlander | `0 1 2 3 4 5 6 36 37 38 39 40 41 42` |

   Any keys work, in any order.

3. Make it runnable and try a one-minute session:

   ```bash
   chmod +x ~/bin/kb-focus
   ~/bin/kb-focus 1
   ```

## Use it

```bash
kb-focus 25     # start a 25-minute session
kb-focus stop   # stop the session and restore the lighting
```

Starting a new session stops the old one first, so two timers never fight over the
same keys.

The script runs for the whole session. To start it from a launcher that waits for
its scripts to finish, run it in the background:

```bash
nohup "$HOME/bin/kb-focus" 25 > /dev/null 2>&1 &
```

## Windows

Save `kb-focus.ps1` in your user folder, and change `$Leds` at the top. It finds
`kontroll.exe` in `%USERPROFILE%\kontroll` or on your `PATH`; if yours is
somewhere else, change `$Kontroll` too. Then:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File "$HOME\kb-focus.ps1" 1
```

`kb-focus.ahk` adds a hotkey, Ctrl+Alt+Shift+F, that asks for a length and starts
the timer with no window.

## Settings

| Setting | Default | What it does |
|---|---|---|
| `FILL` | `ff6a00` | Color for time that has passed |
| `EMPTY` | `1a1a1a` | Color for time still to go |
| `DONE` | `00c853` | Color of the flash at the end |
| `REPAINT` | `15` | Seconds between repaints of the whole row (see below) |

Colors are hex codes without `#`. The PowerShell script has the same settings, as
`$Fill`, `$Empty`, `$Done` and `$Repaint`.

## Good to know

- **The rest of the keyboard goes dark.** Setting any LED switches the keyboard to
  its API lighting mode, so keys the script hasn't set turn off. Your normal
  lighting comes back at the end.
- **On a Mac, only one program can have the keyboard open at a time.** While Keymapp
  is connected to the keyboard, Kontroll fails with "exclusive access and device
  already open". If another Kontroll command is running at that moment, the bash
  script waits and tries again, for up to two seconds.
- **It repaints the row every 15 seconds.** `restore-rgb-leds` from any other script
  wipes the row too, and the repaint brings it back. A top row is 12 to 14 Kontroll
  calls, so repainting more often would tie up the keyboard.
- **It keeps time by the clock.** If the computer sleeps mid-session, the row
  catches up when it wakes.
- **Colors follow the keyboard's brightness.** On a dimmed keyboard, the grey for
  "time still to go" may not show. Try `333333`.

## More

The full walkthrough, with steps for starting it from Alfred, is at
[writewithout.ink/recipes/focus-timer](https://writewithout.ink/recipes/focus-timer/).
To find LED numbers for other keys, there's a clickable
[LED index map](https://writewithout.ink/tools/led-map/).
