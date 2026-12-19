# Samples the test game's memory every 5 s into a CSV until the file named by -Stop exists.
# time, private MB, working set MB, GPU dedicated MB (Windows performance counter)
param([Parameter(Mandatory)][string]$Out, [Parameter(Mandatory)][string]$Stop)
"time,private_mb,ws_mb,gpu_mb" | Set-Content -Encoding utf8 $Out
while (-not (Test-Path $Stop)) {
  $p = Get-CimInstance Win32_Process -Filter "Name='arma3_x64.exe'" | Where-Object { $_.CommandLine -match 'name=axrtest' } | Select-Object -First 1
  if ($p) {
    $proc = Get-Process -Id $p.ProcessId -ErrorAction SilentlyContinue
    $gpu = ''
    try {
      $c = Get-Counter "\GPU Process Memory(pid_$($p.ProcessId)*)\Dedicated Usage" -ErrorAction Stop
      $gpu = [math]::Round((($c.CounterSamples | Measure-Object CookedValue -Sum).Sum) / 1MB)
    } catch {}
    if ($proc) { "{0:HH:mm:ss},{1},{2},{3}" -f (Get-Date), [math]::Round($proc.PrivateMemorySize64 / 1MB), [math]::Round($proc.WorkingSet64 / 1MB), $gpu | Add-Content -Encoding utf8 $Out }
  }
  Start-Sleep 5
}
