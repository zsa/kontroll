#Requires AutoHotkey v2.0
#SingleInstance Force

FocusTimer(arg) {
    script := EnvGet("USERPROFILE") "\kb-focus.ps1"   ; where you saved kb-focus.ps1
    Run('powershell.exe -NoProfile -ExecutionPolicy Bypass -File "' script '" ' arg, , "Hide")
}

^!+f::   ; Ctrl+Alt+Shift+F asks for a length, or "stop"
{
    ib := InputBox("Minutes, or stop", "Focus timer", "w240 h90", "25")
    if ib.Result != "OK"
        return
    arg := Trim(ib.Value)
    if RegExMatch(arg, "^\d+$") || arg = "stop"
        FocusTimer(arg)
    else
        MsgBox 'Type a number of minutes, or "stop".'
}
