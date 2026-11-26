#NoEnv
#SingleInstance Force
SendMode Input
SetBatchLines, -1
CoordMode, Pixel, Windows

global Fishing := false
global CastTime := 1000

; Load saved cast time
IniRead, CastTime, Settings.ini, Fishing, CastTime, 1000

; ==========================
; F8 - Record Cast Time
; ==========================
F8::
ToolTip, Hold LEFT MOUSE for your desired cast power...
Sleep 500

KeyWait, LButton, D
StartTime := A_TickCount

KeyWait, LButton

CastTime := A_TickCount - StartTime

IniWrite, %CastTime%, Settings.ini, Fishing, CastTime

ToolTip, Cast time saved: %CastTime% ms
Sleep 1500
ToolTip
return

; ==========================
; F10 - Start/Stop Fishing
; ==========================
F10::
Fishing := !Fishing
if (Fishing) {
ToolTip, Fishing Started
SetTimer, RemoveToolTip, -1000
SetTimer, FishingLoop, 100 ; Run loop
} else {
ToolTip, Fishing Stopped
SetTimer, RemoveToolTip, -1000
SetTimer, FishingLoop, Off
}
return

; ==========================
; F11 - Emergency Stop
; ==========================
F11::
Fishing := false
SetTimer, FishingLoop, Off
ToolTip, Fishing Stopped
SetTimer, RemoveToolTip, -1000
return

RemoveToolTip:
ToolTip
return

; ==========================
; Fishing Loop
; ==========================
; Find Roblox window by executable and class
    if (!WinExist("ahk_exe RobloxPlayerBeta.exe")) {
        ToolTip, Error: Roblox is not running., 5, 5
        Sleep, 2000
        ToolTip
        return
    }
    
    WinGet, previousWindow, ID, A
    
    WinActivate, ahk_exe RobloxPlayerBeta.exe
    Sleep, 100  

FishingLoop:
if (!Fishing)
return

; Cast rod
Send {LButton Down}
Sleep %CastTime%
Send {LButton Up}

; Wait for fish
Loop {
if (!Fishing)
return
if (FishDetected())
break
Sleep 50
}

; Reel fish in
Loop {
if (!Fishing)
return
if (!FishDetected())
break
Click
Sleep 50
}

; Small delay before next cast
Sleep 5000
return

; ==========================
; Fish Detection Function
; ==========================
FishDetected() {
PixelGetColor, c, 386, 542, RGB
if (c = 0x8048E4)
return true

PixelGetColor, c, 376, 544, RGB  
if (c = 0x58376B)  
    return true  

PixelGetColor, c, 509, 552, RGB  
if (c = 0x38206B)  
    return true  

PixelGetColor, c, 473, 547, RGB  
if (c = 0x1C0D3C)  
    return true  

return false  
}