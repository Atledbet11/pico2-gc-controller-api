param(
  # If go.mod is missing, this default is used automatically.
  [string]$Module = "github.com/Atledbet11/pico2-gc-controller-api",
  [int]$MinMajor = 1,
  [int]$MinMinor = 21
)

$ErrorActionPreference = "Stop"
$here = Split-Path -Parent $MyInvocation.MyCommand.Path
Push-Location (Resolve-Path "$here\..")
try {
  $go = Get-Command go -ErrorAction SilentlyContinue
  if (-not $go) { throw "Go toolchain not found. Install Go $MinMajor.$MinMinor+ and retry." }

  $ver = & go version
  if ($ver -notmatch 'go version go(\d+)\.(\d+)') { throw "Can't parse Go version: $ver" }
  $maj = [int]$Matches[1]; $min = [int]$Matches[2]
  if (($maj -lt $MinMajor) -or (($maj -eq $MinMajor) -and ($min -lt $MinMinor))) {
    throw "Go $MinMajor.$MinMinor+ required (found $ver)"
  }

  if (-not (Test-Path "go.mod")) {
    Write-Host "Initializing module: $Module"
    go mod init $Module
  } else {
    Write-Host "Using module: $(go list -m)"
  }

  Write-Host "Tidying module..."
  go mod tidy        # keep go.mod/go.sum consistent with imports

  Write-Host "Downloading deps (cache)..."
  go mod download

  New-Item -ItemType Directory -Force -Path .\bin | Out-Null
  $ext = ""; if ($env:OS -eq "Windows_NT") { $ext = ".exe" }

  if (Test-Path .\cmd\gcpctl) {
    & go build -o ".\bin\gcpctl$ext" .\cmd\gcpctl
    Write-Host "Bootstrap complete. Binary at bin\gcpctl$ext"
  } else {
    throw "cmd\gcpctl not found."
  }
}
finally { Pop-Location }
