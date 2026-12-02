#Requires AutoHotkey v2.0
#SingleInstance Force

Kontroll := EnvGet("USERPROFILE") "\kontroll\kontroll.exe"   ; where you put kontroll.exe (or on your PATH)
; If kontroll.exe isn't where Kontroll says, use the first one on your PATH.
if !FileExist(Kontroll) {
    for dir in StrSplit(EnvGet("PATH"), ";") {
        dir := RTrim(Trim(dir, ' "'), "\")
        if (dir != "" && FileExist(dir "\kontroll.exe")) {
            Kontroll := dir "\kontroll.exe"
            break
        }
    }
}

Colors := Map("red", "ff0000", "orange", "ff6a00", "yellow", "ffd000", "green", "00c853",
    "teal", "00b3a6", "blue", "0050ff", "purple", "8a2be2", "pink", "ff4fa3",
    "white", "ffffff", "off", "000000")

RunKontroll(args) {
    try Run('"' Kontroll '" ' args, , "Hide")
    catch as e
        MsgBox "Couldn't run Kontroll at " Kontroll ":`n" e.Message
}

HexFor(name) {
    name := StrLower(LTrim(name, "#"))
    if Colors.Has(name)
        return Colors[name]
    return RegExMatch(name, "^[0-9a-f]{6}$") ? name : ""
}

KbCommand(text) {
    for part in StrSplit(text, ";") {
        words := StrSplit(Trim(RegExReplace(part, "\s+", " ")), " ")
        cmd := StrLower(words[1])
        if (cmd = "layer" && words.Length = 2 && IsInteger(words[2]))
            RunKontroll("set-layer --index " words[2])
        else if (cmd = "color" && words.Length = 2 && HexFor(words[2]) != "")
            RunKontroll("set-rgb-all --color " HexFor(words[2]))
        else if (cmd = "key" && words.Length = 3 && IsInteger(words[2]) && HexFor(words[3]) != "")
            RunKontroll("set-rgb --led " words[2] " --color " HexFor(words[3]))
        else if (cmd = "reset")
            RunKontroll("restore-rgb-leds")
        else if (cmd = "brighter")
            RunKontroll("increase-brightness")
        else if (cmd = "dimmer")
            RunKontroll("decrease-brightness")
        else if (cmd != "")
            MsgBox 'Not sure what "' Trim(part) '" means. Try layer 2, color red, key 12 blue or reset.'
    }
}

^!+k::   ; Ctrl+Alt+Shift+K opens the command box
{
    ib := InputBox("layer 2  ·  color red  ·  key 12 blue  ·  reset", "Keyboard", "w340 h90")
    if ib.Result = "OK"
        KbCommand(ib.Value)
}

; Scenes: one hotkey each. Change the shortcuts and commands to suit you.
^!+w::KbCommand("layer 1; dimmer")
^!+0::KbCommand("layer 0; reset")
