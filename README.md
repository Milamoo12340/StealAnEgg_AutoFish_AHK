# StealAnEgg_AutoFish_AHK

Auto-fishing macro for Roblox (AutoHotkey v1.1).

*Snap your Roblox window to the top right-hand corner and make it as small as possible.*
*If your screen is a different size, calibrate the fish bar once (below) and it will work.*

# V1 and v2 run off predefined pixels and locations, just load as admin, have your mouse where you want the rod to cast and press f10
# v3 lets you press f7 to set the fishing bar detection / location yourself to save YOUR coords and pixels for a no fail run
# it also uses the png to detect when to click to cast again,

> any other versions are just extras the only thing you need to do for all is run as admin, the hit f10

theres no gui, hit f10 and let it run, if v1 and v2 dont start the clicking to pull the fish in run v3,
this should run fine, if it doesnt, hit f7 (or f6 is im stupid and its f6) to set the locations then hit f10 again.

if you need to set the location with 2 points after the pixels select a top bit of the purple fishing bar and then a bottom bit.
so just inside the purple fishing bar at the bottom, if it fails set it to the top left of the bar and bottom right so it selects the entire bar,
this shouldnt be necessary but youre picking pixels inside that bar to search for so any region you set after the pixels if the script asks should only 
be inside the bar, i forget if i added this function or not and hopefully you wont need to worry about any of this and v3 or higher runs perfect for you.

|----|----|
| **F11** | Emergency stop |
| **F10** | Start / stop fishing |
| **F9** | Test: shows which watched points match right now |
| **F8** | Record your cast. Hold the left mouse button for the "luck" bar power you want, then release. | this is already set so leave this unless you REALLY need to change it
| **F7** | Calibrate the bottom click fish bar (for a different screen or window size) | this has already been set so run the macro with f10 first then see if you need to edit these if the fish clicking fails.
 


## Calibrating the fish bar (F7)

Do this with the game window active, with a fish bar showing if you can.

1. Press **F7**. A tooltip follows your mouse and names the spot to capture.
2. Move the mouse onto that spot and press **F6** to capture it. **F5** skips a step, **Esc** cancels.
3. The steps:
   1. **Fish** - the fish in the centre of the bottom bar
   2. **Green fill** - the centre of the bottom bar, in the purple area, where the green will fill once you start clicking
      (hold the left mouse button while you press F6 so the green is showing)
   3. **Green side** - a small bit of green inside the bar, next to the fish
   4. **Extra 1** and 5. **Extra 2** - any other spots on or inside the bar worth watching
4. The spots are saved to `fishingbar.ini`. Press **F9** to check they match.

Spots are saved as a fraction of the window size, so they still line up if the window size changes.
Your original fixed pixels keep working too, as an extra.

## fishingbar.ini

```
[Bar]
UseOriginal=0   ; watch the original fixed points (set 0 if they do not suit this screen)
UseCustom=1     ; watch the points you calibrated
Tolerance=20    ; how far each colour channel can differ and still count as a match
Need=1          ; how many calibrated points must match at the same time
```

If it reels at the wrong moments, raise `Need` to 2 or lower `Tolerance`. If it misses the bar, raise
`Tolerance` a little or recalibrate with the bar fully visible.

LEAVE THESE unless absolutely necessary.

Also re-record your cast time with **F8** on each computer.
