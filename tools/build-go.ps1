param(
  [switch]$Vendor,  # use -mod=vendor when ./vendor exists
  [switch]$Race     # add -race where supported
)

$ErrorActionPreference = "Stop"
$here = Split-Path -Parent $MyInvocation.MyCommand.Path
Push-Location (Resolve-Path "$here\..")
try {
  $common = @()
  if ($Vendor -and (Test-Path "vendor")) { $common += "-mod=vendor" }
  if ($Race) { $common += "-race" }

  New-Item -ItemType Directory -Force -Path .\bin | Out-Null
  $ext = ""; if ($env:OS -eq "Windows_NT") { $ext = ".exe" }

  if (Test-Path .\cmd\gcpctl) {
    & go build @common -o ".\bin\gcpctl$ext" .\cmd\gcpctl
    Write-Host "Built bin\gcpctl$ext"
  } else {
    throw "cmd\gcpctl not found."
  }

  Write-Host "Build complete."
}
finally { Pop-Location }
