# Etapa 2: Arquitectura del Plan Atómico, Contratos, Lotes Paralelos y `Humans.md`

> **Objetivo de esta etapa:** Transformar las decisiones del humano y los informes de exploración en una **subcarpeta de plan modular, agnóstica y 100% determinista**, organizando las tareas en **Lotes Paralelos Seguros (1 a 4 tareas sin colisión de archivos)** y separando estrictamente **1º Implementación de Producción**, **2º Escritura de Tests Unitarios** y **3º Verificación Global Única**.

---

## 1. Estructura Obligatoria de la Subcarpeta del Plan

Cada plan reside en su propia subcarpeta dentro del directorio de planificación del proyecto (ej. `<carpeta-planning>/Plan_XX_<NombreCorto>/`), inicializada con [init-openspec-plan.ps1](../scripts/init-openspec-plan.ps1):

```text
<carpeta-planning>/Plan_XX_<NombreCorto>/
├── Humans.md                          # EXCLUSIVO PARA EL HUMANO (Obstáculos, decisiones, volumen y propuesta de ejecución)
├── 00_Backlog_Maestro.md              # ÚNICA FUENTE DE ESTADO ([ ] / [x]) organizada en LOTES PARALELOS (Bloques 1, 2 y 3)
├── 01_Contratos_Globales.md           # Firmas exactas, esquemas de datos/DTOs, endpoints/eventos y contratos UI/Estado
├── Fase_1_<NombreFase>.md             # Especificación atómica INMUTABLE de la Fase 1
├── Fase_2_<NombreFase>.md             # Especificación atómica INMUTABLE de la Fase 2
├── ...
└── 99_Informe_Fallos_Y_Pendientes.md  # (Generado SOLO en la Etapa 4C si algún build o test falla)
```

---

## 2. Diseño "Contract-First" (`01_Contratos_Globales.md`)

Como los subagentes programadores trabajan en paralelo y **no compilan entre tareas**, `01_Contratos_Globales.md` es la ley suprema que garantiza que Backend, Frontend y Tests encajen a la primera sin escribir código fuente:

1. **Modelos de Datos, Entidades, Tipos o Esquemas JSON/DTO:** Nombre exacto de cada estructura y tabla con el nombre exacto de cada propiedad, tipo de dato, nulabilidad, precisión/escala y valor por defecto.
2. **Firmas Exactas de Interfaces, Repositorios, Servicios o Módulos:** Nombre del módulo/clase, nombre exacto de cada función/método público, parámetros ordenados con sus tipos, constructores o sobrecargas de retrocompatibilidad (para minimizar roturas en consumidores legados) y tipo de retorno.
3. **Contratos de Integración (Endpoints REST / GraphQL / RPC / CLI / Eventos):** Verbo/canal, ruta exacta, parámetros de entrada, payload y estructura de respuesta con códigos de estado.
4. **Contratos de Interfaz y Estado (Hooks, Stores, Contextos, Tokens CSS y Props):** Variables semánticas, propiedades exactas expuestas por cada hook/store y `props` exactas aceptadas por cada componente visual.

---

## 3. Reglas de Descomposición Atómica y Planificación por Lotes (`Execution Batches`)

### Regla 3.1: Fuente Única de Estado (`00_Backlog_Maestro.md`) y Fases Inmutables
* **No dupliques casillas `- [ ]` dentro de `Fase_X_<Nombre>.md`.** Los ficheros `Fase_X_<Nombre>.md` son manuales técnicos **inmutables** de solo lectura durante la Etapa 4.
* Todo el seguimiento de progreso `[ ]` $\rightarrow$ `[x]` vive exclusivamente en `00_Backlog_Maestro.md`. Esto evita tener que editar múltiples ficheros al cerrar un lote paralelo transversal.

### Regla 3.2: Separación Cronológica en 3 Grandes Bloques en `00_Backlog_Maestro.md`
1. **BLOQUE 1 — Lotes Paralelos de Implementación (Código de Producción, Estilos y Datos):**
   * Incluye todas las tareas de creación o modificación de modelos, tipos, repositorios, servicios, controladores, utilidades, hooks, vistas, componentes, estilos y ficheros semilla de todas las fases.
   * **Prohibido compilar o correr tests aquí.**
2. **BLOQUE 2 — Lotes Paralelos de Escritura de Tests Unitarios (`*Test.*` / `*.test.*` / `test_*.*`):**
   * Se ubica **después** de que el 100% del código de producción del Bloque 1 esté escrito.
   * Incluye tanto los tests de las piezas nuevas como **todos los tests legados identificados en el *Blast Radius*** cuyos mocks o llamadas deban adaptarse a las nuevas firmas.
   * **Solo escritura:** Los subagentes leen la clase de producción ya terminada, codifican el fichero de test y finalizan su turno sin ejecutar el runner de tests.
3. **BLOQUE 3 — Cierre Documental y Verificación Global Única (`Zero-Auto-Fix`):**
   * Tarea de actualización de las skills locales del proyecto (ej. `project-navigation`).
   * Tarea final ejecutada por el Manager: compilación global + batería completa de tests una única vez.

### Regla 3.3: Agrupación Matemática en Lotes Paralelos Seguros (`1 a 4 tareas por Lote`)
En `00_Backlog_Maestro.md`, agrupa las tareas bajo cabeceras `#### Lote N (Paralelo — X tareas)`:
* **Tamaño del Lote:** Máximo **4 tareas simultáneas por lote** para no saturar al Manager ni fragmentar la supervisión.
* **Ley de Cero Colisión Intra-Lote (Auditada por `validate-openspec-plan.ps1`):**
  1. Dos tareas del mismo `Lote N` **JAMÁS pueden compartir ningún fichero en su ámbito de escritura (`[CREAR]`, `[MODIFICAR]`, `[ELIMINAR]`)**.
  2. Ninguna tarea del `Lote N` puede depender funcionalmente de otra tarea del mismo `Lote N` (solo de lotes previos `1 .. N-1`).
* **Minimización de *Sequential Edit Drift* (Edición del mismo fichero en varios lotes):**
  * Siempre que sea cohesivo, agrupa todas las modificaciones previstas sobre un mismo fichero en una sola tarea atómica.
  * Si es inevitable que un fichero sea editado en el `Lote A` y ampliado en el `Lote B`, sepáralos en lotes distintos; el validador emitirá un aviso para recordar que el subagente del `Lote B` debe leer el fichero completo dejado por el `Lote A` antes de editarlo.

### Regla 3.4: *Model Tiering* (Etiquetado de Complejidad por Tarea)
Para optimizar velocidad y cuota sin sacrificar precisión, etiqueta cada tarea con su nivel cognitivo:
* **`[TIER: MECÁNICA]`** *(candidata a modelo rápido `flash` si el humano lo autoriza)*: Tareas 100% guiadas por tabla/plantilla sin algoritmos complejos (ej. migrar tokens CSS, crear DTOs/modelos declarativos, generar ficheros JSON semilla, actualizar nombres de props).
* **`[TIER: LÓGICA]`** *(modelo principal `inherit` / `pro`)*: Algoritmos de negocio, cálculos matemáticos, orquestación de estado complejo, servicios con múltiples ramas condicionales o suites de tests con mocks elaborados.

### Regla 3.5: Los 5 Campos Obligatorios de Toda Tarea en `Fase_X_<Nombre>.md`
Cada tarea debe definirse con cabecera `## Tarea X.Y — [CAPA] [TIER: MECÁNICA|LÓGICA] Título` e incluir:
1. **`Cuándo (Lote y Dependencias):`** `Lote N` asignado en el Backlog Maestro y tareas previas requeridas.
2. **`Ficheros en Ámbito (Scope Lock):`** Lista exacta con `[CREAR]`, `[MODIFICAR]` o `[ELIMINAR]` seguida de la ruta relativa entre backticks (orientativamente $\le 2$ ficheros acoplados; nunca mezclar Front+Back ni Producción+Test).
3. **`Qué (Objetivo Funcional):`** Qué parte exacta del contrato queda resuelta.
4. **`Cómo (Especificación Técnica Paso a Paso — Sin Código Fuente):`** Instrucciones quirúrgicas referenciando `01_Contratos_Globales.md`, fórmulas, validaciones de bordes y recordatorio de seguir las reglas de estilo del proyecto. (En tareas de Test: mocks exactos y catálogo numerado de casos con *Arrange / Act / Assert*).
5. **`Verificación Determinista:`** Indicar explícitamente *"Sin compilación/ejecución intermedia: verificar lectura previa idempotente, cumplimiento estricto de `01_Contratos_Globales.md` y estándares del proyecto, y cerrar con `[OPENSPEC_STATUS: COMPLETED]`."* (Solo la tarea final del Bloque 3 ejecuta los comandos reales de compilación y tests).

---

## 4. Redacción Acelerada en Paralelo, `Humans.md` y Auditoría del Plan

1. **Redacción Paralela de Fases:** Una vez que tú (el Manager) has escrito `01_Contratos_Globales.md`, si hay 3 o más fases, lanza **Subagentes Planificadores de Fase en lotes de 2–3 en paralelo** (Plantilla 2 de [04-subagent-prompt-templates.md](./04-subagent-prompt-templates.md)) para redactar los `Fase_X_<Nombre>.md` en una fracción del tiempo.
2. **Ensamblado del Backlog y `Humans.md`:** Construye `00_Backlog_Maestro.md` organizando los Lotes Paralelos sin colisiones y redacta `Humans.md` ([template-humans.md](../resources/template-humans.md)) incluyendo al final la recomendación de **Modo de Ejecución** (`invoke_subagent` vs `run_workflow` y *Model Tiering*).
3. **Auditoría Determinista Obligatoria:** Ejecuta [validate-openspec-plan.ps1](../scripts/validate-openspec-plan.ps1). Prohibido presentar el plan al humano hasta que el validador devuelva **`0 errores`**.
