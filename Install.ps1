<#
.SYNOPSIS
  Installs the launcher for an extra Claude and puts its shortcut on the desktop.
.DESCRIPTION
  No administrator rights needed. Does not modify Claude Desktop or your account data.
.PARAMETER Number
  Which extra Claude to install, from 2 to 9. The default is 2. Each one is independent.
#>
[CmdletBinding()]
param([ValidateRange(2, 9)][int]$Number = 2)

$ErrorActionPreference = 'Stop'

$exe = Get-AppxPackage -Name 'Claude*' |
    ForEach-Object { Join-Path $_.InstallLocation 'app\Claude.exe' } |
    Where-Object { Test-Path -LiteralPath $_ } |
    Select-Object -First 1
if (-not $exe) {
    throw 'Claude Desktop was not found. Install it from https://claude.com/download, then run this again.'
}

$installDir = Join-Path $env:LOCALAPPDATA "ClaudeAccount$Number"
New-Item -ItemType Directory -Force -Path $installDir | Out-Null
$launcher = Join-Path $installDir "Start-Claude$Number.ps1"
Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'Start-Claude2.ps1') -Destination $launcher -Force
Unblock-File -LiteralPath $launcher

# Keep our own copy of the icon: the original path disappears when Claude updates.
$icon = "$exe,0"
try {
    Add-Type -AssemblyName System.Drawing
    $source = [System.Drawing.Icon]::ExtractAssociatedIcon($exe)
    $bitmap = $source.ToBitmap()
    $png = New-Object System.IO.MemoryStream
    $bitmap.Save($png, [System.Drawing.Imaging.ImageFormat]::Png)
    $bytes = $png.ToArray()

    # An .ico file is a 22-byte header followed by the PNG image.
    $ico = New-Object System.IO.MemoryStream
    $w = New-Object System.IO.BinaryWriter($ico)
    $w.Write([uint16]0); $w.Write([uint16]1); $w.Write([uint16]1)
    $w.Write([byte]$bitmap.Width); $w.Write([byte]$bitmap.Height)
    $w.Write([byte]0); $w.Write([byte]0)
    $w.Write([uint16]1); $w.Write([uint16]32)
    $w.Write([uint32]$bytes.Length); $w.Write([uint32]22)
    $w.Write($bytes); $w.Flush()

    $iconFile = Join-Path $installDir "claude$Number.ico"
    [System.IO.File]::WriteAllBytes($iconFile, $ico.ToArray())
    $icon = "$iconFile,0"
}
catch {
    Write-Warning "Could not copy the icon, using the one inside Claude: $($_.Exception.Message)"
}

$shortcut = Join-Path ([Environment]::GetFolderPath('Desktop')) "Claude $Number.lnk"
$s = (New-Object -ComObject WScript.Shell).CreateShortcut($shortcut)
$s.TargetPath = "$env:SystemRoot\System32\WindowsPowerShell\v1.0\powershell.exe"
$s.Arguments = "-NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File `"$launcher`" -Number $Number"
$s.WorkingDirectory = $env:USERPROFILE
$s.IconLocation = $icon
$s.Description = "Claude Desktop, account $Number"
$s.Save()

"Done. Shortcut created: $shortcut"
'Read "First sign-in" in the README before you sign in to the new account.'
