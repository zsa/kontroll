# kb-focus.ps1: fills a row of keys over a focus session, then flashes.
# Usage: kb-focus.ps1 25    start a 25-minute session
#        kb-focus.ps1 stop  stop the session and restore the lighting
param([string]$Minutes = '25')

$Kontroll = "$HOME\kontroll\kontroll.exe"          # where you put kontroll.exe (or on your PATH)
$Leds     = 0, 1, 2, 3, 4, 5, 26, 27, 28, 29, 30, 31   # Voyager top row
$Fill     = 'ff6a00'   # orange: time that has passed
$Empty    = '1a1a1a'   # dim grey: time still to go
$Done     = '00c853'   # green: the flash at the end
$Repaint  = 15         # seconds between repaints of the whole row
$PidFile  = Join-Path $env:TEMP 'kb-focus.pid'

# If kontroll.exe isn't where $Kontroll says, use the first one on your PATH.
if (-not (Test-Path $Kontroll -PathType Leaf)) {
  $Kontroll = Get-Command kontroll.exe -CommandType Application -ErrorAction SilentlyContinue |
    Select-Object -First 1 -ExpandProperty Source
}
if (-not $Kontroll) {
  throw 'Kontroll not found. Change $Kontroll at the top of this script to where kontroll.exe is, or put it on your PATH.'
}

function k { & $Kontroll @args | Out-Null }

# Paints the row: the first $filled keys orange, the rest dim grey.
function Paint-Row([int]$filled) {
  for ($i = 0; $i -lt $Leds.Count; $i++) {
    $color = if ($i -lt $filled) { $Fill } else { $Empty }
    k set-rgb --led $Leds[$i] --color $color
  }
}

# Times are in ms since $start, by the clock, so the time spent talking to the
# keyboard doesn't make the session run long.
function Get-Elapsed { ([DateTime]::UtcNow - $start).TotalMilliseconds }
function Wait-Until([double]$ms) {
  $d = $ms - (Get-Elapsed)
  if ($d -gt 0) { Start-Sleep -Milliseconds ([int]$d) }
}

function Stop-Running {
  if (-not (Test-Path $PidFile)) { return }
  $old = Get-Process -Id (Get-Content $PidFile) -ErrorAction SilentlyContinue
  # Only stop the process if it's still PowerShell, not something that reused the ID.
  if ($old -and $old.ProcessName -match '^(powershell|pwsh)$') { Stop-Process -Id $old.Id }
  Remove-Item $PidFile -ErrorAction SilentlyContinue
}

if ($Minutes -eq 'stop') {
  Stop-Running
  k restore-rgb-leds
  return
}

$m = 0
if (-not [int]::TryParse($Minutes, [ref]$m) -or $m -lt 1) {
  Write-Error 'Usage: kb-focus.ps1 <minutes> | kb-focus.ps1 stop'
  exit 1
}

Stop-Running
Set-Content $PidFile $PID
try {
  $start = [DateTime]::UtcNow
  k set-rgb-all --color 000000
  Paint-Row 0

  # One more key fills every (session length / number of keys). In between, the
  # whole row is repainted every $Repaint seconds: if another recipe, such as the
  # mic indicator, puts your normal lighting back, that wipes the row, and this
  # brings it back.
  $total = $m * 60000
  $filled = 0
  $nextRepaint = $Repaint * 1000
  while ($filled -lt $Leds.Count) {
    $nextFill = $total * ($filled + 1) / $Leds.Count
    if ($nextFill -le $nextRepaint) {
      Wait-Until $nextFill
      k set-rgb --led $Leds[$filled] --color $Fill
      $filled++
    } else {
      Wait-Until $nextRepaint
      Paint-Row $filled
      $nextRepaint = (Get-Elapsed) + $Repaint * 1000
    }
  }

  foreach ($i in 1..3) {
    k set-rgb-all --color $Done;   Start-Sleep -Milliseconds 400
    k set-rgb-all --color 000000;  Start-Sleep -Milliseconds 400
  }
} finally {
  k restore-rgb-leds
  Remove-Item $PidFile -ErrorAction SilentlyContinue
}
