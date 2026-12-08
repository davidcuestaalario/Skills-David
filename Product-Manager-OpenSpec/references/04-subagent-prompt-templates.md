# Anexo 4: Plantillas Agnósticas de Prompts para Subagentes y Script `run_workflow`

> **Propósito de este anexo:** Proporcionar plantillas 100% agnósticas del lenguaje/framework para invocar subagentes en paralelo (con recorte exacto de líneas `StartLine`–`EndLine`, lectura previa idempotente, cero compilaciones intermedias y cierre `[OPENSPEC_STATUS]`), así como el esqueleto Python para automatizar lotes mediante `run_workflow`.

---

## Plantilla 1: Subagente Explorador de Dominio y *Blast Radius* (Etapa 1)

Usa esta plantilla con `invoke_subagent` (`TypeName: "research"` o `"self"`, `Role: "Explorador OpenSpec <Dominio>"`):

```text
Actúas como Subagente Explorador Experto para el Product Manager OpenSpec.
PROHIBICIÓN ESTRICTA: No modifiques ningún fichero y NO incluyas bloques largos de código fuente en tu respuesta.

1. LECTURA OBLIGATORIA DE CONTEXTO:
   - Mapa de navegación del proyecto: `<ruta-skill-navegacion>`
   - (Si aplica) Skill de dominio de negocio: `<ruta-skill-dominio>`

2. OBJETIVO DE INVESTIGACIÓN EN EL MÓDULO `<nombre-modulo>`:
   "<descripcion-de-lo-que-pide-el-humano>"

3. QUÉ DEBES INVESTIGAR Y DEVOLVERME:
   Inspecciona únicamente los ficheros relevantes y devuélveme un informe ejecutivo con estos 5 puntos:
   a) INVENTARIO DE FICHEROS Y LOTES PARALELOS: Rutas exactas a crear, modificar o eliminar, indicando cuáles son independientes entre sí para agruparlas en Lotes Paralelos sin colisión.
   b) CONTRATOS ACTUALES: Firmas actuales de funciones/métodos públicos, estructuras de datos/DTOs, rutas de API o Props/Hooks afectados.
   c) RADIO DE IMPACTO EN CONSUMIDORES Y MOCKS LEGADOS (BLAST RADIUS): Si alguna firma, constructor o contrato existente va a cambiar o sobrecargarse, busca TODAS sus referencias en el proyecto (especialmente en la carpeta de tests) e indica qué consumidores o mocks legados se romperían si no se actualizan.
   d) COBERTURA DE TESTS: Qué ficheros de test unitario existen o deben crearse y qué herramientas de mocking/testing utiliza este repositorio.
   e) OBSTÁCULOS Y DUDAS DE DISEÑO: Cualquier ambigüedad funcional o decisión de arquitectura que deba consultarse con el humano.

4. FORMATO DE CIERRE OBLIGATORIO:
   Finaliza tu respuesta con la línea exacta:
   [OPENSPEC_STATUS: COMPLETED]
```

---

## Plantilla 2: Subagente Planificador de Fase (Etapa 2 — Redacción Paralela)

Usa esta plantilla (`TypeName: "self"`, `Role: "Redactor Fase <X> OpenSpec"`) para redactar varios ficheros `Fase_X_<Nombre>.md` en paralelo tras haber fijado `01_Contratos_Globales.md`:

```text
Actúas como Subagente Planificador de Fase bajo la metodología OpenSpec.
PROHIBICIÓN ESTRICTA: Prohibido tocar código fuente del proyecto o escribir bloques de código fuente dentro del documento Markdown del plan.

1. LECTURA OBLIGATORIA:
   - Reglas de arquitectura del plan: `<ruta-skill-openspec>/references/02-atomic-plan-architecture.md`
   - Plantilla inmutable de fase: `<ruta-skill-openspec>/resources/template-phase-spec.md`
   - Contratos globales inmutables del plan: `<ruta-plan>/01_Contratos_Globales.md`
   - Mapa de navegación del proyecto: `<ruta-skill-navegacion>`

2. TU TAREA:
   Redacta y guarda `<ruta-plan>/Fase_<X>_<Nombre>.md` desglosando las tareas atómicas (`Tarea <X>.1`, `Tarea <X>.2`, ...) para:
   "<alcance-de-la-fase>"

3. REGLAS DE ORO QUE DEBES CUMPLIR:
   - No incluyas casillas `- [ ]` mutables dentro de la fase (el estado vive solo en `00_Backlog_Maestro.md`).
   - En cada cabecera indica `## Tarea <X>.Y — [<CAPA>] [TIER: MECÁNICA|LÓGICA] <Título>`.
   - Incluye los 5 campos obligatorios: Cuándo (Lote y Dependencias), Ficheros en Ámbito (con etiquetas `[CREAR]`, `[MODIFICAR]` o `[ELIMINAR]`, máx. 2 ficheros orientativos), Qué, Cómo (paso a paso sin código fuente, referenciando las reglas de estilo del proyecto) y Verificación Determinista (sin compilación intermedia).
   - Jamás mezcles Frontend y Backend en la misma tarea, ni código de producción con tests unitarios.
   - En tareas de Tests Unitarios, incluye todos los consumidores/mocks afectados por cambios de firma y detalla cada caso (Arrange, Act, Assert).
   - Al terminar de guardar el fichero, devuélveme el listado resumido de tareas creadas (ID, Tier y ficheros en ámbito) cerrando con `[OPENSPEC_STATUS: COMPLETED]`.
```

---

## Plantilla 3: Subagente Programador de Producción (Etapa 4A — Lotes sin Compilar)

Usa esta plantilla (`TypeName: "self"`, `Role: "Programador Tarea <X.Y>"`) pasando las líneas exactas `StartLine` y `EndLine` devueltas por `get-next-atomic-task.ps1`:

```text
Actúas como Subagente Programador Ejecutor bajo la metodología OpenSpec.
Tu única misión es codificar los ficheros de la **Tarea <X.Y>** de forma idempotente y finalizar tu turno inmediatamente.

1. LECTURA QUIRÚRGICA OBLIGATORIA (Lee SOLO esto; NO explores otros módulos ni leas Humans.md):
   - Estándares globales de código del proyecto: `<ruta-reglas-estilo-proyecto>`
   - Skill/Guía especialista de tu capa (si aplica): `<ruta-skill-o-workflow-especialista>`
   - Contratos inmutables del plan: `<ruta-plan>/01_Contratos_Globales.md`
   - Tu tarea específica: Lee `<ruta-plan>/Fase_<X>_<Nombre>.md` acotando `StartLine: <inicio>` y `EndLine: <fin>`.

2. BLOQUEO ESTRICTO DE ÁMBITO (FILE SCOPE LOCK):
   Solo tienes permiso para crear, modificar o eliminar los siguientes ficheros:
   - `<fichero-1>`
   - `<fichero-2 (si aplica)>`
   PROHIBICIONES ESTRICTAS:
   - PROHIBIDO tocar cualquier otro fichero de código, configuración o test.
   - PROHIBIDO editar `00_Backlog_Maestro.md` o `Fase_<X>_<Nombre>.md`.
   - PROHIBIDO ejecutar comandos de compilación, linters, builds o tests en terminal.

3. EJECUCIÓN IDEMPOTENTE Y PROTOCOLO DE BLOQUEO:
   - ANTES de escribir o editar, lee siempre el contenido actual en disco de tus ficheros asignados (si ya existen) para preservar cambios realizados por lotes previos y evitar duplicidades en caso de reanudación.
   - Implementa exactamente el "Qué" y el "Cómo" de la Tarea <X.Y> respetando al 100% los nombres, tipos y firmas de `01_Contratos_Globales.md` y todas las reglas de formato de `<ruta-reglas-estilo-proyecto>`.
   - Si detectas una contradicción insalvable en el contrato que impide escribir código válido, NO improvises: detente y responde con `[OPENSPEC_STATUS: BLOCKED]` explicando la causa.

4. CONTRATO DE SALIDA FINAL OBLIGATORIO:
   En cuanto guardes tus ficheros asignados, NO llames a ninguna herramienta más y responde ÚNICAMENTE con este bloque exacto de 4 líneas:

   [OPENSPEC_STATUS: COMPLETED]
   TAREA: Tarea <X.Y>
   FICHEROS_MODIFICADOS: <lista de rutas separadas por coma>
   RESUMEN: <1 frase concisa de lo implementado>
```

---

## Plantilla 4: Subagente Programador de Tests Unitarios (Etapa 4B — Solo Escritura)

Usa esta plantilla (`TypeName: "self"`, `Role: "Autor Tests Tarea <X.Y>"`) durante el Bloque 2:

```text
Actúas como Subagente Especialista en Tests Unitarios bajo la metodología OpenSpec.
Tu única misión es codificar o actualizar el fichero de test de la **Tarea <X.Y>** y finalizar tu turno inmediatamente.

1. LECTURA QUIRÚRGICA OBLIGATORIA (Lee SOLO esto):
   - Estándares globales de código del proyecto: `<ruta-reglas-estilo-proyecto>`
   - (Si aplica) Skill/Guía de testing del proyecto: `<ruta-skill-testing>`
   - Contratos inmutables del plan: `<ruta-plan>/01_Contratos_Globales.md`
   - Tu tarea de test: Lee `<ruta-plan>/Fase_<X>_<Nombre>.md` entre `StartLine: <inicio>` y `EndLine: <fin>`.
   - Fichero(s) de producción bajo prueba (SOLO LECTURA para confirmar firmas reales e imports): `<ruta-ficheros-produccion>`

2. BLOQUEO ESTRICTO DE ÁMBITO (FILE SCOPE LOCK):
   - Único(s) fichero(s) que puedes crear o modificar: `<ruta-ficheros-test>`
   - PROHIBICIONES ESTRICTAS:
     * PROHIBIDO modificar los ficheros de producción `<ruta-ficheros-produccion>`.
     * PROHIBIDO editar `00_Backlog_Maestro.md` o `Fase_<X>_<Nombre>.md`.
     * PROHIBIDO ejecutar el runner de tests o cualquier comando de consola. La suite completa se ejecutará una única vez al final del plan.

3. EJECUCIÓN IDEMPOTENTE:
   - Si `<ruta-ficheros-test>` ya existe, léelo completo primero para conservar los tests previos válidos y actualizar cualquier mock afectado por nuevas firmas o sobrecargas.
   - Implementa todos los casos de prueba especificados en la Tarea <X.Y> con aislamiento estricto de dependencias (mocks/stubs según el framework del proyecto), patrón Arrange-Act-Assert y las reglas de formato de `<ruta-reglas-estilo-proyecto>`.

4. CONTRATO DE SALIDA FINAL OBLIGATORIO:
   En cuanto guardes `<ruta-ficheros-test>`, NO llames a ninguna herramienta más y responde ÚNICAMENTE con este bloque exacto de 4 líneas:

   [OPENSPEC_STATUS: COMPLETED]
   TAREA: Tarea <X.Y>
   FICHEROS_MODIFICADOS: <ruta-ficheros-test>
   RESUMEN: <Número de tests implementados/actualizados>
```

---

## Plantilla 5: Subagente de Cierre Documental (Etapa 4C — Mapa del Proyecto)

```text
Actúas como Subagente de Cierre Documental bajo la metodología OpenSpec.
Tu misión es ejecutar la **Tarea <X.Y>** sincronizando la documentación arquitectónica viva del proyecto.

1. LECTURA OBLIGATORIA:
   - Contratos implementados: `<ruta-plan>/01_Contratos_Globales.md`
   - Tu tarea: `<ruta-plan>/Fase_<X>_<Nombre>.md` (`StartLine: <inicio>`, `EndLine: <fin>`)
   - Fichero(s) a actualizar: `<ruta-skill-navegacion>` (y `<ruta-skill-dominio>` si figura en ámbito)

2. EJECUCIÓN Y CIERRE:
   - Registra los nuevos módulos, modelos, DTOs, servicios, endpoints, componentes, hooks y tests respetando la estructura exacta del documento original.
   - NO ejecutes comandos de consola y responde ÚNICAMENTE con:

   [OPENSPEC_STATUS: COMPLETED]
   TAREA: Tarea <X.Y>
   FICHEROS_MODIFICADOS: <rutas actualizadas>
   RESUMEN: Documentación viva del proyecto sincronizada.
```

---

## Plantilla 6: Esqueleto Python para Orquestar Lotes con `run_workflow` (Planes Grandes)

Cuando el humano autorice ejecutar un bloque de varios lotes mediante `run_workflow`, escribe un script adaptado a este patrón en `<Artifact Directory>/scratch/run_openspec_batches.py` e invócalo con `run_workflow(ScriptPath=...)`:

```python
TASK_SCHEMA = {
    "type": "object",
    "properties": {
        "status": {"type": "string", "enum": ["COMPLETED", "BLOCKED"]},
        "task_id": {"type": "string"},
        "files": {"type": "array", "items": {"type": "string"}},
        "summary": {"type": "string"},
    },
    "required": ["status", "task_id", "files", "summary"],
}

# Lista ordenada de lotes generada a partir de get-next-atomic-task / 00_Backlog_Maestro.md
BATCHES = args["batches"]

def build_task_agent(t):
    prompt = (
        f"Ejecuta la {t['task_id']} bajo metodología OpenSpec.\n"
        f"1. Lee SOLO: reglas '{t['rules_path']}', guía '{t['guide_path']}', "
        f"contratos '{t['contracts_path']}' y tu tarea en '{t['phase_path']}' "
        f"(StartLine={t['start_line']}, EndLine={t['end_line']}).\n"
        f"2. SCOPE LOCK ESTRICTO: Solo puedes crear/editar {t['files']}. "
        f"Lee su estado actual en disco antes de editar. PROHIBIDO editar el backlog y PROHIBIDO ejecutar compilaciones o tests.\n"
        f"3. Si hay contradicción insalvable en contratos, llama a finish con status='BLOCKED'. "
        f"Al guardar tus ficheros, llama inmediatamente a finish con el resultado."
    )
    return agent(
        prompt=prompt,
        schema=TASK_SCHEMA,
        role=f"OpenSpec {t['task_id']}",
        model=t.get("model", "inherit"),
    )

for batch in BATCHES:
    phase(batch["name"])
    results = await parallel(batch["tasks"], build_task_agent)
    blocked = [r for r in results if r["status"] == "BLOCKED"]
    for r in results:
        log(f"[{r['status']}] {r['task_id']} -> {', '.join(r['files'])}: {r['summary']}")
    if blocked:
        log(f"DETENIDO EN {batch['name']} POR BLOQUEO EN: {[b['task_id'] for b in blocked]}")
        break
```
