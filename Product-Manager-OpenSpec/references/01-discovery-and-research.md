# Etapa 1: Descubrimiento del Proyecto, Radio de Impacto e Investigación Delegada

> **Objetivo de esta etapa:** Identificar las reglas y skills tecnológicas aplicables al repositorio actual (tanto locales como globales), recopilar todo el contexto técnico lanzando Subagentes Exploradores en paralelo **sin contaminar la ventana de contexto del Product Manager** con código fuente, rastrear el radio de impacto en consumidores/tests legados y resolver todas las dudas de diseño con el humano.

---

## 1. Paso 0: Auto-Detección Dual del Entorno (Local + Repositorio Global)

Esta Skill es 100% agnóstica del lenguaje y puede ejecutarse desde un repositorio global compartido (`skills.json`) sobre cualquier proyecto (Java, Python, TypeScript, React, Go, C#, Rust, etc.). Al activarla, identifica primero el ecosistema de reglas y skills disponible:

1. **Inspecciona tanto `.agents/` del proyecto actual como la lista de `Available skills` globales cargadas en sesión:**
   * **Skill de Navegación del Proyecto (Siempre Local al Proyecto):** Busca en `.agents/skills/` el mapa arquitectónico vivo del repositorio (ej. `project-navigation/SKILL.md`).
     * *¿Qué hacer si el proyecto es nuevo o no tiene Skill de Navegación?* Propón al humano incluir una **Fase 0 (o Tarea Inicial)** para generar `.agents/skills/project-navigation/SKILL.md`, evitando que futuros agentes exploren el repositorio a ciegas.
   * **Skill de Dominio de Negocio (Local al Proyecto):** Busca si existe una skill con fórmulas, glosario o reglas de negocio propias del producto (ej. `finanzas-domain/SKILL.md`).
   * **Reglas de Estilo y Estándares de Código (Locales o Globales):** Identifica las reglas activas en `.agents/rules/`, `AGENTS.md`, `GEMINI.md` o skills globales de estándares de código.
   * **Skills / Guías de Especialistas Tecnológicos (Globales o Locales):** Identifica las skills o workflows específicos del stack del proyecto (ej. especialistas de Backend, Frontend, Base de Datos o Testing, ya estén en el repositorio global de skills o en `.agents/skills/` y `.agents/workflows/`).
     * *Regla de Precedencia Anti-Choque:* Si existe tanto una skill tecnológica global como una convención topológica local en `project-navigation` (ej. nombres exactos de carpetas del proyecto actual), **la estructura existente del proyecto documentada en `project-navigation` prevalece siempre** para no romper la coherencia a mitad de un desarrollo.
   * **Comandos de Verificación Final del Proyecto:** Identifica qué scripts o comandos ejecutan el empaquetado/build y la suite completa de tests al final del plan (ej. `pytest`, `npm run build`, `test-backend.ps1`, `cargo test`, `go test ./...`).
2. **Nota sobre Ejecución de Scripts de esta Skill desde Ruta Global:**
   * Si `Product-Manager-OpenSpec` reside en un directorio global fuera del workspace activo y el sandbox de terminal deniega el acceso a `<ruta-skill>/scripts/*.ps1`, ejecuta únicamente la llamada al script `.ps1` con `BypassSandbox: true` manteniendo el resto de operaciones dentro del sandbox estándar.
3. **Registra el Perfil:** Plasmarás todas estas rutas y comandos exactos en la tabla de cabecera de `00_Backlog_Maestro.md`.

---

## 2. Paso 1: Exploración Delegada en Paralelo + Rastreo de *Blast Radius*

**Regla de Oro:** Tú eres el Product Manager. **No uses `read_file` sobre decenas de ficheros de código fuente directamente.** Tu contexto debe mantenerse ligero para orquestar con precisión.

### ¿Cómo investigar rápido y sin puntos ciegos?
1. Divide la solicitud del usuario en los dominios o módulos afectados (ej. *Módulo A: Persistencia y Servicios*, *Módulo B: Interfaz y Gráficos*).
2. **Lanza Subagentes Exploradores en paralelo (2 o 3 simultáneos en el mismo turno)** usando `invoke_subagent` (`TypeName: "research"` o `"self"`) con la **Plantilla 1** de [04-subagent-prompt-templates.md](./04-subagent-prompt-templates.md).
   * *Tip de Velocidad:* Si el usuario autoriza modelos ligeros para exploración pura de lectura, `Model: "flash"` acelera drásticamente esta fase; por defecto usa `"inherit"`.
3. **Exige en cada Informe Técnico Ejecutivo (sin bloques de código fuente) estos 5 apartados:**
   1. **Inventario de Ficheros Afectados:** Rutas exactas a crear, modificar o eliminar, señalando cuáles son disjuntas entre sí para agruparlas en **Lotes Paralelos**.
   2. **Estado Actual de Contratos:** Firmas actuales de funciones/métodos, estructuras de datos/DTOs, rutas de API o Props/Hooks implicados.
   3. **Radio de Impacto en Consumidores y Mocks Legados (*Blast Radius* — CRÍTICO):**
      * Si se va a cambiar o sobrecargar la firma de una función, método, constructor o componente existente, el explorador **debe buscar todas las referencias a ese símbolo en todo el repositorio (incluyendo `test/` o `src/test/`)**.
      * Ejemplo clásico: si cambia un método de `MiServicio`, no basta con anotar `MiServicioTest`; hay que detectar también `MiControladorTest` u otros tests que hagan *mock / stub* de `MiServicio` para que sus mocks no fallen en la verificación final.
   4. **Cobertura de Tests a Crear o Actualizar:** Qué ficheros de test unitario nuevos o existentes deberán incluirse en el Bloque 2 del plan.
   5. **Obstáculos Técnicos y Ambigüedades de Diseño:** Posibles colisiones, casos límite sin definir o decisiones de negocio abiertas.

---

## 3. Paso 2: Filtrado de Dudas y Consulta al Humano Decisor

Recibidos los informes de tus Subagentes Exploradores, separa lo técnico de lo funcional:

* **Duda Técnica Interna** (ej. *¿Qué utilidad existente formatea fechas o qué tests mockean este servicio?*): Resuélvela con los datos del Explorador **sin molestar al humano**.
* **Duda de Diseño, Arquitectura, UX o Negocio** (ej. *¿Qué ocurre ante datos huérfanos?, ¿Qué comportamiento visual o fórmula financiera se prefiere entre dos alternativas?*):
  1. **Detente y pregunta al Humano Decisor** agrupando todas las dudas en una única intervención estructurada (usando `ask_question` para opciones múltiples cerradas o lista numerada concisa).
  2. Incluye siempre en cada pregunta una opción marcada como **`(Recomendado)`** con una justificación de 1 línea.
  3. Espera la respuesta del humano antes de iniciar la **Etapa 2** ([02-atomic-plan-architecture.md](./02-atomic-plan-architecture.md)).
