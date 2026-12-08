# Especificación Atómica Inmutable — Fase {{NUMERO_FASE}}: {{NOMBRE_FASE}}

> **DOCUMENTO DE ESPECIFICACIÓN INMUTABLE:** El estado `[ ] / [x]` de estas tareas se gestiona únicamente en [00_Backlog_Maestro.md](./00_Backlog_Maestro.md).
> **Instrucción para Subagentes Programadores:** Lee únicamente el rango de líneas de la `Tarea {{NUMERO_FASE}}.Y` que te ha sido asignada, las reglas de estilo del proyecto y [01_Contratos_Globales.md](./01_Contratos_Globales.md). Respeta el bloqueo estricto de ámbito (*File Scope Lock*): lee primero el estado actual en disco de tus ficheros asignados, no edites ningún fichero fuera de tu lista, no edites el backlog y no ejecutes compilaciones ni tests. Al guardar tus archivos, responde únicamente con `[OPENSPEC_STATUS: COMPLETED]`.

---

## Tarea {{NUMERO_FASE}}.1 — [{{CAPA}}] [TIER: LÓGICA] <Título de la Tarea de Producción>

- **Cuándo (Lote y Dependencias):**
  - Lote asignado en Backlog: `<Lote N (Bloque 1)>`
  - Requiere tener completadas: `<Ninguna / Tarea A.B>`
- **Ficheros en Ámbito (Scope Lock — Máx. 2 ficheros orientativos):**
  - [CREAR] `<ruta/relativa/exacta/Fichero1.ext>`
  - [MODIFICAR] `<ruta/relativa/exacta/Fichero2.ext>`
- **Qué (Objetivo Funcional):**
  - <Explicación clara y directa de qué pieza del contrato queda implementada al terminar esta tarea>.
- **Cómo (Especificación Técnica Paso a Paso — Sin Código Fuente):**
  1. **Lectura previa idempotente:** Si el fichero a modificar ya existe en disco, leerlo completo para respetar cualquier estructura o adición previa.
  2. **Dependencias e interfaz:** <Qué módulos inyectar o importar y qué firma exacta de `01_Contratos_Globales.md` implementar>.
  3. **Reglas de negocio y bordes:** <Fórmulas, transformaciones de datos, precisión numérica y manejo defensivo de nulos/vacíos/errores>.
  4. **Estándares del proyecto:** Cumplir estrictamente las reglas de formato, nomenclatura, documentación de funciones y separación de estilos definidas en el perfil de `00_Backlog_Maestro.md`.
- **Verificación Determinista:**
  - *Sin compilación intermedia:* Comprobar correspondencia 100% exacta con las firmas de `01_Contratos_Globales.md` y las reglas de estilo del proyecto, guardar los ficheros y cerrar el turno con `[OPENSPEC_STATUS: COMPLETED]`.

---

## Tarea {{NUMERO_FASE}}.2 — [BACK-TEST] [TIER: LÓGICA] Tests Unitarios de `<NombreUnidad>` (Solo Escritura)

- **Cuándo (Lote y Dependencias):**
  - Lote asignado en Backlog: `<Lote M (Bloque 2 — Escritura de Tests)>`
  - Requiere tener completadas: `Tarea {{NUMERO_FASE}}.1`
- **Ficheros en Ámbito (Scope Lock):**
  - [CREAR] `<ruta/relativa/exacta/NombreUnidadTest.ext>`
  - *(Solo lectura)* `<ruta/relativa/exacta/NombreUnidad.ext>`
- **Qué (Objetivo Funcional):**
  - Codificar la batería de tests unitarios aislados sobre los caminos normales (*Happy Path*) y casos límite (*Edge Cases*) de `<NombreUnidad>` (incluyendo actualización de mocks si ya existía), lista para ejecutarse en la verificación final.
- **Cómo (Catálogo Exacto de Casos de Prueba a Implementar):**
  - **Aislamiento y Mocks requeridos:** Simular `<Dependencia1, Dependencia2>` usando el framework de testing y mocking estándar del proyecto sin levantar infraestructura pesada (BD/red/servidor).
  - **Casos de prueba obligatorios:**
    1. `<unidadProbada_CuandoEscenarioNormal_DebeResultadoEsperado>`:
       - *Arrange (Given):* <Datos fijos deterministas de entrada y respuestas configuradas en los mocks>.
       - *Act (When):* <Invocación exacta a la función/método bajo prueba>.
       - *Assert (Then):* <Resultado exacto esperado y verificación de llamadas a colaboradores>.
    2. `<unidadProbada_CuandoCasoLimiteOError_DebeComportamientoDefensivo>`:
       - *Arrange (Given):* <Condición límite: entrada nula, colección vacía, duplicado o valor fuera de rango>.
       - *Act (When):* <Invocación exacta a la función/método bajo prueba>.
       - *Assert (Then):* <Excepción o valor de respaldo esperado y verificación de cero efectos secundarios no deseados>.
- **Verificación Determinista:**
  - *Sin ejecución intermedia del runner de tests:* Verificar coincidencia exacta de imports, tipos y firmas mockeadas frente a `<NombreUnidad.ext>`, guardar el archivo y cerrar el turno con `[OPENSPEC_STATUS: COMPLETED]`.
