# Etapas 3 y 4: Ejecución por Lotes Paralelos, Salida Estandarizada y Verificación Única Final

> **Objetivo de estas etapas:** Solicitar el visto bueno del humano tras presentar `Humans.md`, ejecutar los subagentes programadores en **Lotes Paralelos Seguros (2 a 4 tareas a la vez)** sin compilaciones intermedias, y realizar **una única compilación y ejecución de tests al final**, generando un informe de fallos (`99_Informe_Fallos_Y_Pendientes.md`) sin entrar jamás en bucles de corrección.

---

## 1. Etapa 3: Pausa Obligatoria y Aprobación del Humano

Una vez que [validate-openspec-plan.ps1](../scripts/validate-openspec-plan.ps1) devuelve `0 errores`:

1. **Detén cualquier acción de ejecución.**
2. **Presenta el resumen al Humano Decisor:**
   * Enlaza al fichero `Humans.md` y a `00_Backlog_Maestro.md`.
   * Resume en 3-5 puntos las decisiones clave, el número de Lotes Paralelos planificados y solicita permiso explícito para iniciar la ejecución.

---

## 2. Etapa 4A y 4B: Bucle de Ejecución por Lotes Paralelos (Sin Compilaciones Intermedias)

Cuando el humano autoriza la ejecución:

### Paso 1: Obtener el Siguiente Lote Paralelo
Ejecuta el script [get-next-atomic-task.ps1](../scripts/get-next-atomic-task.ps1) sobre `00_Backlog_Maestro.md`:
* El script mostrará el porcentaje de avance y devolverá **todas las tareas pendientes (`- [ ]`) que forman el siguiente Lote Paralelo** (entre 1 y 4 tareas independientes).

### Paso 2: Lanzar los Subagentes del Lote en Paralelo
En un **mismo turno**, realiza una llamada a `invoke_subagent` (`TypeName: "self"`) por cada tarea del lote activo (máximo 4 subagentes simultáneos) usando la plantilla correspondiente de [04-subagent-prompt-templates.md](./04-subagent-prompt-templates.md):
* **En el Bloque 1 (Lotes de Implementación):** Usa la **Plantilla 3 (Subagente Programador de Producción)**.
* **En el Bloque 2 (Lotes de Escritura de Tests):** Usa la **Plantilla 4 (Subagente Programador de Tests Unitarios — Solo Escritura)**.

> **Regla Crítica Anti-Bloqueo durante los Bloques 1 y 2:**
> * Los subagentes programadores tienen **prohibido ejecutar compilaciones (`mvnw`, `npm run build`) o tests (`mvnw test`)**. Solo leen los ficheros indicados, escriben/editan sus $\le 2$ ficheros asignados y terminan inmediatamente su turno.
> * Los subagentes programadores tienen **prohibido editar `00_Backlog_Maestro.md` o `Fase_X.md`** (evitando colisiones de edición cuando corren 3 o 4 en paralelo).
> * Tras lanzar los subagentes del lote, **no llames a más herramientas**: detén tu turno y espera a que el sistema te entregue las respuestas finales de los subagentes.

### Paso 3: Recepción de la Salida Estandarizada (`[OPENSPEC_STATUS]`) y Cierre del Lote
Todo subagente tiene la obligación de cerrar su respuesta final con el bloque:
```text
[OPENSPEC_STATUS: COMPLETED]
TAREA: Tarea X.Y
FICHEROS_MODIFICADOS: <rutas>
RESUMEN: <1 línea>
```
(o `[OPENSPEC_STATUS: BLOCKED]` si tuvo una duda bloqueante).

* Cuando recibas los mensajes `[OPENSPEC_STATUS: COMPLETED]` de las tareas del lote:
  1. **Tú (el Manager)** marcas con `[x]` todas las tareas completadas de ese lote en `00_Backlog_Maestro.md` (y en el fichero `Fase_X.md` correspondiente) en una sola operación limpia.
  2. Ejecutas de nuevo `get-next-atomic-task.ps1` y lanzas el siguiente Lote Paralelo.

---

## 3. Protocolo de Escalado si un Subagente Devuelve `[OPENSPEC_STATUS: BLOCKED]`

Si un subagente devuelve `[OPENSPEC_STATUS: BLOCKED]` porque encontró una contradicción al escribir su archivo:
1. **Duda de Contexto del Plan:** Si la respuesta ya está en `01_Contratos_Globales.md` o en otra fase, respóndele tú directamente con `send_message` sin molestar al humano.
2. **Violación de Scope Lock:** Si necesita tocar un fichero adicional no previsto, evalúa si autorizárselo tras terminar el lote actual.
3. **Duda de Diseño Nueva:** Pausa la ejecución, pregunta al Humano Decisor, actualiza el plan y reanuda.

---

## 4. Etapa 4C: Compilación y Ejecución Única Final de Tests (`Zero-Fix Policy`)

Una vez completados el **100% de los Lotes de Implementación (Bloque 1)**, el **100% de los Lotes de Escritura de Tests (Bloque 2)** y la tarea de **Cierre Documental de Skills**:

```mermaid
flowchart TD
    A["100% de Tareas de Código y Escritura de Tests Marcadas con [x]"] --> B["El Manager ejecuta la Verificación Global Única (Build Frontend + Tests Backend)"]
    B --> C{"¿Compilación y Tests al 100% en Verde?"}
    C -- "SÍ (0 errores, 0 fallos)" --> D["Marcar Verificación Final [x] y Notificar Éxito Total al Humano"]
    C -- "NO (Falla compilación o fallan tests)" --> E["REGLA ZERO-FIX: PROHIBIDO TOCAR CÓDIGO O ENTRAR EN BUCLE"]
    E --> F["El Manager redacta 99_Informe_Fallos_Y_Pendientes.md con referencias exactas"]
    F --> G["Detener ejecución y presentar el informe al Humano para futura planificación"]
```

### Reglas Inquebrantables de la Etapa 4C:
1. **Ejecución Única al Final:** El Manager ejecuta una sola vez el comando de validación de Frontend (ej. `npm --prefix .\frontend-finanzas run build`) y el comando de batería de tests de Backend (ej. `.\test-backend.ps1`).
2. **Prohibición Absoluta de Parchear en Caliente (`No-Fix Policy`):**
   * Si algún test unitario falla o hay un error de compilación, **TIENES ESTRICTAMENTE PROHIBIDO intentar editar el código fuente o los tests para arreglarlo**, y **PROHIBIDO lanzar subagentes para corregirlo**.
   * Esto evita al 100% que los agentes entren en bucles infinitos o rompan contratos tratando de arreglar un test a ciegas.
3. **Generación de `99_Informe_Fallos_Y_Pendientes.md`:**
   * Si hubo cualquier fallo, crea inmediatamente el documento `<ruta-plan>/99_Informe_Fallos_Y_Pendientes.md` usando la plantilla [template-error-report.md](../resources/template-error-report.md).
   * Este documento debe ser **breve, directo y técnico**, especificando para cada fallo:
     * **ID y Tarea Relacionada:** Qué tarea (`Tarea X.Y`) creó o modificó la pieza.
     * **Localización Exacta:** Ruta del fichero y línea exacta del error (`ruta/Archivo.java#L45`).
     * **Comando de Reproducción Aislada:** Comando exacto para reproducir solo ese fallo (ej. `mvnw test -Dtest=ClaseTest#nombreMetodo`).
     * **Mensaje de Error y Diagnóstico Preliminar:** Qué esperaba el test/compilador, qué recibió y cuál es la causa probable en 1-2 líneas para que el humano la evalúe antes del siguiente plan.
4. **Notificación Final al Humano:** Entrega el enlace a `99_Informe_Fallos_Y_Pendientes.md` al programador humano y da por concluida la ejecución del plan actual.
