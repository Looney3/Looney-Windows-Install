# Shared by install.ps1 and undo.ps1.
$Home2   = Join-Path $env:USERPROFILE 'Nocturne'
$Marker  = Join-Path $Home2 'looney-windows-install.txt'
$SaveDir = Join-Path $env:LOCALAPPDATA 'LooneyWindowsInstall'
$SaveFile = Join-Path $SaveDir 'old-settings.json'
if (-not (Get-Variable Preview -ErrorAction SilentlyContinue)) { $Preview = $false }

# Remembers the value a setting had BEFORE the first install, then changes it. A second install never overwrites that memory.
function Save-And-Set($path, $name, $value, $type = 'DWord') {
  if ($Preview) { return }
  $key = if ($name -eq '(default)') { '' } else { $name }
  $all = @(Read-Saved)
  if (-not ($all | Where-Object { $_.Path -eq $path -and $_.Name -eq $key })) {
    $old = [pscustomobject]@{ Path = $path; Name = $key; Had = $false; Kind = ''; Value = $null }
    if (Test-Path -LiteralPath $path) {
      $item = Get-Item -LiteralPath $path
      if ($item.GetValueNames() -contains $key) {
        $old.Had = $true; $old.Kind = "$($item.GetValueKind($key))"
        $old.Value = $item.GetValue($key, $null, 'DoNotExpandEnvironmentNames')
      }
    }
    New-Item -ItemType Directory -Force $SaveDir | Out-Null
    ConvertTo-Json @($all + $old) -Depth 4 | Set-Content $SaveFile -Encoding UTF8
  }
  Write-Value $path $key $value $type
}
function Read-Saved { if (Test-Path $SaveFile) { $x = Get-Content $SaveFile -Raw | ConvertFrom-Json; foreach ($i in $x) { $i } } }
function Write-Value($path, $key, $value, $type) {
  if (-not (Test-Path -LiteralPath $path)) { New-Item -Path $path -Force | Out-Null }
  $k = [Microsoft.Win32.Registry]::CurrentUser.OpenSubKey($path.Substring(6), $true)
  try {
    if ($type -eq 'Binary') { $value = [byte[]]@($value) } elseif ($type -eq 'DWord') { $value = [int]$value }
    $k.SetValue($key, $value, [Microsoft.Win32.RegistryValueKind]$type)
  } finally { $k.Close() }
}
function Update-Look {
  if (-not ('Looney.Native' -as [type])) {
    Add-Type -Namespace Looney -Name Native -MemberDefinition @'
[DllImport("user32.dll", CharSet = CharSet.Unicode)] public static extern bool SystemParametersInfo(int a, int b, string c, int d);
[DllImport("user32.dll")] public static extern bool SystemParametersInfo(int a, int b, int[] c, int d);
[DllImport("user32.dll", CharSet = CharSet.Unicode)] public static extern IntPtr SendMessageTimeout(IntPtr h, uint m, UIntPtr w, string l, uint f, uint t, out UIntPtr r);
'@ }
  $wp = (Get-Item 'HKCU:\Control Panel\Desktop').GetValue('WallPaper')
  [void][Looney.Native]::SystemParametersInfo(0x14, 0, "$wp", 3)               # wallpaper
  [void][Looney.Native]::SystemParametersInfo(0x57, 0, [NullString]::Value, 0)  # mouse pointers
  [void][Looney.Native]::SystemParametersInfo(0x17, [int](Get-Item "HKCU:\Control Panel\Keyboard").GetValue("KeyboardDelay", 1), [NullString]::Value, 0)
  $m = Get-Item "HKCU:\Control Panel\Mouse"
  [void][Looney.Native]::SystemParametersInfo(0x04, 0, [int[]]@([int]$m.GetValue('MouseThreshold1', 6), [int]$m.GetValue('MouseThreshold2', 10), [int]$m.GetValue('MouseSpeed', 1)), 0)
  $r = [UIntPtr]::Zero
  foreach ($a in 'ImmersiveColorSet', 'WindowsThemeElement') { [void][Looney.Native]::SendMessageTimeout([IntPtr]0xffff, 0x1A, [UIntPtr]::Zero, $a, 2, 3000, [ref]$r) }
}
# Closes only the bar in our own folder. It gives the Windows taskbar back by itself.
function Stop-Nocturne {
  $exe = Join-Path $Home2 'app\Nocturne.exe'
  $mine = { Get-Process Nocturne, nocturne-rs -ErrorAction SilentlyContinue | Where-Object { $_.Path -like "$Home2\app\*" } }
  if (-not (& $mine)) { return }
  Start-Process $exe '--exit' -Wait
  for ($i = 0; $i -lt 20 -and (& $mine); $i++) { Start-Sleep -Milliseconds 300 }
  & $mine | Stop-Process -Force -ErrorAction SilentlyContinue
  Start-Process $exe '--restore-taskbar' -Wait
}
