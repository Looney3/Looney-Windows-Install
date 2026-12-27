# The tweaks that need administrator rights. Started by install.ps1 (-Apply) and undo.ps1 (-Undo).
# No switch: only shows what it would change. Never touches antivirus, firewall, Windows Update, security prompts or drivers.
param([switch]$Apply, [switch]$Undo, [string]$SaveDir = (Join-Path $env:LOCALAPPDATA 'LooneyWindowsInstall'))
$ErrorActionPreference = 'Stop'
$file = Join-Path $SaveDir 'old-settings-admin.json'
$sys = 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile'
$pol = 'HKLM:\SOFTWARE\Policies\Microsoft'
$ctl = 'HKLM:\SYSTEM\CurrentControlSet\Control'
$reg = @(
  @($sys, 'SystemResponsiveness', 'DWord', 10, 'more CPU time for games'),
  @($sys, 'NetworkThrottlingIndex', 'DWord', -1, 'no network limit while media plays'),
  @("$sys\Tasks\Games", 'GPU Priority', 'DWord', 8, 'games first'),
  @("$sys\Tasks\Games", 'Priority', 'DWord', 6, 'games first'),
  @("$sys\Tasks\Games", 'Scheduling Category', 'String', 'High', 'games first'),
  @("$ctl\Session Manager\Power", 'HiberbootEnabled', 'DWord', 0, 'Fast Startup off: every start is a clean start'),
  @("$ctl\FileSystem", 'LongPathsEnabled', 'DWord', 1, 'long file names work'),
  @("$pol\Windows\AdvertisingInfo", 'DisabledByGroupPolicy', 'DWord', 1, 'no advertising ID'),
  @("$pol\Windows\DataCollection", 'DoNotShowFeedbackNotifications', 'DWord', 1, 'no feedback pop-ups'),
  @("$pol\Windows\Windows Search", 'EnableDynamicContentInWSB', 'DWord', 0, 'no promos in search'),
  @("$pol\Windows\System", 'PublishUserActivities', 'DWord', 0, 'no activity history'),
  @("$pol\Windows\System", 'UploadUserActivities', 'DWord', 0, 'no activity history'),
  @("$pol\Edge", 'EdgeShoppingAssistantEnabled', 'DWord', 0, 'no shopping pop-ups in Edge'),
  @("$pol\Edge", 'ShowRecommendationsEnabled', 'DWord', 0, 'no promos in Edge'),
  @("$pol\Edge", 'ShowMicrosoftRewards', 'DWord', 0, 'no Rewards prompts in Edge'),
  @("$pol\Edge", 'HideFirstRunExperience', 'DWord', 1, 'no Edge welcome tour')
)
$w = '\Microsoft\Windows\'
$tasks = @(
  @("${w}Application Experience\", 'Microsoft Compatibility Appraiser'),
  @("${w}Application Experience\", 'ProgramDataUpdater'),
  @("${w}Autochk\", 'Proxy'),
  @("${w}Customer Experience Improvement Program\", 'Consolidator'),
  @("${w}Customer Experience Improvement Program\", 'UsbCeip'),
  @("${w}Feedback\Siuf\", 'DmClient'),
  @("${w}Feedback\Siuf\", 'DmClientOnScenarioDownload')
)
$high = '8c5e7fda-e8bf-4a96-9a85-a6e23a8c635c'
function Get-Plan { [regex]::Match("$(powercfg /getactivescheme)", '[0-9a-f]{8}(-[0-9a-f]{4}){3}-[0-9a-f]{12}').Value }
$laptop = [bool](Get-CimInstance Win32_Battery -ErrorAction SilentlyContinue)

if (-not $Apply -and -not $Undo) {
  foreach ($r in $reg) { "would set $($r[1]) = $($r[3])  ($($r[4]))" }
  "would turn off $($tasks.Count) usage-report tasks and the DiagTrack service"
  if ($laptop) { 'power plan stays (this is a laptop)' } else { 'would use the High performance power plan' }
  exit 0
}
if (-not ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) { 'Needs administrator rights.'; exit 5 }

$bad = 0
if ($Apply) {
  if (-not (Test-Path $file)) {      # the first run only: remember how it was
    $old = [ordered]@{ Reg = @(); Tasks = @(); Plan = (Get-Plan); Service = $null }
    foreach ($r in $reg) {
      $k = Get-Item -LiteralPath $r[0] -ErrorAction SilentlyContinue; $had = $k -and ($k.GetValueNames() -contains $r[1])
      $old.Reg += [pscustomobject]@{ Path = $r[0]; Name = $r[1]; Had = [bool]$had; Kind = $(if ($had) { "$($k.GetValueKind($r[1]))" }); Value = $(if ($had) { $k.GetValue($r[1]) }) }
    }
    foreach ($t in $tasks) { $x = Get-ScheduledTask -TaskPath $t[0] -TaskName $t[1] -ErrorAction SilentlyContinue; if ($x) { $old.Tasks += [pscustomobject]@{ Name = $t[1]; On = ("$($x.State)" -ne 'Disabled') } } }
    $sv = Get-Service DiagTrack -ErrorAction SilentlyContinue; if ($sv) { $old.Service = "$($sv.StartType)" }
    New-Item -ItemType Directory -Force $SaveDir | Out-Null
    $old | ConvertTo-Json -Depth 5 | Set-Content $file -Encoding UTF8
  }
  foreach ($r in $reg) {
    try { if (-not (Test-Path -LiteralPath $r[0])) { New-Item -Path $r[0] -Force | Out-Null }; New-ItemProperty -LiteralPath $r[0] -Name $r[1] -Value $r[3] -PropertyType $r[2] -Force | Out-Null }
    catch { $bad++ }
  }
  foreach ($t in $tasks) { if (Get-ScheduledTask -TaskPath $t[0] -TaskName $t[1] -ErrorAction SilentlyContinue) { try { Disable-ScheduledTask -TaskPath $t[0] -TaskName $t[1] | Out-Null } catch { $bad++ } } }
  if (Get-Service DiagTrack -ErrorAction SilentlyContinue) { try { Set-Service DiagTrack -StartupType Disabled; Stop-Service DiagTrack -Force } catch { $bad++ } }
  if (-not $laptop -and "$(powercfg /list)" -match $high) { powercfg /setactive $high }
} else {
  if (-not (Test-Path $file)) { exit 0 }
  $old = Get-Content $file -Raw | ConvertFrom-Json
  # Only settings from the lists above are ever put back, whatever the file says.
  foreach ($r in $reg) {
    $o = $old.Reg | Where-Object { $_.Path -eq $r[0] -and $_.Name -eq $r[1] } | Select-Object -First 1
    if (-not $o) { continue }
    try {
      if ($o.Had) { New-ItemProperty -LiteralPath $r[0] -Name $r[1] -Value $o.Value -PropertyType $o.Kind -Force | Out-Null }
      else { Remove-ItemProperty -LiteralPath $r[0] -Name $r[1] -ErrorAction SilentlyContinue }
    } catch { $bad++ }
  }
  foreach ($t in $tasks) { $o = $old.Tasks | Where-Object { $_.Name -eq $t[1] -and $_.On }; if ($o) { try { Enable-ScheduledTask -TaskPath $t[0] -TaskName $t[1] | Out-Null } catch { $bad++ } } }
  if ($old.Service -in 'Automatic', 'Manual') { try { Set-Service DiagTrack -StartupType $old.Service } catch { $bad++ } }
  if ($old.Plan -match '^[0-9a-f-]{36}$') { powercfg /setactive $old.Plan }
  if ($bad -eq 0) { Remove-Item $file -Force }
}
exit $(if ($bad) { 1 } else { 0 })
