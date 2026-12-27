# Unattended in-game test of Arsenal Extended Rework: its own windowed Arma (own profile "axrtest", so the player's
# own layout and settings are never touched), the test mission tools\ingame_test\mission (phases: main, reopen,
# shape, idle), pictures taken from outside whenever the RPT says SHOT. Built on the rig of HHUD.
#
#   hemtt build
#   powershell -ExecutionPolicy Bypass -File tools\ingame_test\run_test.ps1 -Phase main -Bwsk
#   powershell -ExecutionPolicy Bypass -File tools\ingame_test\run_test.ps1 -Phase reopen -Bwsk
#   powershell -ExecutionPolicy Bypass -File tools\ingame_test\run_test.ps1 -Phase shape -Width 1280 -Height 1024 -UiScale 0.55
#
# Real mouse input (drag / click the grips): when the mission asks for it (FRONT) the window is brought to the front
# and the left button is pressed with SendInput, but only once nobody has touched mouse or keyboard for -IdleSeconds;
# afterwards the window that had the focus gets it back. Another running Arma is a reason to stop at once.
# Pictures: out\shots, filtered RPT lines: out\log.txt, timings: out\timing.txt (none of it is in git).
param(
  [string]$Arma = 'C:\SteamLibrary\steamapps\common\Arma 3\arma3_x64.exe',
  [string]$Workshop = 'C:\SteamLibrary\steamapps\workshop\content\107410',
  [string]$Python = 'python',
  [ValidateSet('main', 'reopen', 'shape', 'idle', 'probe', 'conflict', 'soak', 'probe2', 'vanilla', 'bwsk158', 'gap', 'audit', 'feedback', 'keys', 'loadouts', 'stripes', 'names', 'cargo', 'order', 'preview', 'lastrow', 'catdata', 'catalog', 'cattime', 'window', 'limited', 'again', 'searches', 'catcheck', 'calm', 'head', 'garage', 'scroll', 'fresh', 'loadmiss', 'loadmissace', 'empty', 'german', 'english', 'mp', 'mphost', 'fixes', 'shots')][string]$Phase = 'main',
  # the BWSK mods: weapons from the Workshop (see -BwskWeapons), gear and vehicles from their local release folders
  [switch]$Bwsk,
  # which BWSK mods with -Bwsk (weapons, gear, vehicles)
  [string[]]$BwskParts = @('weapons', 'gear', 'vehicles'),
  # BWSK weapons from: the Workshop item (default, the published release) or a folder (e.g. a local .hemttout\release)
  [string]$BwskWeapons = 'workshop',
  # leave Arsenal Extended Rework out (start-time baseline; use with -Phase idle)
  # language of the game (Arma's own name for it, e.g. German); a copy of the user's Arma3.cfg, that one stays as it is
  [string]$Language = '',
  [switch]$NoAxr,
  # further mod folders (full paths) or Workshop ids
  [string[]]$Extra = @(),
  # phase reopen: attachment models a-b (sorted), e.g. 0-34
  [string]$Slice = '',
  # the built mod to test; empty = .hemttout\build
  [string]$Build = '',
  [int]$Width = 1600,
  [int]$Height = 900,
  # interface size written into the test profile (IGUIScale, e.g. 0.47 small ... 0.55 normal ... 0.71 very large); 0 = leave
  [double]$UiScale = 0,
  [int]$IdleSeconds = 30,
  [int]$TimeoutSeconds = 2400,
  [string]$Keep = ''
)
$ErrorActionPreference = 'Stop'
$Here = Split-Path -Parent $MyInvocation.MyCommand.Path
$Repo = (Resolve-Path (Join-Path $Here '..\..')).Path
$S = Join-Path $Here 'out'
$prof = Join-Path $S 'arma_profile'
$shots = Join-Path $S 'shots'
$log = Join-Path $S 'log.txt'
$timing = Join-Path $S 'timing.txt'
# another test of this checkout would share profile, RPT and pictures: never two (another worktree has its own). Someone else's Arma (Mia allowed
# background tests next to hers on 2026-12-19): the run starts, never takes the focus and sends no input (GoFront)
$running = @(Get-CimInstance Win32_Process -Filter "Name='arma3_x64.exe' OR Name='arma3.exe' OR Name='arma3battleye.exe'")
$mine = @($running | Where-Object { $_.CommandLine -and $_.CommandLine.Contains("-profiles=$prof") })
if ($mine.Count -gt 0) { throw "A test Arma of this rig is already running (PID $($mine.ProcessId -join ', ')): not starting a second one" }
if ($running.Count -gt 0) { "note: another Arma runs (PID $($running.ProcessId -join ', ')): background only, no focus, no input" }
New-Item -ItemType Directory -Force $prof, $shots, (Join-Path $S 'mod\addons') | Out-Null
Get-ChildItem $prof -Filter *.rpt -ErrorAction SilentlyContinue | ForEach-Object { try { Remove-Item $_.FullName -Force -ErrorAction Stop } catch {} }
Get-ChildItem $shots -Filter *.png -ErrorAction SilentlyContinue | Remove-Item -Force
if (Test-Path $log) { Remove-Item $log -Force }
& $Python -I -X utf8 (Join-Path $Here 'make_pbo.py') (Join-Path $Here 'mission') (Join-Path $S 'mod\addons\axr_test.pbo') 'z\axr_test'
if ($LASTEXITCODE -ne 0) { throw "make_pbo failed" }

Add-Type -ReferencedAssemblies System.Drawing @"
using System;
using System.Text;
using System.Drawing;
using System.Drawing.Imaging;
using System.Runtime.InteropServices;
public static class W {
  // The game's message box ("No entry ...", one CLOSE button): an orange title bar across the middle of the
  // picture with a black text field right under it.
  public static bool HasBox(Bitmap bmp) {
    int w = bmp.Width, h = bmp.Height;
    BitmapData d = bmp.LockBits(new Rectangle(0, 0, w, h), ImageLockMode.ReadOnly, PixelFormat.Format32bppArgb);
    byte[] px = new byte[d.Stride * h];
    Marshal.Copy(d.Scan0, px, 0, px.Length);
    int stride = d.Stride;
    bmp.UnlockBits(d);
    Func<int, int, bool> bar = (x, y) => { int i = y * stride + x * 4; int b = px[i], g = px[i + 1], r = px[i + 2]; return r > 150 && g > 80 && g < 180 && b < 80 && r - g > 30; };
    Func<int, int, bool> dark = (x, y) => { int i = y * stride + x * 4; return px[i] < 50 && px[i + 1] < 50 && px[i + 2] < 50; };
    int cx = w / 2;
    for (int y = 0; y < h; y++) {
      if (!bar(cx, y)) continue;
      int y1 = y;
      while (y1 + 1 < h && bar(cx, y1 + 1)) y1++;
      int ym = (y + y1) / 2, x0 = cx, x1 = cx;
      while (x0 > 0 && bar(x0 - 1, ym)) x0--;
      while (x1 + 1 < w && bar(x1 + 1, ym)) x1++;
      if (y1 - y >= h / 90 && x1 - x0 >= w / 5) {
        int x = x0 + 3, yy = y1 + 1, gap = 0, body = 0;
        while (yy < h && !dark(x, yy) && gap < 8) { yy++; gap++; }
        while (yy < h && dark(x, yy)) { yy++; body++; }
        if (body >= h / 45) return true;
      }
      y = y1;
    }
    return false;
  }
  [DllImport("user32.dll")] public static extern bool SetProcessDPIAware();
  [DllImport("user32.dll")] public static extern bool PrintWindow(IntPtr h, IntPtr dc, uint f);
  public delegate bool EnumProc(IntPtr h, IntPtr l);
  [DllImport("user32.dll")] public static extern bool EnumWindows(EnumProc e, IntPtr l);
  [DllImport("user32.dll")] public static extern uint GetWindowThreadProcessId(IntPtr h, out uint p);
  [DllImport("user32.dll")] public static extern bool IsWindowVisible(IntPtr h);
  // the largest visible window of the process: MainWindowHandle is now and then Windows' language indicator (50x50)
  public static IntPtr GameWindow(int pid) {
    IntPtr best = IntPtr.Zero; long size = 0;
    EnumWindows(delegate(IntPtr h, IntPtr l) {
      uint q; GetWindowThreadProcessId(h, out q);
      if (q == (uint)pid && IsWindowVisible(h)) {
        RECT r; GetClientRect(h, out r);
        long a = (long)(r.R - r.L) * (r.B - r.T);
        if (IsIconic(h)) a = 1;
        if (a > size) { size = a; best = h; }
      }
      return true;
    }, IntPtr.Zero);
    return best;
  }
  [DllImport("user32.dll")] public static extern bool GetClientRect(IntPtr h, out RECT r);
  [DllImport("user32.dll")] public static extern IntPtr GetForegroundWindow();
  [DllImport("user32.dll")] public static extern bool SetWindowPos(IntPtr h, IntPtr after, int x, int y, int cx, int cy, uint flags);
  [DllImport("user32.dll")] public static extern bool ShowWindow(IntPtr h, int cmd);
  [DllImport("user32.dll")] public static extern bool IsIconic(IntPtr h);
  [DllImport("kernel32.dll", SetLastError = true, CharSet = CharSet.Unicode)]
  static extern bool CreateProcess(string app, StringBuilder cmd, IntPtr pa, IntPtr ta, bool inherit, uint flags, IntPtr env, string cwd, ref STARTUPINFO si, out PROCESS_INFORMATION pi);
  [DllImport("kernel32.dll")] static extern bool CloseHandle(IntPtr h);
  [StructLayout(LayoutKind.Sequential)] public struct RECT { public int L, T, R, B; }
  [StructLayout(LayoutKind.Sequential, CharSet = CharSet.Unicode)]
  struct STARTUPINFO {
    public int cb; public string lpReserved, lpDesktop, lpTitle;
    public int dwX, dwY, dwXSize, dwYSize, dwXCountChars, dwYCountChars, dwFillAttribute, dwFlags;
    public short wShowWindow, cbReserved2; public IntPtr lpReserved2, hStdInput, hStdOutput, hStdError;
  }
  [StructLayout(LayoutKind.Sequential)] struct PROCESS_INFORMATION { public IntPtr hProcess, hThread; public int dwProcessId, dwThreadId; }
  // ----- real input for the grips (only while nobody uses the PC; see Idle) -----
  [StructLayout(LayoutKind.Sequential)] struct MOUSEINPUT { public int dx, dy; public uint mouseData, dwFlags, time; public IntPtr extra; }
  [StructLayout(LayoutKind.Sequential)] struct INPUT { public uint type; public MOUSEINPUT mi; }
  [DllImport("user32.dll", SetLastError = true)] static extern uint SendInput(uint n, INPUT[] inputs, int size);
  [StructLayout(LayoutKind.Sequential)] struct LASTINPUTINFO { public uint cbSize; public uint dwTime; }
  [DllImport("user32.dll")] static extern bool GetLastInputInfo(ref LASTINPUTINFO lii);
  [DllImport("kernel32.dll")] static extern uint GetTickCount();
  [DllImport("user32.dll")] public static extern bool SetForegroundWindow(IntPtr h);
  [DllImport("user32.dll")] public static extern bool BringWindowToTop(IntPtr h);
  [DllImport("user32.dll")] static extern uint GetWindowThreadProcessId(IntPtr h, IntPtr pid);
  [DllImport("kernel32.dll")] static extern uint GetCurrentThreadId();
  [DllImport("user32.dll")] static extern bool AttachThreadInput(uint a, uint b, bool attach);
  [DllImport("user32.dll")] static extern void keybd_event(byte vk, byte scan, uint flags, IntPtr extra);
  [StructLayout(LayoutKind.Sequential)] public struct POINT { public int X, Y; }
  [DllImport("user32.dll")] public static extern bool GetCursorPos(out POINT p);
  [DllImport("user32.dll")] public static extern bool SetCursorPos(int x, int y);
  public static uint OwnInputUntil = 0;
  // milliseconds since the last key press or mouse move that was not one of ours
  public static uint IdleMs() {
    LASTINPUTINFO l = new LASTINPUTINFO(); l.cbSize = (uint)Marshal.SizeOf(typeof(LASTINPUTINFO));
    GetLastInputInfo(ref l);
    uint now = GetTickCount();
    if (OwnInputUntil != 0 && l.dwTime <= OwnInputUntil + 300) return now - Math.Min(l.dwTime, OwnInputUntil) + 30000;
    return now - l.dwTime;
  }
  public static bool Front(IntPtr h) {
    if (GetForegroundWindow() == h) return true;
    IntPtr fg = GetForegroundWindow();
    uint a = GetCurrentThreadId(), b = GetWindowThreadProcessId(fg, IntPtr.Zero);
    AttachThreadInput(a, b, true);
    ShowWindow(h, 5); BringWindowToTop(h); SetForegroundWindow(h);
    AttachThreadInput(a, b, false);
    if (GetForegroundWindow() == h) return true;
    keybd_event(0x12, 0, 0, IntPtr.Zero); keybd_event(0x12, 0, 2, IntPtr.Zero);
    SetForegroundWindow(h);
    return GetForegroundWindow() == h;
  }
  static void Mouse(uint flags, int dx, int dy) {
    INPUT[] i = new INPUT[1]; i[0].type = 0; i[0].mi.dx = dx; i[0].mi.dy = dy; i[0].mi.dwFlags = flags;
    SendInput(1, i, Marshal.SizeOf(typeof(INPUT)));
    OwnInputUntil = GetTickCount();
  }
  public static void Down() { Mouse(0x0002, 0, 0); }
  public static void Up() { Mouse(0x0004, 0, 0); }
  public static void Move(int dx, int dy) { Mouse(0x0001, dx, dy); }
  // Starts a program and asks for its first window to be shown in the given way (4 = shown, but not activated).
  // Returns the process id, or minus the Windows error.
  public static int Start(string app, string args, string cwd, short show) {
    STARTUPINFO si = new STARTUPINFO(); si.cb = Marshal.SizeOf(typeof(STARTUPINFO)); si.dwFlags = 1; si.wShowWindow = show;
    PROCESS_INFORMATION pi;
    StringBuilder cmd = new StringBuilder("\"" + app + "\" " + args);
    if (!CreateProcess(app, cmd, IntPtr.Zero, IntPtr.Zero, false, 0, IntPtr.Zero, cwd, ref si, out pi)) return -Marshal.GetLastWin32Error();
    CloseHandle(pi.hThread); CloseHandle(pi.hProcess);
    return pi.dwProcessId;
  }
}
"@
[W]::SetProcessDPIAware() | Out-Null
Add-Type -AssemblyName System.Drawing

if (-not $Build) { $Build = Join-Path $Repo '.hemttout\build' }
if (-not (Test-Path (Join-Path $Build 'addons'))) { throw "No built mod at $Build (run hemtt build first)" }
$mods = @("$Workshop\450814997", "$Workshop\463939057", $Build, (Join-Path $S 'mod'))
if ($NoAxr) { $mods = @("$Workshop\450814997", "$Workshop\463939057", (Join-Path $S 'mod')) }
if ($Bwsk) {
  $parts = @($BwskParts | ForEach-Object { $_ -split '[,; ]+' } | Where-Object { $_ })
  $repos = @{ 'weapons' = 'Bundeswehr-Spezialkraefte'; 'gear' = 'Bundeswehr-Spezialkraefte-gear'; 'vehicles' = 'Bundeswehr-Spezialkraefte-vehicles' }
  foreach ($part in $parts) {
    if (-not $repos.ContainsKey($part)) { throw "-BwskParts takes weapons, gear, vehicles, not $part" }
    if ($part -eq 'weapons') {
      if ($BwskWeapons -eq 'workshop') { $mods += "$Workshop\3850868689" } else { $mods += $BwskWeapons }
      continue
    }
    $mods += Join-Path (Split-Path -Parent $Repo) "$($repos[$part])\.hemttout\release"
  }
}
foreach ($e in @($Extra | ForEach-Object { $_ -split '[,;]+' } | Where-Object { $_ })) {
  if ($e -match '^\d+$') { $mods += "$Workshop\$e" } else { $mods += $e }
}
foreach ($m in $mods) { if (-not (Test-Path $m)) { throw "Mod folder missing: $m" } }

# interface size: the profile file of the test profile (created by the first start)
$pfile = Join-Path $prof 'Users\axrtest\axrtest.Arma3Profile'
if ($UiScale -gt 0) {
  New-Item -ItemType Directory -Force (Split-Path -Parent $pfile) | Out-Null
  $txt = ''
  if (Test-Path $pfile) { $txt = [IO.File]::ReadAllText($pfile) }
  $line = "IGUIScale=$($UiScale.ToString([Globalization.CultureInfo]::InvariantCulture));"
  if ($txt -match '(?m)^IGUIScale=[^;]*;') { $txt = $txt -replace '(?m)^IGUIScale=[^;]*;', $line } else { $txt = "$line`r`n$txt" }
  [IO.File]::WriteAllText($pfile, $txt)
}

$sliceSqf = ''
if ($Slice) {
  if ($Slice -notmatch '^(\d+)-(\d+)$') { throw "-Slice takes a-b, e.g. 0-34" }
  $sliceSqf = "uiNamespace setVariable ['axrtest_slice',[$($Matches[1]),$($Matches[2])]]; "
}
# phase garage runs in ACE's own test mission (mission\config.cpp starts the test there)
$inAceMission = 'garage', 'fresh', 'loadmissace'   # a list of its own: adding a phase to the ValidateSet must not reach it
$world = if ($Phase -in $inAceMission) { '\z\ace\addons\arsenal\missions\Arsenal.VR' } else { '\z\axr_test\missions\AXR_Test.VR' }
$init = "uiNamespace setVariable ['axrtest_phase','$Phase']; $($sliceSqf)playMission['','$world']"
$argv = @('-window', '-noPause', '-noSound', '-skipIntro', '-noSplash', '-showScriptErrors', "-x=$Width", "-y=$Height",
  '-name=axrtest', "`"-profiles=$prof`"", "`"-mod=$($mods -join ';')`"", "`"-init=$init`"")
# case-sensitive; English is named too, so that a German run leaves nothing behind in the test profile
$argv += "-language=$(if ($Language) { $Language } else { 'English' })"
# phase mp: a dedicated server of our own that listens on this computer only, the test game joins it
$server = $null
if ($Phase -eq 'mphost') {   # the test game is server and player in one
  $scfg = Join-Path $S 'host.cfg'
  [IO.File]::WriteAllText($scfg, @"
hostname = "axrtest"; password = "axrtest"; maxPlayers = 2; loopback = 1; upnp = 0; persistent = 1; BattlEye = 0; verifySignatures = 0; skipLobby = 1; autoInit = 1; voteThreshold = 1;
class Missions { class Test { template = "AXR_Test.VR"; difficulty = "Regular"; }; };
"@)
  # the lobby and the map wait for a click: the menu script presses their OK
  $init = "uiNamespace setVariable ['axrtest_phase','$Phase']; [] spawn {while {true} do {uiSleep 3; diag_log text format ['AXRTEST menu %1', allDisplays]; {private _d = findDisplay _x; if (!isNull _d) then {ctrlActivate (_d displayCtrl 1)}} forEach [70, 52, 53]}}"
  $argv = @($argv | Where-Object { $_ -notlike '"-init=*' }) + @('-host', '-port=2602', "`"-config=$scfg`"", "`"-init=$init`"")
}
if ($Phase -eq 'mp') {
  $sprof = Join-Path $S 'server_profile'
  New-Item -ItemType Directory -Force $sprof | Out-Null
  Get-ChildItem $sprof -Filter *.rpt | Remove-Item -Force
  $scfg = Join-Path $S 'server.cfg'
  [IO.File]::WriteAllText($scfg, @"
hostname = "axrtest"; password = "axrtest"; maxPlayers = 4; loopback = 1; upnp = 0; persistent = 1; BattlEye = 0;
verifySignatures = 0; kickDuplicate = 0; skipLobby = 1; autoInit = 1; allowedFilePatching = 0; voteThreshold = 1; disableVoN = 1;
class Missions { class Test { template = "AXR_Test.VR"; difficulty = "Regular"; }; };
"@)
  $sargs = @('-port=2502', "`"-config=$scfg`"", "`"-profiles=$sprof`"", '-name=axrtest_server', "`"-mod=$($mods -join ';')`"")
  $sid = [W]::Start((Join-Path (Split-Path -Parent $Arma) 'arma3server_x64.exe'), ($sargs -join ' '), (Get-Location).Path, 4)
  if ($sid -le 0) { throw "Could not start the server (Windows error $(-$sid))" }
  $server = Get-Process -Id $sid
  $null = $server.Handle
  "server PID $sid"
  $until = (Get-Date).AddSeconds(150)
  while ((Get-Date) -lt $until -and -not (Select-String -Path (Join-Path $sprof '*.rpt') -Pattern 'AXRTEST server ready' -Quiet -ErrorAction SilentlyContinue)) { Start-Sleep 2 }
  $argv = @($argv | Where-Object { $_ -notlike '"-init=*' }) + @('-connect=127.0.0.1', '-port=2502', '-password=axrtest')
}
$before = [W]::GetForegroundWindow()
$started = Get-Date
$id = [W]::Start($Arma, ($argv -join ' '), (Get-Location).Path, 4)
if ($id -le 0) { throw "Could not start $Arma (Windows error $(-$id))" }
$p = Get-Process -Id $id
$null = $p.Handle
"PID $id phase $Phase mods:"
$mods | ForEach-Object { "  $_" }

$handedBack = $false
$front = $false
function Park {
  if ($script:front) { return }
  $p.Refresh()
  $h = [W]::GameWindow($p.Id)
  if ($h -eq [IntPtr]::Zero) { return }
  if ([W]::GetForegroundWindow() -eq $h) {
    if ($script:handedBack -or $before -eq [IntPtr]::Zero -or $before -eq $h) { return }
    $script:handedBack = $true
    [W]::ShowWindow($h, 6) | Out-Null
    [W]::ShowWindow($h, 4) | Out-Null
  }
  if ([W]::IsIconic($h)) { [W]::ShowWindow($h, 4) | Out-Null }
  [W]::SetWindowPos($h, [IntPtr]1, 0, 0, 0, 0, 0x4013) | Out-Null
}
function Grab {
  $p.Refresh()
  if (-not $p.Responding) { return $null }
  $h = [W]::GameWindow($p.Id)
  $r = New-Object W+RECT
  [W]::GetClientRect($h, [ref]$r) | Out-Null
  $w = $r.R - $r.L; $hh = $r.B - $r.T
  if ($w -le 0) { return $null }
  $bmp = New-Object System.Drawing.Bitmap $w, $hh
  $g = [System.Drawing.Graphics]::FromImage($bmp)
  $dc = $g.GetHdc()
  [W]::PrintWindow($h, $dc, 3) | Out-Null
  $g.ReleaseHdc($dc); $g.Dispose()
  return $bmp
}
# on a desktop of its own (arma_par.py) PrintWindow can give a black picture
function MostlyBlack($bmp) {
  $dark = 0
  for ($i = 0; $i -lt 400; $i++) {
    $c = $bmp.GetPixel([int](($i % 20 + 0.5) * $bmp.Width / 20), [int](([math]::Floor($i / 20) + 0.5) * $bmp.Height / 20))
    if ($c.R + $c.G + $c.B -lt 15) { $dark++ }
  }
  return $dark -gt 240
}
function Shot($name) {
  $bmp = Grab
  for ($try = 0; $try -lt 8 -and $bmp -and (MostlyBlack $bmp); $try++) { $bmp.Dispose(); Start-Sleep -Milliseconds 60; $bmp = Grab }
  if (-not $bmp) { "no window for $name"; return }
  if (MostlyBlack $bmp) { "shot $name is black" }
  $bmp.Save((Join-Path $shots "$name.png"), [System.Drawing.Imaging.ImageFormat]::Png)
  "shot $name $($bmp.Width)x$($bmp.Height)"
  $bmp.Dispose()
}
function BoxOpen {
  $bmp = Grab
  if (-not $bmp) { return $false }
  $found = [W]::HasBox($bmp)
  $bmp.Dispose()
  return $found
}
$rptPath = ''; $rptPos = 0; $rptRest = ''
function NewLines {
  $rpt = Get-ChildItem $prof -Filter *.rpt -ErrorAction SilentlyContinue | Sort-Object LastWriteTime | Select-Object -Last 1
  if (-not $rpt) { return @() }
  if ($rpt.FullName -ne $script:rptPath) { $script:rptPath = $rpt.FullName; $script:rptPos = 0; $script:rptRest = '' }
  try { $fs = New-Object System.IO.FileStream($script:rptPath, [System.IO.FileMode]::Open, [System.IO.FileAccess]::Read, [System.IO.FileShare]::ReadWrite) } catch { return @() }
  try {
    if ($fs.Length -le $script:rptPos) { return @() }
    $fs.Position = $script:rptPos
    $buffer = New-Object byte[] ($fs.Length - $script:rptPos)
    $read = $fs.Read($buffer, 0, $buffer.Length)
    $script:rptPos += $read
  } finally { $fs.Dispose() }
  $text = $script:rptRest + [System.Text.Encoding]::UTF8.GetString($buffer, 0, $read)
  $parts = $text -split "`r?`n"
  $script:rptRest = $parts[$parts.Count - 1]
  if ($parts.Count -le 1) { return @() }
  return @($parts[0..($parts.Count - 2)])
}
# FRONT: wait until nobody has used the PC for -IdleSeconds (at most 150 s), then take the focus
$cursor = New-Object W+POINT
function OtherArma {
  @(Get-CimInstance Win32_Process -Filter "Name='arma3_x64.exe' OR Name='arma3.exe' OR Name='arma3battleye.exe'" | Where-Object { $_.ProcessId -ne $p.Id -and $_.CommandLine -notmatch '-name=axrtest' })
}
function GoFront {
  # Mia, 2026-12-19: test with scripts in the background, never take over the mouse. No focus, no input, no cursor.
  "FRONT refused: this rig sends no real input"; return
  # someone else's Arma is open (Mia may play): never take the focus; the checks that need real input fail and say so
  $o = @(OtherArma)
  if ($o.Count -gt 0) { "FRONT refused: another Arma runs (pid $($o[0].ProcessId)), no real input in this run"; return }
  $t0 = Get-Date
  while ([W]::IdleMs() -lt $IdleSeconds * 1000) {
    if (((Get-Date) - $t0).TotalSeconds -gt 150) { "FRONT refused: the PC is in use"; return }
    Start-Sleep -Milliseconds 500
  }
  [W]::GetCursorPos([ref]$script:cursor) | Out-Null
  $script:prevFront = [W]::GetForegroundWindow()
  $p.Refresh()
  $script:front = [W]::Front([W]::GameWindow($p.Id))
  "FRONT taken: $($script:front)"
}
function GoBack {
  if (-not $script:front) { "BACK (nothing to give back)"; return }
  $script:front = $false
  if ($script:prevFront -and $script:prevFront -ne [IntPtr]::Zero) { [W]::Front($script:prevFront) | Out-Null }
  [W]::SetCursorPos($script:cursor.X, $script:cursor.Y) | Out-Null
  "BACK"
}
function DoInput($op, [int]$dx, [int]$dy) {
  $p.Refresh()
  if ([W]::GetForegroundWindow() -ne [W]::GameWindow($p.Id)) { [W]::Front([W]::GameWindow($p.Id)) | Out-Null }
  # input only ever goes to this run's own Arma (PID $($p.Id)): if its window is not in front, send nothing
  if ($p.HasExited -or [W]::GameWindow($p.Id) -eq [IntPtr]::Zero -or [W]::GetForegroundWindow() -ne [W]::GameWindow($p.Id)) {
    "INPUT skipped ($op): own Arma window not in front"; return
  }
  switch ($op) {
    'CLICK' { [W]::Down(); Start-Sleep -Milliseconds 100; [W]::Up() }
    'DBL' { [W]::Down(); Start-Sleep -Milliseconds 60; [W]::Up(); Start-Sleep -Milliseconds 90; [W]::Down(); Start-Sleep -Milliseconds 60; [W]::Up() }
    'DRAG' {
      [W]::Down(); Start-Sleep -Milliseconds 150
      $n = 20
      for ($i = 0; $i -lt $n; $i++) { [W]::Move([int]($dx / $n), [int]($dy / $n)); Start-Sleep -Milliseconds 30 }
      Start-Sleep -Milliseconds 200; [W]::Up()
    }
  }
  "INPUT $op $dx $dy done"
}

$prevFront = [IntPtr]::Zero
$nextStatus = 60
$missionSeen = $false
$boxUntil = 0; $boxSeen = 0; $boxText = ''; $lastWarning = -100; $stoppedByBox = $false
$tWindow = $null; $tIndex = $null; $tMission = $null; $indexLine = ''
$deadline = (Get-Date).AddSeconds($TimeoutSeconds)
while ((Get-Date) -lt $deadline -and -not $p.HasExited) {
  Start-Sleep -Milliseconds 150
  $age = ((Get-Date) - $started).TotalSeconds
  if (-not $tWindow) { $p.Refresh(); if ([W]::GameWindow($p.Id) -ne [IntPtr]::Zero) { $tWindow = $age } }
  if ($age -lt 90) { Park }
  if (-not $missionSeen -and $age -gt $nextStatus) {
    $p.Refresh()
    "STATUS after $([int]$age) s: processor $([Math]::Round($p.TotalProcessorTime.TotalSeconds)) s, RAM $([Math]::Round($p.WorkingSet64 / 1GB, 2)) GB, window answers: $($p.Responding)"
    $nextStatus += 60
  }
  $lines = @(NewLines | Where-Object { $_ -match 'AXRTEST|Error|File z\\axr|\[AXR\]|Warning Message:' })
  foreach ($l in $lines) {
    $l
    Add-Content -Path $log -Value $l -Encoding utf8
    if (-not $tIndex -and $l -match '\[AXR\].*index built') { $tIndex = $age; $indexLine = $l }
    if ($l -cmatch '^\s*\d+:\d+:\d+ AXRTEST ') { if (-not $missionSeen) { $tMission = $age }; $missionSeen = $true }
    if ($l -match 'AXRTEST SHOT ([A-Za-z0-9_]+)') { Shot $Matches[1] }
    if ($l -match 'AXRTEST FRONT') { GoFront }
    if ($l -match 'AXRTEST BACK') { GoBack }
    if ($l -match 'AXRTEST INPUT (\w+) (-?\d+) (-?\d+)') { if ($front) { DoInput $Matches[1] $Matches[2] $Matches[3] } else { "INPUT skipped: no focus" } }
    if ($l -match 'Warning Message: (.*)') {
      if ($age - $lastWarning -gt 3) { $boxText = $Matches[1] }
      $lastWarning = $age; $boxUntil = $age + 12
    }
    if ($l -match 'AXRTEST DONE') { $deadline = Get-Date }
  }
  if ($age -lt $boxUntil -or ($boxText -and -not $missionSeen)) {
    if (BoxOpen) { $boxSeen++ } else { $boxSeen = 0 }
    if ($boxSeen -ge 2) {
      Shot 'message_box'
      "RESULT: a message box of the game stopped the run: $boxText"
      $stoppedByBox = $true
      break
    }
  }
}
if ($server) {
  if ($server.HasExited) { "RESULT: the server ended by itself" } else { Stop-Process -Id $server.Id -Force; "stopped server $($server.Id)" }
  $server.WaitForExit(15000) | Out-Null
  Get-ChildItem $sprof -Filter *.rpt | Sort-Object LastWriteTime | Select-Object -Last 1 | Copy-Item -Destination (Join-Path $S 'server.rpt') -Force
}
if ($front) { GoBack }
if ($p.HasExited) { "the game ended by itself, exit code 0x$('{0:X}' -f $p.ExitCode)" }
if (-not $missionSeen -and -not $stoppedByBox) { "RESULT: the mission never ran" }
$peak = 0
if (-not $p.HasExited) { $p.Refresh(); $peak = [Math]::Round($p.PeakWorkingSet64 / 1GB, 2); Stop-Process -Id $p.Id -Force; "stopped $($p.Id)" }
$p.WaitForExit(15000) | Out-Null
$t = "{0:yyyy-MM-dd HH:mm} axr={11} phase={1} bwsk={2}:{12} {3}x{4} ui={5}: window {6:N1} s, index built {7:N1} s, mission {8:N1} s, peak RAM {9} GB | {10}" -f $started, $Phase, [bool]$Bwsk, $Width, $Height, $UiScale, $tWindow, $tIndex, $tMission, $peak, $indexLine.Trim(), (-not $NoAxr), ($(if ($Bwsk) { $parts -join '+' } else { '-' }))
$t
Add-Content -Path $timing -Value $t -Encoding utf8
$rpt = Get-ChildItem $prof -Filter *.rpt -ErrorAction SilentlyContinue | Sort-Object LastWriteTime | Select-Object -Last 1
if ($rpt) { Copy-Item $rpt.FullName (Join-Path $S 'last.rpt') -Force }
if ($Keep) {
  $run = Join-Path $S "runs\$Keep"
  if (Test-Path $run) { Remove-Item $run -Recurse -Force }
  New-Item -ItemType Directory -Force $run | Out-Null
  Copy-Item (Join-Path $shots '*.png') $run -ErrorAction SilentlyContinue
  if (Test-Path $log) { Copy-Item $log $run }
  if ($rpt) { Copy-Item $rpt.FullName (Join-Path $run 'arma.rpt') }
  "kept in $run"
}
