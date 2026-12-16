# Home PC control

This repo is the control point for Kawmaine's home PC. The machine name is `home-box`. Hardware on that box is an RTX 3090 Ti, Ryzen 7 7700X3D, and 32 GB of RAM. Antigravity is the local app that already holds the setup memory.

This conversation can stay in the cloud. Work on the PC happens only after `home-box` is connected and a helper agent is running on that machine.

## When the user says start

Treat `start`, `Start`, or a close equivalent as the home-PC connect signal.

1. List connected personal machines. `home-box` is online only while `cursor-agent worker start` is running on that PC.
2. If no machine is connected, say the PC is not reachable from this chat yet. Give the one home command and stop. Do not claim the machine was inventoried or changed.
   - Windows PowerShell: download `scripts/start-home.ps1` and run it with `powershell -NoProfile -ExecutionPolicy Bypass -File`. The exact three lines are in `HOME.md`.
   - After that branch is merged, the same script lives on `main`.
   - Linux or macOS: `curl -fsSL https://raw.githubusercontent.com/Kawmaine/Kawmaine/cursor/home-pc-start-2127/scripts/start-home.sh | bash`
3. If `home-box` is connected, request access when this project is not already approved for it, then start or reuse one helper agent on that machine.
4. Ask the helper to run the read-only inventory and return: OS, GPU, whether Antigravity and `agy` are installed, which local AI tools are present, and the Antigravity project or conversation it used for setup memory. Do not install, delete, or edit during this first connect unless the worker itself cannot stay up.
5. Reply here with what the PC can do now. After that, later prompts in this conversation can name what to use or edit.

## When the user says use my computer

`use my computer`, `on my computer`, or naming a local tool means the work runs on `home-box`.

- Edit or inspect files, apps, and local tools on that PC.
- For generation, use the local AI setup that is actually installed. Ask Antigravity first when the task depends on how the machine was already set up. Prefer `agy -p` from the Antigravity project that holds that memory. Use `--continue` only when the user wants the latest Antigravity thread. Do not pass `--dangerously-skip-permissions`.
- If Antigravity cannot do the generation, use the installed local tool the user named, or the tool the inventory found for that job.
- Save outputs on the PC and return the files in this chat.
- If `home-box` is offline, say so and give the start command again. Do not generate a substitute in the cloud and present it as a local result.

## Limits

- Cloud planning does not by itself run on the home GPU. Local generation happens only when the helper agent runs the local tool on `home-box`.
- Do not print API keys, tokens, or other secrets found on the machine.
- Do not reinstall the local AI stack unless the user asks.
- Confirm before deleting files or making an irreversible system change.
