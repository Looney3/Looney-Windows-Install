# Puts back every setting the installer changed and removes the bar.
$ErrorActionPreference = 'Stop'
. "$PSScriptRoot\common.ps1"
Write-Host ''; Write-Host '  UNDO LOONEY WINDOWS INSTALL' -ForegroundColor White
if (-not (Test-Path $SaveFile)) { Write-Host '  Nothing to undo: no saved settings were found on this PC.' -ForegroundColor Yellow; exit 1 }
if ((Read-Host '  Put your old Windows look back?  (type Y or N, then press Enter)') -notmatch '^\s*y') { '  Nothing was changed.'; exit 0 }
Stop-Nocturne
Write-Host '    OK   bar closed, Windows taskbar back' -ForegroundColor Green
$bad = 0
foreach ($o in @(Read-Saved)) {
  try {
    if ($o.Had) { Write-Value $o.Path $o.Name $o.Value $o.Kind }
    elseif (Test-Path -LiteralPath $o.Path) { $k = [Microsoft.Win32.Registry]::CurrentUser.OpenSubKey($o.Path.Substring(6), $true); $k.DeleteValue($o.Name, $false); $k.Close() }
  } catch { $bad++; Write-Host "    !!   $($o.Path) $($o.Name): $($_.Exception.Message)" -ForegroundColor Yellow }
}
Update-Look
Write-Host '    OK   old colours, wallpaper, pointer, sounds and settings are back' -ForegroundColor Green
if (Test-Path (Join-Path $SaveDir "old-settings-admin.json")) {
  Write-Host "         Windows asks for permission to undo the gaming tweaks: click Yes" -ForegroundColor Gray
  try {
    $a = Start-Process powershell.exe "-NoProfile -ExecutionPolicy Bypass -File `"$PSScriptRoot\tweaks-admin.ps1`" -Undo -SaveDir `"$SaveDir`"" -Verb RunAs -WindowStyle Hidden -PassThru -Wait
    if ($a.ExitCode) { throw "code $($a.ExitCode)" }; Write-Host "    OK   gaming tweaks undone" -ForegroundColor Green
  } catch { $bad++; Write-Host "    !!   The gaming tweaks were not undone. Run Undo again and click Yes." -ForegroundColor Yellow }
}
if (Test-Path $Marker) { Remove-Item $Home2 -Recurse -Force -ErrorAction SilentlyContinue; Write-Host '    OK   theme folder removed' -ForegroundColor Green }
if ($bad -eq 0) {
  Remove-Item $SaveFile -Force
  Remove-Item (Join-Path ([Environment]::GetFolderPath('Desktop')) 'Undo Looney Windows.cmd') -Force -ErrorAction SilentlyContinue
}
Write-Host ''; Write-Host '  DONE. Restart the PC once.' -ForegroundColor Green
Write-Host '  Apps you picked, .NET and Visual C++ stay. Remove them in Settings > Apps if you want.' -ForegroundColor Gray
