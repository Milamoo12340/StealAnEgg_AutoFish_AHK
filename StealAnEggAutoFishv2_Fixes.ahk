; ==============================================================================
;  Fishing macro (fixed)  -  AutoHotkey v1.1
;
;  Why yours stopped after one cycle:
;   After a catch, a popup shows what you caught and clicks are ignored until the
;   "Hold to Cast" button is back. The old script cast during that popup, the cast
;   was ignored, and then it waited forever for a fish that never came.
;
;  Now it waits for the "Hold to Cast" button before every cast, times out if
;   nothing bites, and re-casts.
;
;  SETUP: keep HoldToCast.png in the same folder as this script.
;  F8  record cast time (hold left mouse for the power you want, then release)
;  F9  test: shows whether the button and the fish bar are being detected
;  F10 start / stop fishing          F11 emergency stop (works in any window)
;  Only runs while Roblox is the active window.
; ==============================================================================
#NoEnv
#SingleInstance Force
#MaxThreadsPerHotkey 2
SendMode Input
SetBatchLines, -1
CoordMode, Pixel, Client
CoordMode, Mouse, Client

global RobloxWin := "ahk_exe RobloxPlayerBeta.exe"
global IniFile := A_ScriptDir "\Settings.ini"
global ReadyImg := A_ScriptDir "\HoldToCast.png"
global Fishing := false
global CastTime := 1000
global FallbackWait := 3500
global BiteTimeout := 30000
global PixTol := 10
global ImgTol := 30
global ReadyX := ""
global ReadyY := ""

IniRead, CastTime, %IniFile%, Fishing, CastTime, 1000
IniRead, FallbackWait, %IniFile%, Fishing, FallbackWait, 3500
IniRead, BiteTimeout, %IniFile%, Fishing, BiteTimeout, 30000

#IfWinActive ahk_exe RobloxPlayerBeta.exe

F8::
    Tip("Hold LEFT MOUSE for the cast power you want, then release...", 0)
    KeyWait, LButton, D T15
    if (ErrorLevel) {
        Tip("No click detected - cancelled")
        return
    }
    start := A_TickCount
    KeyWait, LButton
    CastTime := A_TickCount - start
    IniWrite, %CastTime%, %IniFile%, Fishing, CastTime
    Tip("Cast time saved: " CastTime " ms")
return

F9::
    Tip("Hold to Cast button: " (ReadyDetected() ? "FOUND" : "not found") "    Fish bar: " (FishDetected() ? "YES" : "no"), 3000)
return

F10::
    Fishing := !Fishing
    if (!Fishing) {
        Send {LButton Up}
        Tip("Fishing stopped")
        return
    }
    Tip("Fishing started")
    FishLoop()
    Send {LButton Up}
    Tip("Fishing stopped")
return

#IfWinActive

F11::
    Fishing := false
    Send {LButton Up}
    Tip("Fishing stopped (F11)")
return

RemoveTip:
    ToolTip
return

; ------------------------------------------------------------------------------
FishLoop() {
    global Fishing, CastTime, FallbackWait, BiteTimeout, RobloxWin
    casts := 0
    while (Fishing) {
        if (!WinActive(RobloxWin)) {
            Tip("Roblox lost focus - stopping")
            Fishing := false
            break
        }

        ; 1. wait until the catch popup is gone and "Hold to Cast" is showing
        if (!WaitReady(20000)) {
            if (!Fishing)
                break
            Tip("Cast button not found - waiting " FallbackWait " ms instead")
            SleepCheck(FallbackWait)
        }
        if (!Fishing)
            break

        ; 2. cast
        Send {LButton Down}
        SleepCheck(CastTime)
        Send {LButton Up}
        casts++
        Tip("Cast #" casts, 800)

        ; 3. wait for a bite; if nothing bites, go round and cast again
        if (!WaitFish(BiteTimeout))
            continue

        ; 4. reel in until the fish bar has been gone for a moment
        miss := 0
        while (Fishing && miss < 10) {
            if (FishDetected()) {
                miss := 0
                Click
                Sleep, 15
            } else {
                miss++
                Sleep, 30
            }
        }
        ; back to step 1, which waits for the catch popup to clear
    }
}

WaitReady(timeoutMs) {
    global Fishing, ReadyImg
    if (!FileExist(ReadyImg))
        return false
    endAt := A_TickCount + timeoutMs
    while (Fishing && A_TickCount < endAt) {
        if (ReadyDetected())
            return true
        Sleep, 80
    }
    return false
}

WaitFish(timeoutMs) {
    global Fishing
    endAt := A_TickCount + timeoutMs
    while (Fishing && A_TickCount < endAt) {
        if (FishDetected())
            return true
        Sleep, 20
    }
    return false
}

SleepCheck(ms) {
    global Fishing
    endAt := A_TickCount + ms
    while (Fishing && A_TickCount < endAt)
        Sleep, 20
}

ReadyDetected() {
    global ReadyImg, ImgTol, ReadyX, ReadyY, RobloxWin
    if (!FileExist(ReadyImg))
        return false
    if (ReadyX != "") {
        x1 := Max(0, ReadyX - 25)
        y1 := Max(0, ReadyY - 25)
        x2 := ReadyX + 120
        y2 := ReadyY + 40
        ImageSearch, fx, fy, %x1%, %y1%, %x2%, %y2%, *%ImgTol% %ReadyImg%
        if (ErrorLevel = 0)
            return true
    }
    hwnd := WinExist(RobloxWin)
    if (!hwnd)
        return false
    VarSetCapacity(rc, 16, 0)
    DllCall("GetClientRect", "Ptr", hwnd, "Ptr", &rc)
    w := NumGet(rc, 8, "Int")
    h := NumGet(rc, 12, "Int")
    ImageSearch, fx, fy, 0, 0, %w%, %h%, *%ImgTol% %ReadyImg%
    if (ErrorLevel = 0) {
        ReadyX := fx
        ReadyY := fy
        return true
    }
    return false
}

FishDetected() {
    return PixelMatch(386, 542, 0x8048E4) || PixelMatch(376, 544, 0x58376B) || PixelMatch(509, 552, 0x38206B) || PixelMatch(473, 547, 0x1C0D3C)
}

PixelMatch(x, y, color) {
    global PixTol
    PixelSearch, ox, oy, %x%, %y%, %x%, %y%, %color%, %PixTol%, Fast RGB
    return (ErrorLevel = 0)
}

Tip(msg, ms := 1500) {
    ToolTip, %msg%
    if (ms > 0)
        SetTimer, RemoveTip, % -ms
}
