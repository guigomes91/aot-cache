# Java Startup Benchmark: JIT vs CDS (AOT-like)

Este projeto demonstra, de forma prática e mensurável, o impacto do uso de **Class Data Sharing (CDS)** como estratégia de otimização de startup em aplicações Java.

O foco não é throughput (JIT), mas sim **tempo de inicialização real**, incluindo:

- Class loading
- Inicialização de classes
- Alocação de objetos
- Metadata / reflection

---

## 🎯 Objetivo

Comparar dois cenários:

| Modo | Descrição |
|------|----------|
| 🔴 JIT (baseline) | Execução padrão da JVM |
| 🟢 CDS (AOT-like) | Uso de archive (`.jsa`) para pré-carregar classes |

---

## 🧪 Como o benchmark foi construído

O tempo de startup é medido diretamente no `main`, garantindo um cenário mais próximo do mundo real:

```java
long start = System.nanoTime();

// carga de classes
Class.forName("java.util.HashMap");
Class.forName("java.util.ArrayList");

// alocação
for (int i = 0; i < 10_000; i++) {
    new Object();
}

// reflection / metadata
for (var m : String.class.getDeclaredMethods()) {
    m.getName();
}

long end = System.nanoTime();

System.out.println("STARTUP_MS=" + (end - start) / 1_000_000);
```
## ⚙️ Pré-requisitos

- Java 25+
- Maven 3.9+
- PowerShell (scripts prontos)

---

## 🔧 Build do projeto

```bash
mvn clean package -Pstartup
```

## ▶️ Execução dos testes

1. 🔴 Baseline (JIT)
   ```bash
   java -Xms256m -Xmx256m -jar target/aot-cache-1.0-SNAPSHOT.jar
   ```

    Script automatizado
    ```bash
    1..5 | ForEach-Object {
    java `
          -Xms256m -Xmx256m `
          -jar target/aot-cache-1.0-SNAPSHOT.jar `
          >> results/startup_jit.txt
    }
    ```
2. 🟡 Gerar CDS (Archive)
```bash
    java \
    -Xms256m -Xmx256m \
    -XX:+UnlockExperimentalVMOptions \
    -XX:ArchiveClassesAtExit=startup.jsa \
    -jar target/aot-cache-1.0-SNAPSHOT.jar
```
3. 🟢 Executar com CDS
```bash
java \
  -Xms256m -Xmx256m \
  -XX:+UnlockExperimentalVMOptions \
  -XX:SharedArchiveFile=startup.jsa \
  -jar target/aot-cache-1.0-SNAPSHOT.jar
```
Script automatizado

```bash
1..5 | ForEach-Object {
java `
      -Xms256m -Xmx256m `
      -XX:+UnlockExperimentalVMOptions `
      -XX:SharedArchiveFile=startup.jsa `
      -jar target/aot-cache-1.0-SNAPSHOT.jar `
      >> results/startup_aot.txt
}
```
---
## 📊 Resultados

## 🔴 JIT (baseline)
- STARTUP_MS=421
- STARTUP_MS=420
- STARTUP_MS=385
- STARTUP_MS=426
- STARTUP_MS=360

📈 Média aproximada: ~402 ms

## 🟢 CDS (AOT-like)

- STARTUP_MS=377
- STARTUP_MS=379
- STARTUP_MS=363
- STARTUP_MS=375
- STARTUP_MS=345

📉 Média aproximada: ~368 ms

## 📉 Análise
Ganho observado
- Redução média: ~8% a 12% no startup
- Melhoria consistente entre execuções

## 🧠 O que está acontecendo

O CDS:

- Evita parsing repetido de bytecode
- Reutiliza metadata de classes
- Reduz custo de class loading
- Melhora locality de memória

Mas:

- Não elimina JIT
- Não substitui GraalVM Native Image
- Atua principalmente no startup "frio"

⚠️ Observações importantes
- Heap consistente é obrigatório -Xms256m -Xmx256m 

CDS depende de
- Mesma versão da JVM
- Mesmos parâmetros de execução

Logs úteis -Xlog:cds

## 🧩 Quando usar CDS 
✔️ Ideal para
- Microservices
- Lambdas / serverless
- Aplicações com restart frequente
- Ambientes com auto scaling

## ❌ Menos relevante para
- Aplicações long-running
- Workloads CPU-bound

🔥 Próximos passos

Possíveis evoluções do projeto:

- Comparar com GraalVM Native Image
- Medir footprint de memória
- Avaliar impacto em Spring Boot
- Integrar com Docker (cold start real)
---
## 📎 Conclusão

- CDS é uma otimização simples, nativa da JVM e subestimada.

- Sem alterar código, já é possível obter ganhos reais de startup, especialmente em arquiteturas modernas distribuídas.