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
administrator rights needed. Use a normal (not Administrator) window, or browsy installs for the Administrator account.

## Install on Linux (x64)

```sh
curl -fsSL https://raw.githubusercontent.com/codepoint-vc/wubly-releases/main/install.sh | sh
```

On Debian, Ubuntu and Mint it installs the `.deb` with apt, which asks for your password. On other distributions it
puts the AppImage at `~/.local/bin/browsy`. To get the AppImage on Debian too, run it as `curl -fsSL … | BROWSY_FORMAT=appimage sh`.

## macOS

Not available yet. The same `install.sh` will install it once a release includes a Mac build.
