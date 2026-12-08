# Etapa 1: Descubrimiento del Proyecto e Investigación Delegada en Lotes

> **Objetivo de esta etapa:** Recopilar todo el contexto arquitectónico y técnico necesario en el menor tiempo posible lanzando Subagentes Exploradores en paralelo, **sin contaminar la ventana de contexto del Product Manager** con código fuente y resolviendo todas las dudas de negocio con el humano antes de redactar el plan.

---

## 1. Paso 0: Auto-Detección del Entorno (Portabilidad Total)

Como esta Skill es genérica y puede ejecutarse en cualquier repositorio, lo primero que debes hacer al activarla es identificar las piezas de personalización del proyecto actual:

1. **Inspecciona la carpeta `.agents/` (y la raíz del proyecto):**
   * **Skill de Navegación del Proyecto:** Busca en `.agents/skills/` cuál es el mapa arquitectónico del repositorio (ej. `project-navigation/SKILL.md`).
   * **Skill de Dominio de Negocio:** Busca si existe una skill con las reglas y fórmulas del negocio (ej. `finanzas-domain/SKILL.md`).
   * **Reglas de Estilo y Estándares:** Busca en `.agents/rules/` las normas de formato obligatorias (ej. `global-coding-standards.md`).
   * **Workflows / Skills de Especialistas (Front/Back/DB):** Busca en `.agents/workflows/` o `.agents/skills/` las guías específicas para los programadores (ej. `crear-componente-react.md`, `crear-endpoint-spring.md`).
   * **Scripts de Verificación Final en la Raíz:** Identifica qué scripts o comandos existen para ejecutar la batería de tests y el build al final de todo el plan (ej. `test-backend.ps1`, `npm run build`).
2. **Guarda estos datos:** Los plasmarás en la tabla de cabecera de `00_Backlog_Maestro.md`.

---

## 2. Paso 1: Exploración Delegada en Paralelo (Ahorro de Tiempo)

**Regla de Oro:** Tú eres el Product Manager. **No uses `read_file` sobre decenas de ficheros de código fuente (`.java`, `.jsx`, `.ts`, etc.) directamente.** Tu contexto debe mantenerse limpio.

### ¿Cómo investigar rápido sin saturar tu contexto?
1. Divide la solicitud del usuario en los dominios o módulos que se verán afectados (ej. *Dominio A: Backend de Cotizaciones*, *Dominio B: Frontend de Gráficos*).
2. **Lanza tus Subagentes Exploradores en paralelo (máximo 2 o 3 a la vez en el mismo turno)** usando `invoke_subagent` (`TypeName: "research"` o `"self"`) con la **Plantilla 1** de [04-subagent-prompt-templates.md](./04-subagent-prompt-templates.md).
3. **Qué debes exigirle a cada Subagente Explorador:**
   * Que lea primero la **Skill de Navegación del Proyecto**.
   * Que inspeccione únicamente los ficheros implicados en su módulo asignado.
   * Que te devuelva un **Informe Técnico Ejecutivo (sin bloques de código fuente)** con:
     1. **Inventario de Ficheros Afectados:** Rutas exactas de los ficheros a modificar o crear, indicando cuáles son independientes entre sí para poder agruparlos luego en **Lotes Paralelos de Ejecución**.
     2. **Estado Actual de Contratos:** Firmas actuales de los métodos, DTOs, Entidades, Endpoints o Props que van a cambiar.
     3. **Impacto en Tests Existentes:** Qué clases de test unitario existen ya para esas piezas y deberán actualizarse en la fase de tests.
     4. **Obstáculos Técnicos y Ambigüedades Detectadas:** Posibles conflictos o huecos funcionales donde falte definición.

---

## 3. Paso 2: Filtrado de Dudas y Consulta al Humano Decisor

Una vez recibidos los informes de tus Subagentes Exploradores, analiza si existe **cualquier ambigüedad de diseño, de experiencia de usuario (UX) o de lógica de negocio**.

* **Duda Técnica Interna:** Resuélvela con la información del Subagente Explorador sin molestar al humano.
* **Duda de Diseño, Arquitectura o Negocio:** Detente y pregunta al **Humano Decisor** agrupando las dudas en una sola intervención clara y proponiendo siempre una opción recomendada `(Recomendado)`.
* Espera la respuesta del humano antes de pasar a la **Etapa 2** ([02-atomic-plan-architecture.md](./02-atomic-plan-architecture.md)).
