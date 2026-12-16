# Home PC

When you get home, run one command on the PC, leave that worker running, then come back to the Grok Build chat and say `start`.

The local AI stays on the G drive. On `start`, this chat reads Antigravity for how that setup works, then you can ask it to generate, update the setup, answer questions, or download and install something.

The PC has to be on and signed in. This chat cannot power the machine on or start the worker by itself. If the worker is already running, you can send those requests before you get home.

## Windows

Open PowerShell on the signed-in desktop:

```powershell
$dest = Join-Path $env:TEMP "start-home.ps1"
irm https://raw.githubusercontent.com/Kawmaine/Kawmaine/cursor/home-pc-start-2127/scripts/start-home.ps1 -OutFile $dest
powershell -NoProfile -ExecutionPolicy Bypass -File $dest
```

## Linux or macOS

```bash
curl -fsSL https://raw.githubusercontent.com/Kawmaine/Kawmaine/cursor/home-pc-start-2127/scripts/start-home.sh | bash
```

The first run may open a browser so `cursor-agent` can sign in with the same account as this chat. After the worker says it is connected, reply `start` in the chat.

To start the worker automatically the next time you sign in:

```powershell
& "$env:USERPROFILE\Kawmaine\scripts\start-home.ps1" -Autostart
```

```bash
bash "$HOME/Kawmaine/scripts/start-home.sh" --autostart
```

After that, power the PC on, sign in, and say `start` in the chat.
