# Claude2

**Two Claude Desktop apps on one Windows PC, each signed in to its own account.**

[Leggi in italiano](README.it.md)

Claude Desktop keeps one account open at a time. Claude2 adds a second icon to your desktop, "Claude 2", that opens the same app with a separate sign-in. Your normal Claude icon keeps working exactly as before, and both windows can stay open side by side.

This is an unofficial tool. It is not made, endorsed or supported by Anthropic.

## Install

You need Windows 10 or 11 with [Claude Desktop](https://claude.com/download) already installed. Administrator rights are not needed.

1. Download the ZIP from the [latest release](https://github.com/0xDonnie/Claude2/releases/latest) and extract it.
2. Double-click `Install.cmd`. Windows may warn you because the file came from the internet; the scripts are short and you can read them first.
3. Open **Claude 2** from the desktop and follow the next section.

You can delete the extracted folder afterwards.

## A third Claude, or more

Double-click `Install-Claude3.cmd` to add a "Claude 3" icon with its own account. It uses its own folders, so Claude and Claude 2 stay as they are. For more, up to 9, run this from the extracted folder with the number you want:

```powershell
powershell -ExecutionPolicy Bypass -File .\Install.ps1 -Number 4
```

The rest of this page says "Claude 2". For another one, change the 2 in the names of the folders and files to its number, and add `-Number 3` (or your number) to the commands.

## First sign-in

Do this once per PC for each extra Claude, and keep only the window you are signing in to waiting for a code. The sign-in link normally opens the first Claude window, which can sign your first account out, so the link has to be opened somewhere else.

1. In the **Claude 2** window, type the email of the second account and continue with email. Avoid the Google button, which may send you back to the first app.
2. In the email you receive, do not click the sign-in button. Right-click it and copy the link address.
3. Open a private browser window (Ctrl+Shift+N in Chrome or Edge) and paste the link. If the browser asks to open Claude, press **Cancel**.
4. Type the 6-digit code you see into the **Claude 2** window.

Never share that link or code: they give access to your account.

## How it works

Claude Desktop is an Electron app, so it accepts Chromium's `--user-data-dir` option. A different data folder means a different sign-in and a separate running instance. The launcher finds the installed app and starts it with that option. It also sets `CLAUDE_CONFIG_DIR` for that window only, so that Claude Code settings and history do not mix between the two accounts.

| | Claude | Claude 2 |
|---|---|---|
| App data and sign-in | default folder | `%APPDATA%\Claude-Account2` |
| Claude Code | `%USERPROFILE%\.claude` | `%USERPROFILE%\.claude-account2` |

The app itself is not copied or changed. Its path contains the version number, so the launcher looks it up every time and keeps working when Claude updates.

## Good to know

Claude 2 starts empty, so connect your folders and local MCP servers again in it. `CLAUDE.md` files inside your projects are read by both accounts. Avoid having both accounts edit the same folder at the same time.

Always open the second account from the **Claude 2** icon. If you pin its window to the taskbar, that pin may open the first account instead.

Other people report that [Cowork can run in only one profile at a time](https://github.com/vodongha/claude-desktop-clone). I have not tested this.

Do not copy the two account folders to another PC, because they contain your sign-in. Install Claude2 there and sign in again.

## If something goes wrong

If one account keeps signing the other out, both windows are probably using the same data folder. With Claude 2 open, run this in PowerShell:

```powershell
powershell -ExecutionPolicy Bypass -File "$env:LOCALAPPDATA\ClaudeAccount2\Start-Claude2.ps1" -Check
```

`SEPARATE` means Claude 2 is running on its own. `NOT RUNNING` means the windows you see all belong to the first account: open Claude 2 from its icon and check again.

## Uninstall

From the extracted folder, run:

```powershell
powershell -ExecutionPolicy Bypass -File .\Uninstall.ps1
```

This removes the icon and the launcher but keeps the second account's data. To remove that too, close Claude 2 and delete the two "Claude 2" folders in the table above. The first account is not touched.

## What has been tested

The launch method was used on a real Windows PC with Claude Desktop 20.3155.1.0 (the MSIX install) and two accounts. The scripts in this repository are tested automatically on Windows with a stand-in for Claude, in Windows PowerShell 5.1 and PowerShell 7. A future Claude update could still break the method.

## Credits and license

The `--user-data-dir` technique was already known: see [claude-desktop-clone](https://github.com/vodongha/claude-desktop-clone), which supports more than two profiles. Claude2 is released under the [MIT license](LICENSE).
