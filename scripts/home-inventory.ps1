# Read-only snapshot of the home PC. Does not print secrets.
$ErrorActionPreference = "Continue"

Write-Output "os=$([System.Environment]::OSVersion.VersionString)"
Write-Output "hostname=$env:COMPUTERNAME"
Write-Output "user=$env:USERNAME"

$nvidia = Get-Command nvidia-smi -ErrorAction SilentlyContinue
if ($nvidia) {
  & nvidia-smi --query-gpu=name,memory.total,driver_version --format=csv,noheader
} else {
  Write-Output "gpu=nvidia-smi not found"
}

foreach ($tool in @("cursor-agent", "agent", "agy", "ollama", "ffmpeg", "python")) {
  $cmd = Get-Command $tool -ErrorAction SilentlyContinue
  if ($cmd) {
    Write-Output "tool $tool=yes path=$($cmd.Source)"
  } else {
    Write-Output "tool $tool=no"
  }
}

if (Get-Command cursor-agent -ErrorAction SilentlyContinue) {
  & cursor-agent --version
  & cursor-agent status
}

if (Get-Command agy -ErrorAction SilentlyContinue) {
  & agy --version
}

$paths = @(
  (Join-Path $env:USERPROFILE ".gemini"),
  (Join-Path $env:USERPROFILE ".antigravity"),
  (Join-Path $env:APPDATA "Antigravity"),
  (Join-Path $env:LOCALAPPDATA "Antigravity"),
  (Join-Path $env:LOCALAPPDATA "Programs\Antigravity"),
  (Join-Path $env:USERPROFILE "ComfyUI"),
  "C:\ComfyUI",
  "G:\"
)
foreach ($path in $paths) {
  if ($path -and (Test-Path $path)) {
    Write-Output "path present $path"
  }
}

if (Test-Path "G:\") {
  Write-Output "g_drive=present"
  Get-ChildItem -LiteralPath "G:\" -Force -ErrorAction SilentlyContinue |
    Select-Object -First 80 |
    ForEach-Object {
      $kind = if ($_.PSIsContainer) { "dir" } else { "file" }
      Write-Output "g_drive $kind $($_.Name)"
    }
} else {
  Write-Output "g_drive=missing"
}

if (Get-Command ollama -ErrorAction SilentlyContinue) {
  & ollama list
}

$worker = Get-CimInstance Win32_Process -ErrorAction SilentlyContinue |
  Where-Object { $_.CommandLine -match "worker start" -and $_.Name -match "cursor-agent|agent" }
if ($worker) {
  Write-Output "worker_process=running"
} else {
  Write-Output "worker_process=not-running"
}
