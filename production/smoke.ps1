param([string]$Godot = "godot")
$ErrorActionPreference = "Stop"
$Project = $PSScriptRoot
if (-not (Test-Path (Join-Path $Project "project.godot"))) { throw "Open the production folder." }
if (-not (Get-Command $Godot -ErrorAction SilentlyContinue) -and -not (Test-Path -LiteralPath $Godot)) { throw 'Give the path to the Godot console executable with -Godot "C:\path\Godot_v4.x-stable_win64_console.exe"' }
$Log = Join-Path $Project "native-smoke.log"
function Invoke-Check([string]$Name, [string[]]$Arguments) {
    Write-Host "=== $Name ==="
    & $Godot @Arguments 2>&1 | Tee-Object -FilePath $Log -Append
    if ($LASTEXITCODE -ne 0) { throw "$Name failed (exit $LASTEXITCODE). See native-smoke.log." }
}
"Native smoke on $(Get-Date -Format o)" | Set-Content $Log
Invoke-Check "Engine version" @("--version")
Invoke-Check "Import / parse" @("--headless","--path",$Project,"--editor","--import","--quit")
Invoke-Check "Terrain" @("--headless","--path",$Project,"--script","res://tests/terrain_test.gd")
Invoke-Check "Gameplay" @("--headless","--path",$Project,"--script","res://tests/gameplay_test.gd")
Write-Host "Headless command sequence finished. Review the log for script/engine errors; graphical smoke test still required."
