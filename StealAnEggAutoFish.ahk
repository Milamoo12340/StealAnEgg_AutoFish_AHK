; ==============================================================================
;  StealAnEgg AutoFish  -  AutoHotkey v1.1
;
;  F8   record cast time (hold LEFT MOUSE for the "luck" bar power you want, release)
;  F10  start / stop fishing         F11  emergency stop
;
;  NEW  calibration for different screens / window sizes
;  F7   calibrate the fish bar (see below)
;  F9   test: shows which watched points match right now
;
;  Calibrating (F7), with the game window active:
;    Move the mouse over the spot named in the tooltip and press F6 to capture it.
;    F5 skips a step, Esc cancels. The steps are:
;      1 FISH       the fish in the centre of the bottom bar
;      2 GREENFILL  the centre of the bottom bar, where green fills once you start clicking
;                   (hold LEFT MOUSE while you press F6 so the green is showing)
;      3 GREENSIDE  the small bit of green inside the bar, next to the fish
;      4 EXTRA1     any other spot on or inside the bar worth watching
;      5 EXTRA2     one more
;  Points are saved to fishingbar.ini as a FRACTION of the window size, so they still line
;  up if the window is a different size. Your original fixed points keep working too.
;
;  fishingbar.ini  ([Bar] section, edit freely)
;    UseOriginal=1   watch the original 4 fixed points   (set 0 if they do not suit this screen)
;    UseCustom=1     watch the points you calibrated
;    Tolerance=20    how far each colour channel may differ and still count as a match
;    Need=1          how many calibrated points must match at once
; ==============================================================================
#NoEnv
#SingleInstance Force
SendMode Input
SetBatchLines, -1
SetWorkingDir, %A_ScriptDir%
CoordMode, Pixel, Client
CoordMode, Mouse, Client

global Fishing := false
global CastTime := 1000
global BarIni := A_ScriptDir "\fishingbar.ini"

global PointNames := ["Fish", "GreenFill", "GreenSide", "Extra1", "Extra2"]
global PointLabels := ["FISH - the fish in the centre of the bottom bar"
    , "GREEN FILL - centre of the bottom bar where green fills when you click (HOLD LEFT MOUSE while pressing F6)"
    , "GREEN SIDE - the small bit of green inside the bar next to the fish"
    , "EXTRA 1 - another spot on or inside the bar worth watching"
    , "EXTRA 2 - one more spot on or inside the bar"]
global Pts := []
global NewPts := []
global UseOriginal := 1
global UseCustom := 1
global Tol := 20
global Need := 1
global Calibrating := false
global CalStep := 0

; Load saved cast time
IniRead, CastTime, Settings.ini, Fishing, CastTime, 1000
LoadBar()

; ==========================
; F8 - Record Cast Time
; ==========================
F8::
ToolTip, Hold LEFT MOUSE for your desired cast power...
Sleep 1000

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
SetTimer, FishingLoop, On, 100 ; Run loop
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

; ==========================
; F7 - Calibrate the fish bar
; ==========================
F7::
if (Calibrating) {
    StopCal("Calibration cancelled")
    return
}
Fishing := false
SetTimer, FishingLoop, Off
Calibrating := true
CalStep := 1
NewPts := []
SetTimer, CalTip, 50
return

; ==========================
; F9 - Test what is being watched
; ==========================
F9::
GetClientSize(cw, ch)
out := "Window: " cw " x " ch "`n"
if (UseOriginal)
    out .= "Original points matching: " OrigHits() " of 4`n"
else
    out .= "Original points: OFF`n"
if (UseCustom) {
    if (Pts.MaxIndex() = "")
        out .= "No calibrated points yet (press F7)`n"
    for i, p in Pts {
        x := Round(p.fx * cw)
        y := Round(p.fy * ch)
        PixelGetColor, c, %x%, %y%, RGB
        out .= p.name ": " (ColorNear(c, p.color, Tol) ? "MATCH" : "no") "   now " c "  saved " p.color "`n"
    }
} else
    out .= "Calibrated points: OFF`n"
out .= "Bar detected: " (FishDetected() ? "YES" : "no")
ToolTip, %out%, 20, 20
SetTimer, RemoveToolTip, -7000
return

RemoveToolTip:
ToolTip
return

CalTip:
MouseGetPos, mx, my
PixelGetColor, c, %mx%, %my%, RGB
ToolTip, % "Step " CalStep " of " PointNames.MaxIndex() ": " PointLabels[CalStep] "`n`nF6 = capture here    F5 = skip    Esc = cancel`nCursor: " mx ", " my "   colour " c
return

; ==========================
; Fishing Loop
; ==========================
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
    global UseOriginal, UseCustom, Need
    if (UseOriginal && OrigHits() > 0)
        return true
    if (UseCustom && CustomHits() >= Need)
        return true
    return false
}

; the original fixed points (unchanged)
OrigHits() {
    n := 0
    PixelGetColor, c, 386, 542, RGB
    if (c = 0x8048E4)
        n++
    PixelGetColor, c, 376, 544, RGB
    if (c = 0x58376B)
        n++
    PixelGetColor, c, 509, 552, RGB
    if (c = 0x38206B)
        n++
    PixelGetColor, c, 473, 547, RGB
    if (c = 0x1C0D3C)
        n++
    return n
}

; calibrated points: position = saved fraction x current window size, colour within Tolerance
CustomHits() {
    global Pts, Tol
    if (Pts.MaxIndex() = "")
        return 0
    GetClientSize(cw, ch)
    if (cw < 50 || ch < 50)
        return 0
    hits := 0
    for i, p in Pts {
        x := Round(p.fx * cw)
        y := Round(p.fy * ch)
        PixelGetColor, c, %x%, %y%, RGB
        if (ColorNear(c, p.color, Tol))
            hits++
    }
    return hits
}

ColorNear(c1, c2, tol) {
    r1 := (c1 >> 16) & 0xFF
    g1 := (c1 >> 8) & 0xFF
    b1 := c1 & 0xFF
    r2 := (c2 >> 16) & 0xFF
    g2 := (c2 >> 8) & 0xFF
    b2 := c2 & 0xFF
    return (Abs(r1 - r2) <= tol && Abs(g1 - g2) <= tol && Abs(b1 - b2) <= tol)
}

; size of the active window's client area (same area CoordMode Client uses)
GetClientSize(ByRef w, ByRef h) {
    hwnd := WinExist("A")
    VarSetCapacity(rc, 16, 0)
    DllCall("GetClientRect", "Ptr", hwnd, "Ptr", &rc)
    w := NumGet(rc, 8, "Int")
    h := NumGet(rc, 12, "Int")
}

; ==========================
; Calibration helpers
; ==========================
LoadBar() {
    global
    IniRead, UseOriginal, %BarIni%, Bar, UseOriginal, 1
    IniRead, UseCustom, %BarIni%, Bar, UseCustom, 1
    IniRead, Tol, %BarIni%, Bar, Tolerance, 20
    IniRead, Need, %BarIni%, Bar, Need, 1
    IniWrite, %UseOriginal%, %BarIni%, Bar, UseOriginal
    IniWrite, %UseCustom%, %BarIni%, Bar, UseCustom
    IniWrite, %Tol%, %BarIni%, Bar, Tolerance
    IniWrite, %Need%, %BarIni%, Bar, Need
    Pts := []
    for i, nm in PointNames {
        IniRead, sfx, %BarIni%, %nm%, FX, NONE
        if (sfx = "NONE")
            continue
        IniRead, sfy, %BarIni%, %nm%, FY, 0
        IniRead, scol, %BarIni%, %nm%, Color, 0x000000
        Pts.Push({name: nm, fx: sfx + 0.0, fy: sfy + 0.0, color: scol})
    }
}

CalNext() {
    global CalStep, PointNames
    CalStep++
    if (CalStep > PointNames.MaxIndex())
        FinishCal()
}

StopCal(msg) {
    global Calibrating
    SetTimer, CalTip, Off
    Calibrating := false
    ToolTip, %msg%
    SetTimer, RemoveToolTip, -2000
}

FinishCal() {
    global Calibrating, NewPts, BarIni
    SetTimer, CalTip, Off
    Calibrating := false
    if (NewPts.MaxIndex() = "") {
        ToolTip, Nothing was captured - the saved points are unchanged
        SetTimer, RemoveToolTip, -2500
        return
    }
    GetClientSize(cw, ch)
    IniWrite, %cw%, %BarIni%, Bar, RefW
    IniWrite, %ch%, %BarIni%, Bar, RefH
    for i, p in NewPts {
        nm := p.name
        px := p.x
        py := p.y
        sfx := Format("{:.6f}", p.fx)
        sfy := Format("{:.6f}", p.fy)
        pc := p.color
        IniWrite, %px%, %BarIni%, %nm%, X
        IniWrite, %py%, %BarIni%, %nm%, Y
        IniWrite, %sfx%, %BarIni%, %nm%, FX
        IniWrite, %sfy%, %BarIni%, %nm%, FY
        IniWrite, %pc%, %BarIni%, %nm%, Color
    }
    count := NewPts.MaxIndex()
    LoadBar()
    ToolTip, Saved %count% point(s) to fishingbar.ini - press F9 to test
    SetTimer, RemoveToolTip, -3500
}

#If (Calibrating)
F6::
MouseGetPos, mx, my
PixelGetColor, c, %mx%, %my%, RGB
GetClientSize(cw, ch)
if (cw < 50 || ch < 50) {
    ToolTip, Could not read the game window - click inside it and try again
    return
}
NewPts.Push({name: PointNames[CalStep], x: mx, y: my, fx: mx / cw, fy: my / ch, color: c})
CalNext()
return

F5::
CalNext()
return

Esc::
StopCal("Calibration cancelled")
return
#If
