# Connect this PC to the Grok Build chat as home-box.
param(
  [switch]$Autostart
)

$ErrorActionPreference = "Stop"
$RepoUrl = "https://github.com/Kawmaine/Kawmaine.git"
$RepoDir = if ($env:HOME_BOX_DIR) { $env:HOME_BOX_DIR } else { Join-Path $env:USERPROFILE "Kawmaine" }
$WorkerName = "home-box"
$LogDir = Join-Path $env:LOCALAPPDATA "home-box"
$LogFile = Join-Path $LogDir "worker.log"

function Find-CursorAgent {
  $cmd = Get-Command cursor-agent -ErrorAction SilentlyContinue
  if ($cmd) { return $cmd.Source }
  $candidates = @(
    (Join-Path $env:LOCALAPPDATA "cursor-agent\cursor-agent.exe"),
    (Join-Path $env:USERPROFILE ".local\bin\cursor-agent.exe")
  )
  foreach ($candidate in $candidates) {
    if (Test-Path $candidate) { return $candidate }
  }
  return $null
}

if (-not (Get-Command git -ErrorAction SilentlyContinue)) {
  throw "Git for Windows is required. Install it, then run this script again."
}

$cursorAgent = Find-CursorAgent
if (-not $cursorAgent) {
  Write-Output "Installing the Grok Build CLI."
  irm "https://cursor.com/install?win32=true" | iex
  $cursorAgent = Find-CursorAgent
}
if (-not $cursorAgent) {
  throw "cursor-agent is still not available. Open a new PowerShell window and run this script again."
}

if (-not (Test-Path (Join-Path $RepoDir ".git"))) {
  Write-Output "Cloning $RepoUrl to $RepoDir"
  git clone $RepoUrl $RepoDir
} else {
  git -C $RepoDir fetch origin
}

$statusText = (& $cursorAgent status 2>&1 | Out-String)
$signedOut = $statusText -match "not logged|not signed|logged out|unauthenticated|login required"
$signedIn = (-not $signedOut) -and ($statusText -match "logged in|signed in|@")
if (-not $signedIn) {
  Write-Output "Sign in with the same account as the Grok Build chat."
  & $cursorAgent login
}

New-Item -ItemType Directory -Force -Path $LogDir | Out-Null

$existing = Get-CimInstance Win32_Process -ErrorAction SilentlyContinue |
  Where-Object { $_.CommandLine -match "worker" -and $_.CommandLine -match "start" -and $_.Name -match "cursor-agent|agent" }

if ($existing) {
  Write-Output "home-box worker is already running."
} else {
  Write-Output "Starting home-box from the signed-in desktop. Leave this PC signed in."
  $argList = @(
    "worker",
    "--computer-use",
    "--name", $WorkerName,
    "--worker-dir", $RepoDir,
    "--idle-release-timeout", "0",
    "start"
  )
  $proc = Start-Process -FilePath $cursorAgent -ArgumentList $argList -WorkingDirectory $RepoDir -RedirectStandardOutput $LogFile -RedirectStandardError (Join-Path $LogDir "worker.err.log") -PassThru
  Start-Sleep -Seconds 3
  if ($proc.HasExited) {
    Write-Output "Worker exited. Log: $LogFile"
    if (Test-Path $LogFile) { Get-Content $LogFile -Tail 40 }
    $errLog = Join-Path $LogDir "worker.err.log"
    if (Test-Path $errLog) { Get-Content $errLog -Tail 40 }
    throw "home-box worker failed to stay running."
  }
}

if ($Autostart) {
  $taskName = "Grok Build home-box"
  $scriptPath = Join-Path $RepoDir "scripts\start-home.ps1"
  if (-not (Test-Path $scriptPath)) {
    $scriptPath = $MyInvocation.MyCommand.Path
  }
  $action = New-ScheduledTaskAction -Execute "powershell.exe" -Argument "-NoProfile -ExecutionPolicy Bypass -File `"$scriptPath`""
  $trigger = New-ScheduledTaskTrigger -AtLogOn -User $env:USERNAME
  Register-ScheduledTask -TaskName $taskName -Action $action -Trigger $trigger -Force | Out-Null
  Write-Output "Autostart enabled for this user."
}

Write-Output ""
Write-Output "home-box is starting."
Write-Output "Go back to the Grok Build chat and say: start"
Write-Output "Log: $LogFile"
