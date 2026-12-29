<#
Starts `rojo serve` for a place, or does nothing when a Rojo server already has the port.
VS Code runs it when this folder opens (.vscode/tasks.json). By hand, from the repo root:
    powershell -ExecutionPolicy Bypass -File tools/serve.ps1
#>
param(
	[string]$Place = "main",
	[int]$Port = 34872
)

Set-Location (Split-Path $PSScriptRoot)

$listener = Get-NetTCPConnection -LocalPort $Port -State Listen -ErrorAction SilentlyContinue | Select-Object -First 1
if ($listener) {
	$owner = (Get-Process -Id $listener.OwningProcess -ErrorAction SilentlyContinue).ProcessName
	if ($owner -eq "rojo") {
		Write-Host "Rojo is already running on port $Port. Click Connect in Studio's Rojo plugin."
		exit 0
	}
	Write-Host "Port $Port is in use by '$owner', so Rojo can't start there."
	exit 1
}

rojo serve "places/$Place/default.project.json" --port $Port
exit $LASTEXITCODE
