# Gets a Windows 11 stick made with Microsoft's Media Creation Tool ready: your own user name and PC name,
# and Looney Windows Install starts by itself after Windows is installed. It never erases or formats anything.
param([string]$Drive, [string]$UserName, [string]$PcName)
$ErrorActionPreference = 'Stop'
$root = Split-Path $PSScriptRoot -Parent
function Stop-Here($t) { Write-Host ''; Write-Host "  STOPPED: $t" -ForegroundColor Yellow; exit 1 }

Write-Host ''; Write-Host '  MAKE THE WINDOWS STICK READY' -ForegroundColor White
if (-not (Test-Path "$root\files\nocturne\app\Nocturne.exe")) { Stop-Here 'Some files are missing. Extract the whole ZIP first.' }

# Only removable drives that already hold the Windows installer are offered.
$sticks = @([IO.DriveInfo]::GetDrives() | Where-Object { $_.DriveType -eq 'Removable' -and $_.IsReady -and (Test-Path "$($_.Name)sources\boot.wim") -and (Test-Path "$($_.Name)setup.exe") })
if (-not $sticks) { Stop-Here 'No Windows 11 stick found. Make one first with the Media Creation Tool (step 1 of the guide), then run this again.' }
if ($Drive) { $stick = $sticks | Where-Object { $_.Name[0] -eq $Drive.ToUpper()[0] }; if (-not $stick) { Stop-Here "Drive $Drive is not a Windows 11 stick." } }
elseif ($sticks.Count -eq 1) { $stick = $sticks[0] }
else {
  $sticks | ForEach-Object { Write-Host "    $($_.Name)  $($_.VolumeLabel)  $([int]($_.TotalSize / 1GB)) GB" }
  $l = Read-Host '  Which stick? Type its letter'
  $stick = $sticks | Where-Object { $l -and $_.Name[0] -eq $l.Trim().ToUpper()[0] }
  if (-not $stick) { Stop-Here 'That letter is not in the list.' }
}
Write-Host "  Using the stick $($stick.Name) ($([int]($stick.TotalSize / 1GB)) GB)" -ForegroundColor Gray
if ($stick.AvailableFreeSpace -lt 200MB) { Stop-Here 'The stick is full. It needs 200 MB free.' }
$answer = "$($stick.Name)autounattend.xml"
if ((Test-Path $answer) -and -not (Select-String $answer -Pattern 'Looney Windows Install' -Quiet)) { Stop-Here 'This stick already has its own autounattend.xml. It was not touched.' }

while (-not $UserName) {
  $u = (Read-Host '  Your user name (letters and numbers, like Alex)').Trim()
  if ($u -match '^[A-Za-z0-9][A-Za-z0-9 _-]{0,18}[A-Za-z0-9]$|^[A-Za-z0-9]$' -and $u -notmatch '^(administrator|guest|defaultaccount|system)$') { $UserName = $u } else { Write-Host '  Please use 1 to 20 letters or numbers.' -ForegroundColor Yellow }
}
while (-not $PcName) {
  $p = (Read-Host '  A name for the PC (no spaces, like ALEX-PC)').Trim()
  if ($p -match '^(?!\d+$)[A-Za-z0-9]([A-Za-z0-9-]{0,13}[A-Za-z0-9])?$' -and $p -ne $UserName) { $PcName = $p } else { Write-Host '  Up to 15 letters, numbers or "-", and not the same as your user name.' -ForegroundColor Yellow }
}
if ($UserName -notmatch '^[A-Za-z0-9 _-]{1,20}$' -or $PcName -notmatch '^[A-Za-z0-9-]{1,15}$' -or $PcName -eq $UserName) { Stop-Here 'That name does not work in Windows.' }

Write-Host '  Copying. Please wait...'
robocopy $root "$($stick.Name)Looney-Windows-Install" /E /XD .git pictures /NFL /NDL /NJH /NJS /NP | Out-Null
if ($LASTEXITCODE -ge 8) { Stop-Here 'Copying failed. Try another USB port.' }
$xml = [IO.File]::ReadAllText("$PSScriptRoot\autounattend-template.xml").Replace('@@USER@@', $UserName).Replace('@@PC@@', $PcName)
[void][xml]$xml
[IO.File]::WriteAllText($answer, $xml, (New-Object Text.UTF8Encoding $false))
Write-Host ''; Write-Host '  DONE. The stick is ready.' -ForegroundColor Green
Write-Host "  User: $UserName    PC: $PcName    (no password yet: set one after the install)"
Write-Host '  Next: go to "Install Windows" in the guide.'
