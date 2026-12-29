<#
.SYNOPSIS
  Opens an extra Claude Desktop window with its own account ("Claude 2", "Claude 3"...).
.PARAMETER Number
  Which extra Claude to open, from 2 to 9. The default is 2.
.PARAMETER Check
  Does not start anything: tells you whether that Claude is running separately.
#>
[CmdletBinding()]
param(
    [ValidateRange(2, 9)][int]$Number = 2,
    [switch]$Check
)

$ErrorActionPreference = 'Stop'
$dataDir   = Join-Path $env:APPDATA "Claude-Account$Number"
$configDir = Join-Path $env:USERPROFILE ".claude-account$Number"

if ($Check) {
    $running = Get-CimInstance Win32_Process -Filter "Name='claude.exe'" |
        Where-Object { $_.CommandLine -like "*Claude-Account$Number*" }
    if ($running) { "SEPARATE: Claude $Number is running with its own data folder." }
    else { "NOT RUNNING: no Claude window is using the Claude $Number data folder." }
    return
}

try {
    # The install path contains the version number, so look it up on every start.
    $exe = Get-AppxPackage -Name 'Claude*' |
        ForEach-Object { Join-Path $_.InstallLocation 'app\Claude.exe' } |
        Where-Object { Test-Path -LiteralPath $_ } |
        Select-Object -First 1
    if (-not $exe) {
        throw 'Claude Desktop was not found. Install it from https://claude.com/download and try again.'
    }

    # Only this process and the Claude window it starts see this variable.
    $previous = $env:CLAUDE_CONFIG_DIR
    $env:CLAUDE_CONFIG_DIR = $configDir
    try {
        Start-Process -FilePath $exe -ArgumentList "--user-data-dir=`"$dataDir`""
    }
    finally {
        $env:CLAUDE_CONFIG_DIR = $previous
    }
}
catch {
    # The shortcut runs hidden, so an error has to be shown in a window.
    if ($env:CLAUDE2_NO_DIALOG) { throw }
    Add-Type -AssemblyName System.Windows.Forms
    [void][System.Windows.Forms.MessageBox]::Show($_.Exception.Message, "Claude $Number")
    exit 1
}
