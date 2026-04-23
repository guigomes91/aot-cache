Set-Location (Join-Path $PSScriptRoot "..")

# garante pasta de resultados
if (!(Test-Path "results")) {
    New-Item -ItemType Directory -Path "results" | Out-Null
}

# build com profile de startup (JAR com Main-Class correto)
mvn clean package -Pstartup

# limpeza
Remove-Item results/startup_jit.txt -ErrorAction Ignore
Remove-Item results/startup_aot.txt -ErrorAction Ignore
Remove-Item startup.jsa -ErrorAction Ignore

# -------------------------
# BASELINE (sem CDS)
# -------------------------
1..5 | ForEach-Object {
    java `
      -Xms256m -Xmx256m `
      -jar target/aot-cache-1.0-SNAPSHOT.jar `
      >> results/startup_jit.txt
}

# -------------------------
# GERAR CDS
# -------------------------
java `
  -Xms256m -Xmx256m `
  -XX:+UnlockExperimentalVMOptions `
  -XX:ArchiveClassesAtExit=startup.jsa `
  -jar target/aot-cache-1.0-SNAPSHOT.jar

# -------------------------
# EXECUTAR COM CDS
# -------------------------
1..5 | ForEach-Object {
    java `
      -Xms256m -Xmx256m `
      -XX:+UnlockExperimentalVMOptions `
      -XX:SharedArchiveFile=startup.jsa `
      -Xlog:cds `
      -jar target/aot-cache-1.0-SNAPSHOT.jar `
      >> results/startup_aot.txt
}