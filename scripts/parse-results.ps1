Set-Location (Join-Path $PSScriptRoot "..")

# Extrai startup
$jit = Get-Content results/startup_jit.txt | Select-String "STARTUP_MS"
$aot = Get-Content results/startup_aot.txt | Select-String "STARTUP_MS"

$jitVals = $jit -replace "STARTUP_MS=", ""
$aotVals = $aot -replace "STARTUP_MS=", ""

$jitAvg = ($jitVals | Measure-Object -Average).Average
$aotAvg = ($aotVals | Measure-Object -Average).Average

"mode,avg_ms" | Out-File results/parsed.csv
"jit,$jitAvg" | Out-File results/parsed.csv -Append
"aot,$aotAvg" | Out-File results/parsed.csv -Append