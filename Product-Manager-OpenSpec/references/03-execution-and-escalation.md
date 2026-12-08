# Etapas 3 y 4: Aprobación, Orquestación por Lotes (`invoke_subagent` / `run_workflow`) y Modelo Post-Informe de Dos Vías

> **Objetivo de estas etapas:** Obtener la validación del humano sobre `Humans.md`, ejecutar los lotes paralelos de implementación y escritura de tests a máxima velocidad sin contaminar el contexto del Manager ni compilar a medias, ejecutar una única verificación global al final y aplicar el protocolo `Zero-Auto-Fix` con decisión humana de Dos Vías si aparecen fallos.

---

## 1. Etapa 3: Pausa Obligatoria y Acuerdo de Ejecución con el Humano

Cuando [validate-openspec-plan.ps1](../scripts/validate-openspec-plan.ps1) reporta `0 errores`:

1. **Detén cualquier acción de codificación.**
2. **Presenta el resumen ejecutivo al Humano Decisor:**
   * Enlaza a `Humans.md` y `00_Backlog_Maestro.md`.
   * Resume brevemente los principales obstáculos resueltos y el volumen del plan (`N` tareas repartidas en `L` lotes paralelos).
   * Propón el **Modo de Orquestación óptimo** según el tamaño del plan para que el humano lo confirme al dar luz verde:
     * **Planes pequeños/medianos ($\le 12$ tareas / $\le 4$ lotes):** Ejecución supervisada lote a lote con `invoke_subagent`.
     * **Planes grandes ($> 12$ tareas / $\ge 5$ lotes):** Orquestación automatizada por bloques mediante `run_workflow` (un script Python ejecuta en cadena `pipeline` los lotes y en `parallel` las tareas de cada lote, devolviendo resultados validados por JSON Schema sin consumir decenas de turnos del Manager).
     * **Uso opcional de modelo rápido (`flash`)** para las tareas etiquetadas como `[TIER: MECÁNICA]` (manteniendo `inherit` en las tareas `[TIER: LÓGICA]`).
3. **Espera autorización explícita antes de pasar a la Etapa 4.**

---

## 2. Etapa 4A y 4B: Ejecución de Lotes Paralelos (Implementación $\rightarrow$ Escritura de Tests)

### Modo A: Ejecución Lote a Lote con `invoke_subagent`

1. **Obtener el Siguiente Lote con Rango Exacto de Líneas:**
   * Ejecuta [get-next-atomic-task.ps1](../scripts/get-next-atomic-task.ps1) sobre `00_Backlog_Maestro.md`.
   * El script devuelve las `1..4` tareas del lote activo junto con el archivo `Fase_X.md` y las líneas exactas **`StartLine` y `EndLine`** donde empieza y termina cada tarea, para que cada subagente lea únicamente sus ~30 líneas sin cargar el resto de la fase.
2. **Lanzar los Subagentes del Lote Simultáneamente:**
   * En un mismo turno, invoca `invoke_subagent` por cada tarea del lote (Plantilla 3 para Producción en el Bloque 1; Plantilla 4 para Escritura de Tests en el Bloque 2) y **detén tu turno sin llamar a más herramientas** hasta recibir sus mensajes finales.
   * Selecciona `Model: "inherit"` por defecto (o `"flash"` en tareas `[TIER: MECÁNICA]` únicamente si el humano lo autorizó en la Etapa 3).
3. **Verificar `[OPENSPEC_STATUS]` y Cerrar el Lote Instantáneamente:**
   * Si todos devuelven `[OPENSPEC_STATUS: COMPLETED]`, ejecuta [complete-openspec-batch.ps1](../scripts/complete-openspec-batch.ps1) (ej. `-Tasks "2.9,2.10,3.1,3.2"` o `-CompleteCurrentBatch`) para marcar `[x]` en `00_Backlog_Maestro.md` en un solo comando sin editar múltiples archivos a mano.
   * Si alguno devuelve `[OPENSPEC_STATUS: BLOCKED]`, aplica la sección 3 de este documento.

### Modo B: Ejecución Automatizada de Bloques con `run_workflow` (Recomendado en Planes Grandes)

Cuando el plan tiene muchos lotes y conviene ahorrar turnos y contexto del Manager:
1. Lee la skill nativa `run-workflow` si aún no la has cargado en la sesión, y toma como base la **Plantilla 6** de [04-subagent-prompt-templates.md](./04-subagent-prompt-templates.md).
2. Guarda un script temporal `execute_batches.py` en el directorio `scratch/` de la conversación que defina la lista ordenada de lotes pendientes (con sus rutas, `StartLine`–`EndLine` obtenidas del plan y prompts) y utilice:
   * `pipeline(batches, run_batch)` para avanzar estrictamente lote tras lote (`Lote 1 -> Lote 2 -> ...`).
   * `parallel(batch["tasks"], run_task)` dentro de cada lote para ejecutar sus 2–4 agentes concurrentemente con un **JSON Schema obligatorio** (`{"type": "object", "properties": {"status": {"enum": ["COMPLETED", "BLOCKED"]}, "task_id": {"type": "string"}, "files": {"type": "array", "items": {"type": "string"}}, "summary": {"type": "string"}}, "required": ["status", "task_id", "files", "summary"]}`).
3. Si algún agente devuelve `status == "BLOCKED"`, el script detiene inmediatamente los lotes siguientes e imprime los lotes completados y el detalle del bloqueo.
4. Al terminar el workflow, el Manager marca los lotes completados con `complete-openspec-batch.ps1` manteniendo su contexto completamente limpio.

### Protocolo de Reanudación Idempotente (*Crash Recovery*)
Si la sesión o el servidor se reinician a mitad de un lote paralelo (algunos subagentes escribieron en disco pero `00_Backlog_Maestro.md` sigue en `[ ]`):
* Antes de relanzar las tareas `[ ]` del lote interrumpido, todos los prompts de subagentes exigen **leer primero el estado actual en disco** de sus ficheros en ámbito: si los cambios del contrato ya están íntegramente aplicados en un fichero, el subagente no duplica código y reporta `COMPLETED`; si están a medias o ausentes, los completa limpiamente respetando cualquier código previo.

---

## 3. Escalado de Bloqueos durante la Codificación (`[OPENSPEC_STATUS: BLOCKED]`)

1. **Duda de Contexto ya resuelta en el Plan:** El Manager consulta `01_Contratos_Globales.md` o la fase correspondiente y responde directamente al subagente (`send_message`) sin interrumpir al humano.
2. **Necesidad de tocar un fichero fuera de Scope Lock:** El Manager espera a que terminen los demás subagentes del lote paralelo actual (para garantizar cero colisión), actualiza el ámbito en el plan si procede y autoriza la edición.
3. **Duda de Diseño o Requisito no previsto:** El Manager pausa el avance, consulta al Humano Decisor, actualiza `01_Contratos_Globales.md` / `Fase_X.md` y reanuda.

---

## 4. Etapa 4C y 4D: Verificación Global Única (`Zero-Auto-Fix`) y Modelo de Dos Vías

Completados el **Bloque 1 (Producción)**, el **Bloque 2 (Escritura de Tests)** y la tarea de **Cierre Documental de Skills**:

### Paso 4C.1: Ejecución Única de Compilación y Suite de Tests (Con Detección de Bloqueos de Sandbox)
1. Ejecuta una única vez los comandos globales declarados en `00_Backlog_Maestro.md` (build/compilación y batería de tests), configurando `NotificationTimeoutSeconds` para detectar bloqueos.
2. **Distinción Crítica entre Fallo de Entorno/Sandbox vs. Fallo de Código:**
   * Si un comando falla o se congela por **restricciones del sandbox del sistema operativo** (ej. `Access Denied` en *Named Pipes* `\\.\pipe\...` de Java/Mockito/ByteBuddy en Windows, errores `EPERM` de procesos hijos o bloqueo de sockets locales), **eso NO es un fallo del código**. Reintenta inmediatamente ese comando de verificación con `BypassSandbox: true`.
3. **Si todo compila y el 100% de los tests pasan en VERDE:** Marca con `[x]` la tarea final en `00_Backlog_Maestro.md` y notifica el éxito total al humano.

### Paso 4C.2: Política `Zero-Auto-Fix` si hay Fallos Reales de Compilación o Tests
Si tras ejecutarse limpiamente el runner aparece **cualquier error de compilación o test fallido**:
1. **PROHIBICIÓN ABSOLUTA DE AUTO-PARCHEAR:** Tienes terminantemente prohibido editar ficheros de código o de test por iniciativa propia o lanzar subagentes para "probar a arreglarlo". Cero bucles de ensayo y error.
2. **Genera `<ruta-plan>/99_Informe_Fallos_Y_Pendientes.md`** usando [template-error-report.md](../resources/template-error-report.md):
   * Documenta cada fallo de forma breve y quirúrgica: Tarea relacionada, fichero y línea exacta, comando aislado para reproducirlo, error exacto y diagnóstico de causa raíz en 1–2 líneas.
   * **Clasifica la Vía Recomendada** al final del informe evaluando honestamente el riesgo:
     * **Vía A (`MICRO-PARCHE QUIRÚRGICO`):** Solo si son pocos fallos simples, mecánicos y 100% aislados (ej. un import olvidado, un mock de test legado al que le falta un parámetro `null`, una errata de nombre) cuya corrección **no altera contratos ni puede provocar otros errores en cascada**.
     * **Vía B (`REPLANIFICACIÓN EN NUEVO PLAN`):** Si el fallo implica errores de lógica de negocio, desajustes arquitectónicos entre capas, rediseño de contratos o riesgo de provocar nuevos fallos al tocarlo.
3. **Detente y presenta `99_Informe_Fallos_Y_Pendientes.md` al Humano Decisor.**

### Paso 4D: Resolución Post-Informe bajo Decisión del Humano (Modelo de Dos Vías)
Según lo que ordene el humano tras leer `99_Informe_Fallos_Y_Pendientes.md`:
* **Si el Humano autoriza la Vía A (Micro-Parche Quirúrgico):**
  1. Lanza **un único lote quirúrgico acotado exclusivamente** a los ficheros listados en los fallos autorizados del informe 99.
  2. Vuelve a ejecutar la verificación global única.
  3. Actualiza el estado en `99_Informe_Fallos_Y_Pendientes.md` a `RESUELTO BAJO AUTORIZACIÓN HUMANA` (o si apareciera cualquier complicación inesperada, detente de inmediato sin iterar en bucle y pasa a la Vía B).
* **Si el Humano elige la Vía B (Replanificación):**
  1. Da por cerrado formalmente el plan actual conservando `99_Informe_Fallos_Y_Pendientes.md` como registro histórico.
  2. Cuando el humano solicite abrir el `Plan_XX+1`, toma `99_Informe_Fallos_Y_Pendientes.md` como documento de entrada principal de la Etapa 1.
