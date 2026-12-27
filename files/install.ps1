# Looney Windows Install. Started by Install.cmd. Undo with Undo.cmd.
# -Preview shows every step and changes nothing.  -Yes skips the questions (and installs no extra apps).
param([switch]$Preview, [switch]$Yes)
$ErrorActionPreference = 'Stop'
. "$PSScriptRoot\common.ps1"
$Host.UI.RawUI.WindowTitle = 'Looney Windows Install'
$script:problems = @()

function Step($n, $text) {
  $total = 7; $full = [int](24 * $n / $total)
  Write-Host ''
  Write-Host ('  [' + ('#' * $full) + ('-' * (24 - $full)) + "]  Step $n of $total") -ForegroundColor DarkGray
  Write-Host "  $text" -ForegroundColor White
}
function Good($t) { Write-Host "    OK   $t" -ForegroundColor Green }
function Info($t) { Write-Host "         $t" -ForegroundColor Gray }
function Bad($t)  { Write-Host "    !!   $t" -ForegroundColor Yellow; $script:problems += $t }
function Ask($q)  { if ($Yes -or $Preview) { return $false }; return ((Read-Host "    $q  (type Y or N, then press Enter)") -match '^\s*y') }
function Stop-Here($t) { Write-Host ''; Write-Host "  STOPPED: $t" -ForegroundColor Yellow; Write-Host '  Nothing was changed.' -ForegroundColor Gray; exit 1 }

Write-Host ''
Write-Host '  LOONEY WINDOWS INSTALL' -ForegroundColor White
Write-Host '  Black and silver theme, new top bar, new launcher.' -ForegroundColor Gray
if ($Preview) { Write-Host '  PREVIEW: nothing will be changed.' -ForegroundColor Cyan }

# ---- Step 1: can this PC run it?
Step 1 'Checking your PC'
$build = [Environment]::OSVersion.Version.Build
if ($build -lt 22000) { Stop-Here 'This needs Windows 11. Your PC has an older Windows.' }
if ($env:PROCESSOR_ARCHITECTURE -ne 'AMD64') { Stop-Here 'This needs a normal 64-bit Intel or AMD PC.' }
if (-not (Test-Path "$PSScriptRoot\nocturne\app\Nocturne.exe")) { Stop-Here 'Some files are missing. Right-click the ZIP, choose "Extract All", then run Install.cmd from the new folder.' }
if ((Test-Path $Home2) -and -not (Test-Path $Marker)) { Stop-Here "There is already a folder $Home2 that this installer did not make. Rename or move it first." }
Good "Windows 11 (build $build)"
if (-not $Yes -and -not $Preview) {
  Write-Host ''
  Info 'This will change your wallpaper, colours, mouse pointer, sounds and a few settings,'
  Info 'and put a new bar at the top instead of the Windows taskbar.'
  Info 'Your files are not touched. Undo.cmd puts your old settings back.'
  Write-Host ''
  if (-not (Ask 'Ready to start?')) { Stop-Here 'You chose not to start.' }
}

# ---- Step 2: free Microsoft parts the bar needs
Step 2 'Getting the Microsoft parts the bar needs'
$winget = Get-Command winget -ErrorAction SilentlyContinue
function Get-App($id, $name) {
  if ($Preview) { Info "would install $name"; return $true }
  if (-not $winget) { Bad "$name was not installed: winget is missing. Open the Microsoft Store, update 'App Installer', then run Install.cmd again."; return $false }
  Info "installing $name (if Windows asks for permission, click Yes)"
  & winget install --id $id -e --source winget --silent --accept-package-agreements --accept-source-agreements | Out-Null
  $code = $LASTEXITCODE
  if ($code -eq 0 -or $code -eq -1978335189 -or $code -eq -1978335135) { Good $name; return $true }   # done / already newest / already there
  Bad "$name did not install (code $code)"; return $false
}
function Has-DotNet { [bool](Get-ChildItem "$env:ProgramFiles\dotnet\shared\Microsoft.WindowsDesktop.App" -Directory -Filter '10.*' -ErrorAction SilentlyContinue) }
if (Has-DotNet) { Good '.NET 10 is already here' } else { [void](Get-App 'Microsoft.DotNet.DesktopRuntime.10' '.NET 10 Desktop Runtime') }
if (Test-Path "$env:WINDIR\System32\vcruntime140_1.dll") { Good 'Visual C++ is already here' } else { [void](Get-App 'Microsoft.VCRedist.2015+.x64' 'Visual C++ Runtime') }
if (-not $Preview -and -not (Has-DotNet)) { Stop-Here 'The bar cannot run without .NET 10. Check your internet, then run Install.cmd again.' }

# ---- Step 3: copy
Step 3 'Copying the theme'
if ($Preview) { Info "would copy the theme to $Home2" }
else {
  Stop-Nocturne
  New-Item -ItemType Directory -Force $Home2 | Out-Null
  Set-Content $Marker 'Made by Looney Windows Install. Undo.cmd removes this folder.' -Encoding ASCII
  robocopy "$PSScriptRoot\nocturne" $Home2 /E /NFL /NDL /NJH /NJS /NP | Out-Null
  if ($LASTEXITCODE -ge 8) { Bad 'Some files could not be copied. Close other programs and run Install.cmd again.' }
  Info "preparing the Alt+Tab pictures (this can take a few minutes)"
  $p = Start-Process "$Home2\app\Nocturne.exe" "--raws `"$Home2\app\art`"" -PassThru; [void]$p.Handle
  if (-not $p.WaitForExit(600000)) { $p.Kill(); Bad "The Alt+Tab pictures were not finished. Run Install.cmd again." } elseif ($p.ExitCode) { Bad "The Alt+Tab pictures could not be made. Everything else works." }
  Copy-Item "$PSScriptRoot\wallpaper\moon-eclipse.png" "$Home2\moon-eclipse.png" -Force
  Get-ChildItem $Home2 -Recurse -File | Unblock-File
  Good $Home2
}

# ---- Step 4: the look. Every old value is saved before it is changed.
Step 4 'Changing the look'
$cp = 'HKCU:\Control Panel'; $cv = 'HKCU:\Software\Microsoft\Windows\CurrentVersion'
Save-And-Set "$cv\Themes\Personalize" AppsUseLightTheme 0
Save-And-Set "$cv\Themes\Personalize" SystemUsesLightTheme 0
Save-And-Set "$cv\Themes\Personalize" ColorPrevalence 0
Save-And-Set "$cv\Themes\Personalize" EnableTransparency 0
$pal = [byte[]](0xF5,0xF5,0xF5,0, 0xE8,0xE8,0xE8,0, 0xD9,0xD9,0xD9,0, 0xC8,0xC8,0xC8,0, 0x8F,0x8F,0x8F,0, 0x5C,0x5C,0x5C,0, 0x34,0x34,0x34,0, 0x9A,0x9A,0x9A,0)
Save-And-Set "$cv\Explorer\Accent" AccentPalette $pal Binary
Save-And-Set "$cv\Explorer\Accent" AccentColorMenu -7368817
Save-And-Set "$cv\Explorer\Accent" StartColorMenu -10724260
Save-And-Set 'HKCU:\Software\Microsoft\Windows\DWM' AccentColor -7368817
Save-And-Set 'HKCU:\Software\Microsoft\Windows\DWM' ColorizationColor -997224561
Save-And-Set 'HKCU:\Software\Microsoft\Windows\DWM' ColorizationAfterglow -997224561
Save-And-Set "$cp\Desktop" AutoColorization '0' String
Good 'dark mode, black and silver colours'
Save-And-Set "$cp\Desktop" WallpaperStyle '10' String
Save-And-Set "$cp\Desktop" TileWallpaper '0' String
Save-And-Set "$cp\Desktop" WallPaper "$Home2\moon-eclipse.png" String
Good 'wallpaper'
$roles = [ordered]@{ AppStarting='working.ani'; Arrow='arrow.ani'; Crosshair='cross.ani'; Hand='link.ani'; Help='help.ani'; IBeam='text.ani'; No='no.ani'; NWPen='pen.cur'
  SizeAll='move.ani'; SizeNESW='nesw.ani'; SizeNS='ns.ani'; SizeNWSE='nwse.ani'; SizeWE='we.ani'; UpArrow='up.cur'; Wait='busy.ani'; Pin='pin.ani'; Person='person.ani' }
foreach ($r in $roles.Keys) { Save-And-Set "$cp\Cursors" $r "$Home2\theme\cursors\flux\$($roles[$r])" String }
Save-And-Set "$cp\Cursors" '(default)' 'Nocturne Flux' String
Good 'mouse pointer'
$sounds = [ordered]@{ '.Default'='default'; DeviceConnect='device-connect'; DeviceDisconnect='device-disconnect'; DeviceFail='device-fail'; MailBeep='mail'
  'Notification.Default'='notify'; 'Notification.IM'='message'; 'Notification.Mail'='mail'; 'Notification.Reminder'='reminder'; 'Notification.SMS'='message'; PrintComplete='print'
  SystemAsterisk='asterisk'; SystemExclamation='exclamation'; SystemHand='stop'; SystemNotification='system'; SystemQuestion='question'; WindowsLogoff='logoff'; WindowsLogon='logon'; WindowsUnlock='unlock' }
foreach ($s in $sounds.Keys) { Save-And-Set "HKCU:\AppEvents\Schemes\Apps\.Default\$s\.Current" '(default)' "$Home2\theme\sounds\nocturne-$($sounds[$s]).wav" String }
Save-And-Set 'HKCU:\AppEvents\Schemes\Apps\Explorer\EmptyRecycleBin\.Current' '(default)' "$Home2\theme\sounds\nocturne-recycle.wav" String
Good 'sounds'

# ---- Step 5: small, safe settings
Step 5 "Tweaks"
Save-And-Set 'HKCU:\Software\Microsoft\GameBar' AutoGameModeEnabled 1
Good 'Game Mode on'
Save-And-Set 'HKCU:\System\GameConfigStore' GameDVR_Enabled 0
Save-And-Set "$cv\GameDVR" AppCaptureEnabled 0
Good 'background game recording off (Xbox Game Bar clips)'
Save-And-Set "$cp\Desktop" MenuShowDelay '100' String
Good 'menus open faster'
Save-And-Set "$cv\Explorer\Advanced" HideFileExt 0
Good 'file endings are shown (.jpg, .exe ...)'
foreach ($n in 'SubscribedContent-338388Enabled','SubscribedContent-338389Enabled','SubscribedContent-338393Enabled','SubscribedContent-353694Enabled','SubscribedContent-353696Enabled','SilentInstalledAppsEnabled','SystemPaneSuggestionsEnabled') {
  Save-And-Set "$cv\ContentDeliveryManager" $n 0 }
Good "Windows ads and tips off"
foreach ($x in @(
  @("$cp\Keyboard", "KeyboardDelay", "0", "String"),
  @("HKCU:\Software\Microsoft\GameBar", "UseNexusForGameBarEnabled", 0, "DWord"), @("HKCU:\Software\Microsoft\GameBar", "ShowStartupPanel", 0, "DWord"),
  @("$cv\Search", "BingSearchEnabled", 0, "DWord"), @("$cv\SearchSettings", "IsDeviceSearchHistoryEnabled", 0, "DWord"),
  @("$cv\SearchSettings", "IsMSACloudSearchEnabled", 0, "DWord"), @("$cv\SearchSettings", "IsAADCloudSearchEnabled", 0, "DWord"),
  @("$cv\AdvertisingInfo", "Enabled", 0, "DWord"), @("$cv\Privacy", "TailoredExperiencesWithDiagnosticDataEnabled", 0, "DWord"),
  @("$cv\UserProfileEngagement", "ScoobeSystemSettingEnabled", 0, "DWord"), @("$cv\Explorer\Advanced", "ShowSyncProviderNotifications", 0, "DWord"),
  @("$cv\Explorer\Advanced", "Start_IrisRecommendations", 0, "DWord"), @("HKCU:\Software\Microsoft\Siuf\Rules", "NumberOfSIUFInPeriod", 0, "DWord"),
  @("HKCU:\Software\Microsoft\InputPersonalization", "RestrictImplicitTextCollection", 1, "DWord"), @("HKCU:\Software\Microsoft\InputPersonalization", "RestrictImplicitInkCollection", 1, "DWord"),
  @("HKCU:\Control Panel\International\User Profile", "HttpAcceptLanguageOptOut", 1, "DWord"))) { Save-And-Set $x[0] $x[1] $x[2] $x[3] }
Good "less tracking, no web results in Windows search, no Game Bar pop-ups, faster keyboard"
if (Ask 'For gamers: turn mouse acceleration OFF? (your mouse will feel different)') {
  Save-And-Set "$cp\Mouse" MouseSpeed '0' String; Save-And-Set "$cp\Mouse" MouseThreshold1 '0' String; Save-And-Set "$cp\Mouse" MouseThreshold2 '0' String
  Good 'mouse acceleration off'
}
if ($Preview) { & "$PSScriptRoot\tweaks-admin.ps1" | ForEach-Object { Info $_ } }
elseif (Ask "Gaming and speed tweaks for the whole PC? (recommended, Windows will ask for permission: click Yes)") {
  try {
    $a = Start-Process powershell.exe "-NoProfile -ExecutionPolicy Bypass -File `"$PSScriptRoot\tweaks-admin.ps1`" -Apply -SaveDir `"$SaveDir`"" -Verb RunAs -WindowStyle Hidden -PassThru -Wait
    if ($a.ExitCode -eq 0) { Good "gaming and speed tweaks" } else { Bad "Some gaming tweaks could not be set. Everything else works." }
  } catch { Bad "Gaming tweaks skipped: Windows did not get permission." }
}
if (Ask "Remove preinstalled apps like Solitaire, News, Clipchamp and Office ads? (you can get them back in the Microsoft Store)") {
  foreach ($n in Get-Content "$PSScriptRoot\remove-apps.txt" | Where-Object { $_ -match "^[A-Za-z0-9]+\.[A-Za-z0-9.]+$" }) { Get-AppxPackage $n | Remove-AppxPackage -ErrorAction SilentlyContinue }
  Good "preinstalled apps removed"
}
if (-not $Preview) { Update-Look }

# ---- Step 6: apps
Step 6 'Extra apps (you choose)'
$apps = @(Get-Content "$PSScriptRoot\apps.txt" | Where-Object { $_ -match '\|' -and $_ -notmatch '^\s*#' } | ForEach-Object { $a, $b = $_ -split '\|', 2; [pscustomobject]@{ Id = $a.Trim(); Name = $b.Trim() } })
for ($i = 0; $i -lt $apps.Count; $i++) { Write-Host ('    {0,2}  {1}' -f ($i + 1), $apps[$i].Name) }
if ($Yes -or $Preview) { Info 'skipped' }
else {
  $pick = Read-Host '    Type the numbers you want, like 1 3 5. Or just press Enter for none'
  $nums = @([regex]::Matches($pick, '\d+') | ForEach-Object { [int]$_.Value } | Where-Object { $_ -ge 1 -and $_ -le $apps.Count } | Select-Object -Unique)
  foreach ($n in $nums) { [void](Get-App $apps[$n - 1].Id $apps[$n - 1].Name) }
}

# ---- Step 7: start
Step 7 'Starting your new bar'
Save-And-Set "$cv\Run" Nocturne "`"$Home2\app\Nocturne.exe`"" String
if ($Preview) { Info 'would start the new bar'; Write-Host ''; Write-Host '  PREVIEW DONE. Nothing was changed.' -ForegroundColor Cyan; exit 0 }
Start-Process "$Home2\app\Nocturne.exe"
Start-Sleep 6
if (Get-Process Nocturne -ErrorAction SilentlyContinue) { Good 'the bar is running' } else { Bad 'The bar did not start. Restart the PC. If it still does not start, run Undo.cmd.' }

# So Undo works even if the download folder is deleted.
Copy-Item "$PSScriptRoot\undo.ps1", "$PSScriptRoot\tweaks-admin.ps1", "$PSScriptRoot\common.ps1" $SaveDir -Force
$cmd = "@echo off`r`npowershell -NoProfile -ExecutionPolicy Bypass -File `"%LOCALAPPDATA%\LooneyWindowsInstall\undo.ps1`"`r`npause`r`n"
[IO.File]::WriteAllText((Join-Path ([Environment]::GetFolderPath('Desktop')) 'Undo Looney Windows.cmd'), $cmd, [Text.Encoding]::ASCII)

Write-Host ''
if ($script:problems.Count) {
  Write-Host '  DONE, but look at this:' -ForegroundColor Yellow
  $script:problems | ForEach-Object { Write-Host "    - $_" -ForegroundColor Yellow }
} else { Write-Host '  ALL DONE. Everything worked.' -ForegroundColor Green }
Write-Host '  Press the Windows key to open the launcher.' -ForegroundColor White
Write-Host '  Restart the PC once so every program picks up the new look.' -ForegroundColor White
Write-Host '  Do not like it? Double-click "Undo Looney Windows" on your desktop.' -ForegroundColor Gray
