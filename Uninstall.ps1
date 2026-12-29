<#
.SYNOPSIS
  Removes the shortcut and launcher of an extra Claude. Keeps that account's data.
.PARAMETER Number
  Which extra Claude to remove, from 2 to 9. The default is 2.
#>
[CmdletBinding()]
param([ValidateRange(2, 9)][int]$Number = 2)

$ErrorActionPreference = 'Stop'
$installDir = Join-Path $env:LOCALAPPDATA "ClaudeAccount$Number"
$files = @(
    (Join-Path ([Environment]::GetFolderPath('Desktop')) "Claude $Number.lnk")
    (Join-Path $installDir "Start-Claude$Number.ps1")
    (Join-Path $installDir "claude$Number.ico")
)
$files | Where-Object { Test-Path -LiteralPath $_ } | ForEach-Object { Remove-Item -LiteralPath $_ }

# Remove the folder only if nothing else is in it.
if ((Test-Path -LiteralPath $installDir) -and -not (Get-ChildItem -LiteralPath $installDir -Force)) {
    Remove-Item -LiteralPath $installDir
}

"Claude $Number launcher removed. That account's data is still in:"
"  $(Join-Path $env:APPDATA "Claude-Account$Number")"
"  $(Join-Path $env:USERPROFILE ".claude-account$Number")"
"Close Claude $Number and delete those two folders by hand if you no longer want them."
