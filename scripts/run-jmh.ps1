Set-Location (Join-Path $PSScriptRoot "..")

# garante pasta de resultados
if (!(Test-Path "results")) {
    New-Item -ItemType Directory -Path "results" | Out-Null
}

# build (JMH jar via shade)
mvn clean package

# remove resultado antigo
Remove-Item results/jit.json -ErrorAction Ignore

# execução JMH (SEM CDS)
java `
  -Xms256m -Xmx256m `
  -jar target/aot-cache-1.0-SNAPSHOT.jar `
  -rf json `
  -rff results/jit.json