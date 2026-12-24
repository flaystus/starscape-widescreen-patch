# Starscape Widescreen/HD Patch

Makes Moonpod's *Starscape* (2003) run at a widescreen HD resolution
(720p or 1080p) in true fullscreen, instead of the stock 640x480/800x600.

It does **not** include the game or a pre-patched copy of its program —
only the tools, which work on **your own legally installed copy** of
`Starscape.exe`.

## What's in this zip

| File | Purpose |
|---|---|
| `patch_widescreen.py` | Reads your `Starscape.exe` and writes a patched copy named `Starscape_<width>x<height>.exe` (e.g. `Starscape_1920x1080.exe`) that renders at the resolution you choose instead of being forced back to 640x480/800x600. Your original `Starscape.exe` is never modified. |
| `launch_fullscreen.ps1` | Launches a patched copy, then strips its window border and stretches it to fill the screen. Used **instead of** the game's own "fullscreen" option — Starscape's built-in exclusive fullscreen mode is old (DirectX 8, 2003) and flickers badly on modern monitors/GPUs. |
| `Play 720p.bat`, `Play 1080p.bat` | Double-click shortcuts that run `launch_fullscreen.ps1` against the matching patched exe. |

## Requirements

- Starscape installed (from Steam, GOG, or disc) — tested with the Steam version (AppID 20700), build dated Dec 2026.
- Windows (the launcher uses Windows-only APIs).
- [Python 3](https://www.python.org/downloads/) installed, to run the patch script. No extra packages needed.

## How to use it

1. Copy all the files in this zip into your Starscape install folder — the
   same folder that already has `Starscape.exe` in it.
   (Steam default: `...\Steam\steamapps\common\Starscape\`)

2. Open a terminal in that folder and run:

   ```
   python patch_widescreen.py 1280 720
   python patch_widescreen.py 1920 1080
   ```

   This creates `Starscape_1280x720.exe` and `Starscape_1920x1080.exe` next
   to the original. You only need to run the one(s) matching the
   `Play *.bat` shortcut(s) you intend to use; re-run any time to add
   another resolution, e.g. `python patch_widescreen.py 2560 1440` — it
   always reads from the original `Starscape.exe`, so it's safe to re-run.

3. Double-click **`Play 720p.bat`** or **`Play 1080p.bat`** to play. Each
   launches its matching patched exe and makes it fill your screen.

   To play the normal way again, just launch Starscape as you always have
   (e.g. through Steam) — that uses the untouched `Starscape.exe`.

   If you made a patched exe at another resolution, copy one of the
   `Play *.bat` files and change the `-Exe` filename inside it to match.

## Notes / known issues

- Whichever internal resolution you pick (720p, 1080p, ...), the launcher
  always stretches the window to fill your actual screen, so picking 720p
  mainly helps on slower hardware — it won't look sharper than 1080p on
  a 1080p+ display.
- **In the in-game Options menu**, the "Resolution" setting still only
  lists 640x480/800x600 and has no effect — the patch overrides it
  regardless of what's selected there. Leave it alone.
- Menus, the main screen, HUD and 3D flight view all render correctly
  stretched/centered at the patched resolution. A couple of narrative
  cutscene frames (character portraits with a name caption) use fixed
  pixel positions from the original 4:3 layout and may look slightly
  off-center; this doesn't affect gameplay.
- **If the game window seems to vanish after launching**, it may have
  minimized itself (an old-engine quirk when it loses focus right after
  the window is resized). Alt-Tab or click its taskbar icon to restore it.
- **Windows Smart App Control** (if enabled) may block the patched exe
  from running at all, since it's an unsigned, locally-built binary it
  doesn't recognize. If it's blocked:
  - Try right-click the exe → Properties → check "Unblock" if present, or
  - Turn off Smart App Control in Settings → Privacy & security →
    Windows Security → App & browser control. Note: on most systems this
    is a one-way switch — once it's fully "On" you generally can't turn
    it back on without reinstalling Windows, so only do this if you're
    fine with that trade-off.

## How the patch works (for the curious)

Starscape clamps whatever resolution you set in its config file back down
to one of 640x480 or 800x600 — two small functions in the executable do
this whenever the screen width/height is read or applied. The script
finds those exact function bytes and replaces them with code that always
sets the width/height you asked for instead, ignoring the clamp. It
verifies the original bytes match what it expects before patching, so it
refuses to touch an `.exe` it doesn't recognize rather than risk
corrupting it.
