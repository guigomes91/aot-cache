Set-Location (Join-Path $PSScriptRoot "..")

mvn clean package

java -jar target/aot-cache-1.0-SNAPSHOT.jar `
  -rf json `
  -rff results/jit.json