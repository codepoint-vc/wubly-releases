# browsy releases

Installers for browsy are under [Releases](../../releases).

## Install on Windows

In Command Prompt (cmd):

```bat
curl -fsSLo "%TEMP%\browsy-install.cmd" https://raw.githubusercontent.com/codepoint-vc/wubly-releases/main/install.cmd && "%TEMP%\browsy-install.cmd"
```

Or in PowerShell:

```powershell
irm https://raw.githubusercontent.com/codepoint-vc/wubly-releases/main/install.ps1 | iex
```

Either one downloads the latest installer, checks its sha256, and runs it. It installs for the current user, with no
administrator rights needed.
