package br.com.gomes.startup;

import java.lang.reflect.Method;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

public class StartupApp {
    static void main() throws ClassNotFoundException {
        long start = System.nanoTime();

        // -------------------------
        // 1. CLASS LOADING (dinâmico)
        // -------------------------
        String[] classes = {
                "java.util.ArrayList",
                "java.util.HashMap",
                "java.util.HashSet",
                "java.util.LinkedList",
                "java.time.LocalDate",
                "java.time.LocalDateTime",
                "java.math.BigDecimal",
                "java.lang.StringBuilder"
        };

        for (int i = 0; i < 2000; i++) {
            for (String clazz : classes) {
                Class.forName(clazz);
            }
        }

        // -------------------------
        // 2. REFLECTION / METADATA
        // -------------------------
        for (String clazz : classes) {
            Class<?> c = Class.forName(clazz);

            Method[] methods = c.getDeclaredMethods();
            for (Method m : methods) {
                m.getName(); // força metadata
            }
        }

        // -------------------------
        // 3. ALOCAÇÃO + INICIALIZAÇÃO
        // -------------------------
        List<Object> list = new ArrayList<>();

        for (int i = 0; i < 2_000_000; i++) {
            list.add(new HashMap<>());
        }

        // -------------------------
        // 4. INICIALIZAÇÃO EXTRA (collections + objetos)
        // -------------------------
        Map<String, String> map = new HashMap<>();

        for (int i = 0; i < 200_000; i++) {
            map.put("key" + i, "value" + i);
        }

        // evita otimização agressiva da JVM
        if (list.size() == 0) {
            System.out.println("noop");
        }

        long end = System.nanoTime();

        System.out.println("STARTUP_MS=" + ((end - start) / 1_000_000));
    }
}