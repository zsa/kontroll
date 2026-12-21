# mic-light.ps1: light one keyboard key while any app is using the microphone.
# Needs Kontroll 2.0 or later.
$Kontroll = "$HOME\kontroll\kontroll.exe"   # where you put kontroll.exe (or on your PATH)
$Led      = 17                              # LED number from the LED index map
$Color    = 'ff0000'                        # no "#"
$Relight  = 10                              # seconds between re-lighting the key while the mic is on

# If kontroll.exe isn't where $Kontroll says, use the first one on your PATH.
if (-not (Test-Path $Kontroll -PathType Leaf)) {
  $Kontroll = Get-Command kontroll.exe -CommandType Application -ErrorAction SilentlyContinue |
    Select-Object -First 1 -ExpandProperty Source
}
if (-not $Kontroll) {
  throw 'Kontroll not found. Change $Kontroll at the top of this script to where kontroll.exe is, or put it on your PATH.'
}

function Set-MicLight {
  & $Kontroll set-rgb --led $Led --color $Color | Out-Null
  # Whole keyboard instead: & $Kontroll set-rgb-all --color $Color | Out-Null
}

$MicKey = 'Software\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\microphone'

# An app is using the mic right now if it has a start time and no stop time yet.
function Test-KeyInUse([Microsoft.Win32.RegistryKey]$Key) {
  $start = $Key.GetValue('LastUsedTimeStart', 0)
  $stop  = $Key.GetValue('LastUsedTimeStop', -1)
  ($start -is [long]) -and ($start -ne 0) -and ($stop -is [long]) -and ($stop -eq 0)
}

function Test-MicInUse {
  $root = [Microsoft.Win32.Registry]::CurrentUser.OpenSubKey($MicKey)
  if ($null -eq $root) { return $false }
  try {
    foreach ($name in $root.GetSubKeyNames()) {
      $sub = $root.OpenSubKey($name)
      if ($null -eq $sub) { continue }
      try {
        if ($name -eq 'NonPackaged') {
          # Desktop apps: one subkey per program.
          foreach ($exe in $sub.GetSubKeyNames()) {
            $app = $sub.OpenSubKey($exe)
            if ($null -eq $app) { continue }
            try { if (Test-KeyInUse $app) { return $true } } finally { $app.Close() }
          }
        } elseif (Test-KeyInUse $sub) { return $true }   # Store apps
      } finally { $sub.Close() }
    }
  } finally { $root.Close() }
  return $false
}

$wasOn = $null
$lastLit = [DateTime]::UtcNow
while ($true) {
  $on = Test-MicInUse
  if ($on -ne $wasOn) {
    if ($on) { Set-MicLight } else { & $Kontroll restore-rgb-leds | Out-Null }
    if ($LASTEXITCODE -eq 0) { $wasOn = $on }   # if the keyboard isn't plugged in, try again next time
    $lastLit = [DateTime]::UtcNow
  } elseif ($on -and ([DateTime]::UtcNow - $lastLit).TotalSeconds -ge $Relight) {
    # While the mic is on, light the key again now and then. If another recipe, such
    # as the focus timer, puts your normal lighting back, that turns the key off too.
    Set-MicLight
    $lastLit = [DateTime]::UtcNow
  }
  Start-Sleep -Milliseconds 1500
}
