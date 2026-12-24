# Launches a widescreen-patched copy of Starscape as a borderless window
# stretched over the whole primary monitor. This sidesteps Starscape's old
# D3D8 exclusive-fullscreen mode switch (the cause of the flashing), by
# keeping the game in its normal windowed mode and just removing the
# window's border/title bar and resizing it to fill the screen.
#
# Usage: powershell -File launch_fullscreen.ps1 [-Exe Starscape_wide.exe]

param(
    [string]$Exe = "Starscape_wide.exe"
)

$ErrorActionPreference = "Stop"
Add-Type -AssemblyName System.Windows.Forms
$here = Split-Path -Parent $MyInvocation.MyCommand.Path
$exePath = Join-Path $here $Exe

Add-Type @"
using System;
using System.Runtime.InteropServices;
public class Win32 {
    public const int GWL_STYLE = -16;
    public const int GWL_EXSTYLE = -20;
    public const uint WS_POPUP = 0x80000000;
    public const uint WS_VISIBLE = 0x10000000;
    public const uint SWP_FRAMECHANGED = 0x0020;
    public const uint SWP_NOZORDER = 0x0004;
    public const uint SWP_SHOWWINDOW = 0x0040;

    [DllImport("user32.dll")] public static extern IntPtr GetWindowLongPtr(IntPtr hWnd, int nIndex);
    [DllImport("user32.dll")] public static extern IntPtr SetWindowLongPtr(IntPtr hWnd, int nIndex, IntPtr dwNewLong);
    [DllImport("user32.dll")] public static extern bool SetWindowPos(IntPtr hWnd, IntPtr hWndInsertAfter, int X, int Y, int cx, int cy, uint uFlags);
    [DllImport("user32.dll")] public static extern bool GetClientRect(IntPtr hWnd, out RECT lpRect);

    public struct RECT { public int L, T, R, B; }
}
"@

$exeName = [System.IO.Path]::GetFileNameWithoutExtension($exePath)
Start-Process -FilePath $exePath -WorkingDirectory $here | Out-Null
$hwnd = [IntPtr]::Zero
for ($i = 0; $i -lt 100 -and ($hwnd -eq [IntPtr]::Zero); $i++) {
    Start-Sleep -Milliseconds 200
    # the game can relaunch itself under a new PID, so poll by name/title rather than the original handle
    $hwnd = (Get-Process -Name $exeName -ErrorAction SilentlyContinue |
             Where-Object { $_.MainWindowHandle -ne [IntPtr]::Zero } |
             Select-Object -First 1 -ExpandProperty MainWindowHandle)
    if (-not $hwnd) { $hwnd = [IntPtr]::Zero }
}
if ($hwnd -eq [IntPtr]::Zero) { throw "No window appeared after 20s for process '$exeName'." }
$screenW = [System.Windows.Forms.Screen]::PrimaryScreen.Bounds.Width
$screenH = [System.Windows.Forms.Screen]::PrimaryScreen.Bounds.Height

# strip the title bar and border, make it a borderless popup window
[Win32]::SetWindowLongPtr($hwnd, [Win32]::GWL_STYLE, [IntPtr]([Win32]::WS_POPUP -bor [Win32]::WS_VISIBLE))
[Win32]::SetWindowPos($hwnd, [IntPtr]::Zero, 0, 0, $screenW, $screenH, [Win32]::SWP_FRAMECHANGED -bor [Win32]::SWP_NOZORDER -bor [Win32]::SWP_SHOWWINDOW)

$rect = New-Object Win32+RECT
[void][Win32]::GetClientRect($hwnd, [ref]$rect)
Write-Output "pid=$($proc.Id) screen=${screenW}x${screenH} client=$($rect.R)x$($rect.B)"
