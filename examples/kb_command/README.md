# A `kb` command

Short commands for the things you ask Kontroll to do most, from a launcher or a
terminal:

| Type this | What happens |
|---|---|
| `kb layer 2` | Switches to layer 2. Layers count from 0. |
| `kb layer nav` | Switches to a layer by a name you choose. |
| `kb color red` | Sets every key to one color: a name, or a hex code like `ff6a00`. |
| `kb key 12 blue` | Sets one key, by its LED number. |
| `kb reset` | Puts your normal lighting back. |
| `kb brighter`, `kb dimmer` | Changes the brightness by one step. |

Join commands with a semicolon to run them together: `kb layer 1; dimmer`. Put that
on a hotkey and you have a scene.

## Files

| File | For | Tested |
|---|---|---|
| `kb.zsh` | macOS: the script inside an [Alfred](https://www.alfredapp.com) workflow | Yes: Voyager and Moonlander, macOS, Kontroll 2.0.0 |
| `kb.ahk` | Windows ([AutoHotkey](https://www.autohotkey.com) v2) | Not yet |
| `kb` | Linux (bash) | Not yet |

If you try one of the untested versions, corrections are welcome.

## Requirements

- A ZSA keyboard. Layers work on the Voyager, Moonlander and ErgoDox EZ. Colors
  work on the Voyager and Moonlander.
- Kontroll 2.0 or later. On Linux, install the udev rules first (see
  [Prerequisites](../../README.md#prerequisites)).

## Set it up

### macOS, with Alfred

Workflows need Alfred's Powerpack.

1. Download the ready-made workflow from
   [writewithout.ink/recipes/alfred-workflow](https://writewithout.ink/recipes/alfred-workflow/)
   and double-click it.
2. In the sheet that opens, paste Kontroll's full path (from `which kontroll`) into
   **Kontroll path**. Alfred runs workflows without your shell's `PATH`.
3. Optionally, fill in **Layer names**, like `base=0 nav=1 symbols=2`.
4. Click **Import**, then type `kb layer 1` in Alfred. A notification says what
   happened, or shows Kontroll's error.

`kb.zsh` is the workflow's whole script, so you can read it before you import
anything. The workflow is a Keyword connected to a Run Script (`/bin/zsh`, with the
typed text as `$1`) and a notification. The script reads two workflow variables,
`kontroll_path` and `layer_names`.

### Windows

Save `kb.ahk` and double-click the file. It finds `kontroll.exe` in
`%USERPROFILE%\kontroll` or on your `PATH`; if yours is somewhere else, change
`Kontroll` at the top first. Ctrl+Alt+Shift+K opens a box to type a command in, and the
last two lines are example scenes with their own hotkeys. This version takes layer
numbers only, not names.

### Linux

Save `kb` as `~/.local/bin/kb` and change `KONTROLL` and `LAYER_NAMES` at the top.

```bash
chmod +x ~/.local/bin/kb
kb layer 1
kb --ask     # asks for a command in a small dialog, for a keyboard shortcut
```

`kb --ask` uses the first of zenity, kdialog, fuzzel, wofi or rofi that it finds.

## Good to know

- **Switching layers this way turns off every other layer.** `set-layer` moves to
  the layer, so momentary layers you're holding are released.
- **Colors take over the whole keyboard.** Setting any LED switches the keyboard to
  its API lighting mode, so keys you haven't set go dark, and your layer colors
  from Oryx don't show until `kb reset`. If you use colors to see which layer
  you're on, put `reset` in scenes that switch layers: `layer 1; reset`.
- **Colors follow the keyboard's brightness.**
- **On a Mac, only one program can have the keyboard open at a time.** While Keymapp
  is connected to the keyboard, Kontroll fails with "exclusive access and device
  already open", so you can't use this and Smart Layers at the same time.

## More

The full walkthrough, with scenes and keyboard shortcuts, is at
[writewithout.ink/recipes/alfred-workflow](https://writewithout.ink/recipes/alfred-workflow/).
To find a key's LED number, there's a clickable
[LED index map](https://writewithout.ink/tools/led-map/).
