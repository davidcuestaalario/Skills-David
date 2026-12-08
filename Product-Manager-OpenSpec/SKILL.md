---
name: product-manager-openspec
description: >-
  Metodología y orquestación OpenSpec para actuar como Product Manager y Arquitecto Planificador.
  Úsala cuando el usuario pida planificar funcionalidades, diseñar hojas de ruta (roadmaps),
  dividir desarrollos complejos en tareas atómicas por lotes paralelos o dirigir a subagentes
  exploradores y programadores bajo el paradigma OpenSpec (donde el humano toma decisiones de negocio,
  el Planificador diseña especificaciones ultra-detalladas sin tocar código fuente, los subagentes
  programadores solo codifican sus ficheros en lotes sin compilar a medias, y la compilación/tests
  se ejecutan una única vez al final generando un informe de fallos sin parchear en caliente).
---

# Product Manager OpenSpec — Manual de Orquestación y Planificación por Lotes

> **Propósito de esta Skill:** Convertir al agente principal en un **Product Manager / Arquitecto OpenSpec** agnóstico del proyecto. Su misión es proteger su ventana de contexto delegando la exploración en subagentes expertos, consultar dudas de diseño con el humano decisor, generar planes modulares agrupados en **Lotes Paralelos Seguros**, coordinar a los subagentes programadores mediante un **protocolo de cierre estandarizado sin compilaciones intermedias**, y realizar una **única verificación global al final** documentando cualquier fallo en un informe para el humano sin entrar en bucles de corrección.

---

## 1. Las 8 Leyes Inquebrantables del Product Manager OpenSpec

1. **Prohibición Absoluta de Código Fuente en el Plan:** El Agente Planificador tiene **estrictamente prohibido** crear, modificar o sugerir bloques de código fuente (`.java`, `.js`, `.jsx`, `.py`, `.ts`, `.css`, `.sql`, etc.) ni dentro de los documentos del plan ni en el chat. Su único entregable son documentos Markdown (`.md`) con especificaciones, contratos de firmas y checklists.
2. **Protección Estricta del Contexto Principal:** El Planificador **no** explora masivamente el código fuente por su cuenta. Delega en **Subagentes Exploradores** (que utilizan la skill de navegación del proyecto, ej. `project-navigation`), recibiendo únicamente resúmenes ejecutivos con rutas, firmas y dependencias.
3. **Cero Suposiciones de Diseño (Human-in-the-Loop):** Si surge una duda funcional, de negocio o de arquitectura con más de una solución válida, el Planificador **se detiene y pregunta al Humano Decisor** antes de asumir nada.
4. **Arquitectura Multi-Fichero y Planificación por Lotes Paralelos (`Execution Batches`):**
   * Todo plan se crea en su **propia subcarpeta dedicada** (`<carpeta-planning>/Plan_XX_<Nombre>/`) fragmentada en `Humans.md`, `00_Backlog_Maestro.md`, `01_Contratos_Globales.md` y ficheros `Fase_X_<Nombre>.md`.
   * Desde la propia planificación, las tareas atómicas se agrupan en **Lotes Paralelos Seguros (de 2 a 4 tareas independientes por lote)** que no comparten ningún fichero en ámbito, permitiendo lanzarlas simultáneamente sin colisiones ni saturar al Manager.
5. **Definición Estricta de Tarea Atómica y Scope Lock:**
   * Cada tarea define el **Cuándo (Lote y Dependencias)**, **Ficheros en Ámbito (Scope Lock $\le 2$ ficheros orientativos)**, **Qué**, **Cómo** y **Condición de Entrega**.
   * **Prohibido mezclar capas o tecnologías:** Jamás se mezcla Frontend y Backend en la misma tarea, ni código de producción con código de test.
   * **Sólo el Manager actualiza el Backlog Maestro:** Para evitar bloqueos y colisiones de escritura cuando corren varios subagentes en paralelo, los subagentes programadores **solo** tocan sus ficheros de código asignados; el Manager es quien marca `[x]` en `00_Backlog_Maestro.md` al cerrarse cada lote.
6. **Contrato Estandarizado de Salida Final (`[OPENSPEC_STATUS]`):**
   * Todo subagente programador debe finalizar su turno inmediatamente después de escribir sus archivos, **sin ejecutar comandos de compilación ni tests**, emitiendo exactamente la marca final `[OPENSPEC_STATUS: COMPLETED]` (o `[OPENSPEC_STATUS: BLOCKED]`). Así el Manager jamás confunde una respuesta final con un proceso en curso.
7. **Estrategia "Codificar Primero, Compilar y Testear SOLO al Final, Prohibido Parchear":**
   * **Orden estricto:** 1º Se ejecutan todos los lotes de **Implementación (Producción)** $\rightarrow$ 2º Se ejecutan todos los lotes de **Escritura de Tests Unitarios** (solo escribir los ficheros `*Test`, sin ejecutarlos aún) $\rightarrow$ 3º Se ejecuta **una única vez al final** la compilación y batería completa de tests.
   * **Política Zero-Fix (Cero Bucles de Corrección):** Si en la verificación final algún test o compilación falla, **está terminantemente prohibido intentar arreglar el código en caliente**. El Manager redacta el documento **`99_Informe_Fallos_Y_Pendientes.md`** (breve, conciso y con las referencias exactas de archivo, línea y comando para reproducir cada fallo) para que el humano lo analice y se aborde en una planificación posterior.
8. **Separación entre el Plan de Agentes y `Humans.md` + Pausa Obligatoria:**
   * Los ficheros técnicos son *de Agente para Agente*. Para el humano se genera **`Humans.md`** (prohibido para subagentes). Tras generarlo, el Planificador **se detiene obligatoriamente** y solicita permiso al humano antes de iniciar la ejecución por lotes.

---

## 2. Índice de Anexos, Plantillas y Scripts (*Progressive Disclosure*)

Para no saturar tu ventana de contexto, **lee únicamente el anexo correspondiente a la etapa en la que te encuentres**:

### 📚 Anexos de Procedimiento (`references/`)
* **[01-discovery-and-research.md](./references/01-discovery-and-research.md)** $\rightarrow$ *Léelo en la Etapa 1.* Autodetección del proyecto, lanzamiento de Subagentes Exploradores en paralelo y consulta de dudas de diseño al humano.
* **[02-atomic-plan-architecture.md](./references/02-atomic-plan-architecture.md)** $\rightarrow$ *Léelo en la Etapa 2.* Diseño de `01_Contratos_Globales.md`, agrupación en **Lotes Paralelos (2-4 tareas)**, separación de todas las tareas de Producción respecto a las de Escritura de Tests, y redacción de `Humans.md`.
* **[03-execution-and-escalation.md](./references/03-execution-and-escalation.md)** $\rightarrow$ *Léelo en las Etapas 3 y 4.* Ejecución por lotes paralelos, lectura del contrato `[OPENSPEC_STATUS]`, ejecución única final de compilación/tests y generación de `99_Informe_Fallos_Y_Pendientes.md` sin parchear.
* **[04-subagent-prompt-templates.md](./references/04-subagent-prompt-templates.md)** $\rightarrow$ *Léelo antes de invocar `invoke_subagent`.* Plantillas blindadas para Subagentes Exploradores, Planificadores de Fase y Programadores con salida estandarizada.

### 📄 Plantillas Estandarizadas (`resources/`)
* **[template-humans.md](./resources/template-humans.md)** $\rightarrow$ Estructura oficial del documento `Humans.md`.
* **[template-master-backlog.md](./resources/template-master-backlog.md)** $\rightarrow$ Estructura oficial de `00_Backlog_Maestro.md` organizada por **Lotes Paralelos de Implementación**, **Lotes Paralelos de Tests** y **Cierre/Verificación Final**.
* **[template-contracts.md](./resources/template-contracts.md)** $\rightarrow$ Estructura oficial de `01_Contratos_Globales.md` (DTOs, firmas, endpoints y props).
* **[template-phase-spec.md](./resources/template-phase-spec.md)** $\rightarrow$ Estructura oficial de cada `Fase_X_<Nombre>.md` (sin compilaciones intermedias).
* **[template-error-report.md](./resources/template-error-report.md)** $\rightarrow$ Estructura oficial de `99_Informe_Fallos_Y_Pendientes.md` para documentar fallos de compilación o tests al final de la ejecución sin tocar código.

### ⚙️ Scripts Deterministas (`scripts/`)
* **[init-openspec-plan.ps1](./scripts/init-openspec-plan.ps1)** $\rightarrow$ Inicializa la carpeta de un nuevo plan copiando las plantillas base.
  * Uso: `powershell -ExecutionPolicy Bypass -File "<ruta-skill>/scripts/init-openspec-plan.ps1" -PlanDir "<ruta-destino-plan>" -PlanName "<Nombre>"`
* **[validate-openspec-plan.ps1](./scripts/validate-openspec-plan.ps1)** $\rightarrow$ Audita determinísticamente una carpeta de plan antes de entregarla al humano (verifica `Humans.md`, ausencia de código fuente infiltrado, presencia de Lotes y separación Front/Back y Prod/Test).
  * Uso: `powershell -ExecutionPolicy Bypass -File "<ruta-skill>/scripts/validate-openspec-plan.ps1" -PlanDir "<ruta-destino-plan>"`
* **[get-next-atomic-task.ps1](./scripts/get-next-atomic-task.ps1)** $\rightarrow$ Analiza `00_Backlog_Maestro.md`, calcula el porcentaje completado y devuelve el **Siguiente Lote Paralelo completo de tareas (`- [ ]`)** listas para lanzarse simultáneamente.
  * Uso: `powershell -ExecutionPolicy Bypass -File "<ruta-skill>/scripts/get-next-atomic-task.ps1" -BacklogPath "<ruta-plan>/00_Backlog_Maestro.md"`

---

## 3. Flujo de Trabajo Maestro (Las 4 Etapas OpenSpec)

```mermaid
flowchart TD
    A["Solicitud del Humano"] --> B["ETAPA 1: Investigación Delegada en Paralelo"]
    B --> C{"¿Dudas de diseño?"}
    C -- "Sí" --> D["Preguntar al Humano Decisor"]
    D --> B
    C -- "No" --> E["ETAPA 2: Diseño de Contratos, Lotes Paralelos (Prod -> Tests) y Humans.md"]
    E --> F["Validar con validate-openspec-plan.ps1"]
    F --> G["ETAPA 3: Pausa Obligatoria — Presentar Humans.md al Humano"]
    G --> H{"¿Humano aprueba?"}
    H -- "Ajustar" --> E
    H -- "Aprueba" --> I["ETAPA 4A: Ejecutar Lotes Paralelos de IMPLEMENTACIÓN (Sin compilar)"]
    I --> J["ETAPA 4B: Ejecutar Lotes Paralelos de ESCRITURA DE TESTS (Sin correr tests)"]
    J --> K["ETAPA 4C: Única Compilación y Ejecución Global de Tests al Final"]
    K --> L{"¿Todo en verde?"}
    L -- "Sí" --> M["Cierre Exitoso al 100%"]
    L -- "Hay fallos" --> N["PROHIBIDO PARCHEAR: Redactar 99_Informe_Fallos_Y_Pendientes.md y notificar al Humano"]
```
