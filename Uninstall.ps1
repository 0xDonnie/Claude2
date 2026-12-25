<#
.SYNOPSIS
  Removes the "Claude 2" shortcut and launcher. Keeps the second account's data.
#>
[CmdletBinding()]
param()

$ErrorActionPreference = 'Stop'
$installDir = Join-Path $env:LOCALAPPDATA 'ClaudeAccount2'
$files = @(
    (Join-Path ([Environment]::GetFolderPath('Desktop')) 'Claude 2.lnk')
    (Join-Path $installDir 'Start-Claude2.ps1')
    (Join-Path $installDir 'claude2.ico')
)
$files | Where-Object { Test-Path -LiteralPath $_ } | ForEach-Object { Remove-Item -LiteralPath $_ }

# Remove the folder only if nothing else is in it.
if ((Test-Path -LiteralPath $installDir) -and -not (Get-ChildItem -LiteralPath $installDir -Force)) {
    Remove-Item -LiteralPath $installDir
}

'Claude 2 launcher removed. The second account''s data is still in:'
"  $(Join-Path $env:APPDATA 'Claude-Account2')"
"  $(Join-Path $env:USERPROFILE '.claude-account2')"
'Close Claude 2 and delete those two folders by hand if you no longer want them.'
