# Etapa 2: Arquitectura del Plan Atómico, Lotes Paralelos y `Humans.md`

> **Objetivo de esta etapa:** Transformar las decisiones del humano y los hallazgos de los subagentes exploradores en una **subcarpeta de plan modular y determinista**, organizando las tareas en **Lotes Paralelos Seguros (2 a 4 tareas por lote)** y separando estrictamente **1º toda la Implementación de Código**, **2º toda la Escritura de Tests Unitarios** y **3º la Compilación/Verificación Única Final**.

---

## 1. Estructura Obligatoria de la Subcarpeta del Plan

Cada plan debe residir en su propia subcarpeta dentro del directorio de planificación del proyecto (ej. `<carpeta-planning>/Plan_XX_<NombreCorto>/`):

```text
<carpeta-planning>/Plan_XX_<NombreCorto>/
├── Humans.md                       # EXCLUSIVO PARA EL HUMANO (Obstáculos, soluciones y resumen ejecutivo)
├── 00_Backlog_Maestro.md           # Checklist global organizado en LOTES PARALELOS (Implementación -> Tests -> Verificación Final)
├── 01_Contratos_Globales.md        # Firmas de métodos, estructuras de DTOs/JSON, rutas REST y Props React
├── Fase_1_<NombreFase>.md          # Especificación atómica detallada de la Fase 1
├── Fase_2_<NombreFase>.md          # Especificación atómica detallada de la Fase 2
├── ...
└── 99_Informe_Fallos_Y_Pendientes.md  # (Se genera SOLO al final de la Etapa 4C si algún test o compilación falla)
```

---

## 2. Diseño "Contract-First" (`01_Contratos_Globales.md`)

Como los subagentes programadores **no compilan ni corren tests durante sus tareas individuales** y muchos trabajan en **lotes paralelos**, el documento `01_Contratos_Globales.md` es la **piedra angular** que garantiza que todas las piezas encajen al final:
1. **Esquemas de Datos / DTOs / JSON:** Nombre exacto de la clase/objeto y lista de sus propiedades con su nombre exacto y tipo de dato.
2. **Firmas de Métodos Públicos de Negocio:** Nombre de la clase, nombre exacto del método, parámetros con su nombre y tipo, constructores de compatibilidad y tipo de retorno.
3. **Contratos de Endpoints REST:** Método HTTP, ruta exacta, parámetros (`@PathVariable`, `@RequestParam`, `@RequestBody`) y DTO de respuesta.
4. **Contratos de Frontend (Hooks, Contextos y Props):** Qué propiedades devuelve cada Custom Hook y qué `props` exactas recibe cada componente visual.

---

## 3. Reglas de Descomposición Atómica y Planificación por Lotes (`Execution Batches`)

### Regla 3.1: Separación Cronológica en 3 Grandes Bloques en `00_Backlog_Maestro.md`
Para evitar que un subagente intente ejecutar un test cuando aún faltan piezas o entre en un bucle infinito intentando arreglar un test fallido, el Backlog Maestro (`00_Backlog_Maestro.md`) debe ordenar la ejecución en **3 bloques secuenciales**:

1. **BLOQUE 1 — Lotes de Implementación (Código de Producción, Estilos y Ficheros de Datos):**
   * Incluye todas las tareas de creación/modificación de Modelos, DTOs, Repositorios, Servicios, Controladores, Hooks, Componentes, CSS y JSONs de datos de todas las fases.
   * **Prohibido compilar o lanzar tests entre estas tareas.** Los subagentes solo escriben el código siguiendo `01_Contratos_Globales.md`.
2. **BLOQUE 2 — Lotes de Escritura de Tests Unitarios (`*Test.java` / `*.test.js`):**
   * Una vez terminadas **todas** las tareas de producción del Bloque 1, se agrupan aquí todas las tareas de creación/actualización de clases de Test Unitario.
   * **Prohibido ejecutar `mvnw test` dentro del subagente programador de la tarea.** El subagente lee la clase de producción ya terminada y la especificación de la tarea de test, escribe el código de `ClaseTest.java` y cierra su tarea inmediatamente.
3. **BLOQUE 3 — Cierre Documental y Verificación Global Única (Sin Parches en Caliente):**
   * Actualización de las skills de navegación/dominio del proyecto.
   * **Ejecución única de compilación y batería completa de tests** realizada al final por el Manager. Si algo falla, **no se corrige código**: se documenta en `99_Informe_Fallos_Y_Pendientes.md`.

### Regla 3.2: Agrupación en Lotes Paralelos Seguros (`2 a 4 tareas por Lote`)
Durante la fase de planificación, debes identificar qué tareas pueden ejecutarse **al mismo tiempo** y agruparlas en `00_Backlog_Maestro.md` bajo cabeceras `#### Lote N (Paralelo — X tareas)`:
* **Tamaño del Lote:** Entre **1 y 4 tareas como máximo por lote** (nunca más de 4 a la vez para no saturar al Manager ni llenar el contexto).
* **Condición de Independencia Total dentro de un mismo Lote:**
  1. Dos tareas del mismo lote **JAMÁS pueden compartir ningún fichero en su ámbito de escritura (`[CREAR]` / `[MODIFICAR]`)**.
  2. Ninguna tarea del `Lote N` puede depender de un fichero que se esté creando/modificando en ese mismo `Lote N` (solo puede depender de tareas de lotes anteriores `Lote 1 .. Lote N-1`).
  * *Ejemplo de Lote Paralelo Ideal:*
    * `Lote 1 (Modelos y DTOs base):` Tarea 2.1 (`Subcategoria.java`, `SubcategoriaDTO.java`) + Tarea 3.1 (`CotizacionHistorica.java`, `CotizacionHistoricaRepository.java`) + Tarea 5.1 (`SaldoCuentaDTO.java`, `ResumenTesoreriaDTO.java`) + Tarea 5.4 (`ComposicionSunburstDTO.java`, `EvolucionCarteraDTO.java`). ¡Las 4 tocan ficheros 100% disjuntos y no dependen entre sí!

### Regla 3.3: Ámbito de Ficheros ($\le 2$ ficheros orientativos) y *File Scope Lock*
* Cada tarea atómica modifica o crea idealmente **1 o 2 ficheros estrechamente acoplados** (ej. `Componente.jsx` + `Componente.css`).
* **Bloqueo de Ámbito (*Scope Lock*):** El subagente programador solo puede editar los ficheros listados en su tarea. **Tampoco debe editar `00_Backlog_Maestro.md` ni `Fase_X.md`** (el Manager marcará `[x]` al finalizar el lote, evitando conflictos de escritura en paralelo).

### Regla 3.4: Los 5 Campos Obligatorios de Toda Tarea en `Fase_X_<Nombre>.md`
1. **`Cuándo (Lote y Dependencias):`** Indica a qué `Lote N` pertenece y qué tareas de lotes previos requiere.
2. **`Ficheros en Ámbito (Scope Lock):`** Lista exacta con `[CREAR]`, `[MODIFICAR]` o `[ELIMINAR]` y la ruta relativa.
3. **`Qué (Objetivo Funcional):`** Descripción concisa de la pieza a implementar.
4. **`Cómo (Instrucciones Quirúrgicas sin Código Fuente):`** Paso a paso detallado (o catálogo de casos *Arrange-Act-Assert* si es una tarea de test).
5. **`Verificación Determinista / Criterio de Cierre:`**
   * En tareas de los Bloques 1 y 2 (Producción y Escritura de Tests): *"Sin compilación intermedia. Verificar que los ficheros en ámbito cumplen al 100% las firmas de `01_Contratos_Globales.md` y el estilo Allman, y emitir el bloque final `[OPENSPEC_STATUS: COMPLETED]`."*
   * En la tarea final del Bloque 3 (Verificación Global): Ejecución de los comandos reales de build y test (`test-backend.ps1`, `npm run build`) y generación de `99_Informe_Fallos_Y_Pendientes.md` si se detectan errores.

---

## 4. Delegación de Redacción de Fases en Paralelo (Ahorro de Tiempo en Planificación)

Para reducir drásticamente el tiempo de la **Etapa 2 (Planificación)**:
1. Tú (el Manager) redactas primero `01_Contratos_Globales.md`.
2. Si el plan tiene varias fases, lanza **Subagentes Planificadores de Fase en lotes paralelos de 2 o 3 a la vez** (usando la **Plantilla 2** de [04-subagent-prompt-templates.md](./04-subagent-prompt-templates.md)) para que redacten simultáneamente `Fase_1.md`, `Fase_2.md`, `Fase_3.md`, etc.
3. Una vez que terminen, tú ensamblas `00_Backlog_Maestro.md` organizando todas sus tareas en **Lotes Paralelos (`Lote 1`, `Lote 2`...)**, redactas `Humans.md` y ejecutas [validate-openspec-plan.ps1](../scripts/validate-openspec-plan.ps1).
