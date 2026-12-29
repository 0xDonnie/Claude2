# Runs the real scripts on Windows against a stand-in Claude.exe (Claude itself is not installed in CI).
$ErrorActionPreference = 'Stop'
$root = Split-Path $PSScriptRoot
function Assert($ok, $what) { if (-not $ok) { throw "FAILED: $what" }; "ok: $what" }

$box = Join-Path $env:TEMP "claude2 test $PID"
$env:APPDATA      = Join-Path $box 'Roaming'
$env:LOCALAPPDATA = Join-Path $box 'Local'
$env:CLAUDE2_NO_DIALOG = '1'
$env:CLAUDE_CONFIG_DIR = 'original'
New-Item -ItemType Directory -Force "$box\pkg\app", $env:APPDATA, $env:LOCALAPPDATA | Out-Null

$desktop = [Environment]::GetFolderPath('Desktop')
New-Item -ItemType Directory -Force $desktop | Out-Null
$lnk = Join-Path $desktop 'Claude 2.lnk'
# The test installs and removes this shortcut, so never run it over a real one.
$lnk3 = Join-Path $desktop 'Claude 3.lnk'
if (Test-Path $lnk3) { throw "'$lnk3' already exists: run this test on a PC without Claude 3 installed." }
if (Test-Path $lnk) { throw "'$lnk' already exists: run this test on a PC without Claude 2 installed." }
$installed = Join-Path $env:LOCALAPPDATA 'ClaudeAccount2'

# Without Claude, both scripts must fail clearly.
function global:Get-AppxPackage { param($Name) }
foreach ($script in 'Install.ps1', 'Start-Claude2.ps1') {
    $message = ''
    try { & "$root\$script" } catch { $message = $_.Exception.Message }
    Assert ($message -like '*was not found*') "$script reports that Claude is missing"
}

# Stand-in: writes down its arguments and config folder, then stays open.
$code = @'
using System; using System.IO; using System.Threading;
class P { static void Main(string[] a) {
  var dir = AppDomain.CurrentDomain.BaseDirectory;
  File.WriteAllText(Path.Combine(dir, "tmp.txt"), string.Join("|", a) + "\n" + Environment.GetEnvironmentVariable("CLAUDE_CONFIG_DIR"));
  File.Move(Path.Combine(dir, "tmp.txt"), Path.Combine(dir, "out.txt"));
  Thread.Sleep(60000); } }
'@
Set-Content "$box\fake.cs" $code
& "$env:SystemRoot\Microsoft.NET\Framework64\v4.0.30319\csc.exe" /nologo "/out:$box\pkg\app\Claude.exe" "$box\fake.cs"
Assert ($LASTEXITCODE -eq 0) 'stand-in compiled'
$global:Pkg = "$box\pkg"
function global:Get-AppxPackage { param($Name) [pscustomobject]@{ InstallLocation = $global:Pkg } }

& "$root\Install.ps1"
Assert (Test-Path "$installed\Start-Claude2.ps1") 'launcher installed'
$s = (New-Object -ComObject WScript.Shell).CreateShortcut($lnk)
Assert ($s.Arguments -like "*$installed\Start-Claude2.ps1*") 'shortcut points to the launcher'
Assert ($s.IconLocation -like '*claude2.ico,0') 'shortcut uses the copied icon'
Add-Type -AssemblyName System.Drawing
Assert ((New-Object System.Drawing.Icon "$installed\claude2.ico").Width -gt 0) 'icon file is valid'

Assert ((& "$installed\Start-Claude2.ps1" -Check) -like 'NOT RUNNING*') 'check before start'
& "$installed\Start-Claude2.ps1"
for ($i = 0; $i -lt 40 -and -not (Test-Path "$box\pkg\app\out.txt"); $i++) { Start-Sleep -Milliseconds 250 }
$out = Get-Content "$box\pkg\app\out.txt"
Assert ($out[0] -eq "--user-data-dir=$env:APPDATA\Claude-Account2") 'own data folder, also with spaces in the path'
Assert ($out[1] -eq "$env:USERPROFILE\.claude-account2") 'own Claude Code folder'
Assert ($env:CLAUDE_CONFIG_DIR -eq 'original') 'caller environment unchanged'
Assert ((& "$installed\Start-Claude2.ps1" -Check) -like 'SEPARATE*') 'check after start'
Get-Process Claude | Where-Object Path -eq "$box\pkg\app\Claude.exe" | Stop-Process

# A third Claude must be separate from the second and leave it alone.
$before = @(Get-ChildItem $installed -File) + @(Get-Item $lnk) | Get-FileHash | ForEach-Object Hash
Remove-Item "$box\pkg\app\out.txt"
$installed3 = Join-Path $env:LOCALAPPDATA 'ClaudeAccount3'
& "$root\Install.ps1" -Number 3
$s3 = (New-Object -ComObject WScript.Shell).CreateShortcut($lnk3)
Assert ($s3.Arguments -like "*$installed3\Start-Claude3.ps1`" -Number 3") 'Claude 3 shortcut points to its own launcher'
& "$installed3\Start-Claude3.ps1" -Number 3
for ($i = 0; $i -lt 40 -and -not (Test-Path "$box\pkg\app\out.txt"); $i++) { Start-Sleep -Milliseconds 250 }
$out = Get-Content "$box\pkg\app\out.txt"
Assert ($out[0] -eq "--user-data-dir=$env:APPDATA\Claude-Account3") 'Claude 3 has its own data folder'
Assert ($out[1] -eq "$env:USERPROFILE\.claude-account3") 'Claude 3 has its own Claude Code folder'
Assert ((& "$installed3\Start-Claude3.ps1" -Number 3 -Check) -like 'SEPARATE: Claude 3*') 'check sees Claude 3'
Assert ((& "$installed\Start-Claude2.ps1" -Check) -like 'NOT RUNNING*') 'check does not mistake Claude 3 for Claude 2'
Get-Process Claude | Where-Object Path -eq "$box\pkg\app\Claude.exe" | Stop-Process
& "$root\Uninstall.ps1" -Number 3
Assert (-not (Test-Path $lnk3) -and -not (Test-Path $installed3)) 'Claude 3 removed'
$after = @(Get-ChildItem $installed -File) + @(Get-Item $lnk) | Get-FileHash | ForEach-Object Hash
Assert ("$before" -eq "$after") 'Claude 2 untouched by installing and removing Claude 3'

$data = New-Item -ItemType Directory -Force "$env:APPDATA\Claude-Account2"
& "$root\Uninstall.ps1"
Assert (-not (Test-Path $lnk)) 'shortcut removed'
Assert (-not (Test-Path $installed)) 'launcher removed'
Assert (Test-Path $data.FullName) 'account data kept'
'All checks passed.'
