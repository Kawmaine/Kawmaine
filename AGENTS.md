# Home PC control

This repo is the control point for Kawmaine's home PC. The machine name is `home-box`. Hardware on that box is an RTX 3090 Ti, Ryzen 7 7700X3D, and 32 GB of RAM.

The local AI setup lives on the G drive. Antigravity holds the memory of how that setup was built. Use Antigravity to learn the setup. Run generation, updates, downloads, and installs with the tools and files on the PC, especially `G:`.

This conversation can stay in the cloud. Work on the PC happens only after `home-box` is connected and a helper agent is running on that machine.

## When the user says start

Treat `start`, `Start`, or a close equivalent as the home-PC connect signal.

1. List connected personal machines. `home-box` is online only while `cursor-agent worker start` is running on that PC.
2. If no machine is connected, say the PC is not reachable from this chat yet. Give the home command from `HOME.md` and stop. Do not claim the machine was inventoried or changed.
3. If `home-box` is connected, request access when this project is not already approved for it, then start or reuse one helper agent on that machine.
4. Ask the helper to run the read-only inventory, including the top of `G:`. Then ask Antigravity, with `agy -p`, how the G-drive local AI is set up: folders, apps, models, launch commands, and anything already installed. Save a non-secret briefing on the PC at `%LOCALAPPDATA%\home-box\setup.md` on Windows, or `~/.local/state/home-box/setup.md` elsewhere. Do not pass `--dangerously-skip-permissions`.
5. Do not install, delete, or edit during this first connect unless the worker itself cannot stay up.
6. Reply here with the G-drive layout, the tools Antigravity described, and what this chat can do next.

## After the PC is connected

The user can ask from this chat, including before they are home, as long as the PC is on and `home-box` is still connected.

- Generate with the local AI on the G drive. Follow the briefing and the actual folders on `G:`. Return the output files in this chat.
- Answer questions about the setup from the briefing, Antigravity, and the files on the PC.
- Update the setup the user names.
- Download software, models, or other files and install or place them where the user asked.
- If the user names a path, tool, or model, use that. Otherwise use the location the briefing recorded for that job.

If `home-box` is offline, say the PC has to be on and connected first. Give the start command again. Do not present a cloud result as a local generation, download, or install.

## Limits

- Antigravity is the setup guide. The local AI runs from the G drive and the tools installed for it.
- Cloud planning does not by itself use the home GPU or write files onto the PC.
- Do not print API keys, tokens, or other secrets found on the machine or in Antigravity.
- Do not reinstall the local AI stack unless the user asks.
- Confirm before deleting files or making an irreversible system change.
