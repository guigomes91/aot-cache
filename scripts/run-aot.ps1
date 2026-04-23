Set-Location (Join-Path $PSScriptRoot "..")

# Gera CDS
java `
  -XX:+UnlockExperimentalVMOptions `
  -XX:ArchiveClassesAtExit=app.jsa `
  -jar target/aot-cache-1.0-SNAPSHOT.jar

# Executa com CDS
java `
  -XX:+UnlockExperimentalVMOptions `
  -XX:SharedArchiveFile=app.jsa `
  -jar target/aot-cache-1.0-SNAPSHOT.jar `
  -rf json `
  -rff results/aot.json