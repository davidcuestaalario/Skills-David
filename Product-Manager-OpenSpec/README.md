# Product Manager OpenSpec Skill

Skill modular y **100% agnóstica del lenguaje** para Antigravity diseñada para orquestar desarrollos de software bajo la metodología **OpenSpec**: el humano toma las decisiones de arquitectura y negocio, el Agente Planificador construye contratos inmutables y hojas de ruta atómicas (sin escribir ni una línea de código fuente), los subagentes programadores ejecutan en **Lotes Paralelos sin compilaciones intermedias**, y la verificación se ejecuta una única vez al final bajo política **Zero-Auto-Fix**.

---

## 1. Principios Clave de Funcionamiento

1. **Protección de Contexto (*Progressive Disclosure* + Lectura Quirúrgica):** El Manager delega la investigación en Subagentes Exploradores paralelos y alimenta a cada Subagente Programador únicamente con los contratos globales y el rango exacto de líneas (`StartLine`–`EndLine`) de su tarea.
2. **Diseño *Contract-First* + Radio de Impacto (*Blast Radius*):** Todas las firmas, DTOs, rutas y props se congelan en `01_Contratos_Globales.md` antes de programar, rastreando automáticamente todos los consumidores y mocks de tests legados afectados.
3. **Ejecución por Lotes Paralelos Seguros (`1 a 4 tareas`):**
   * **Bloque 1:** Todos los lotes de código de producción (sin compilar a medias).
   * **Bloque 2:** Todos los lotes de escritura de tests unitarios (solo escritura, sin ejecutar el runner).
   * **Bloque 3:** Cierre documental + **Única compilación y ejecución global de tests al final**.
4. **Doble Motor de Orquestación (`invoke_subagent` y `run_workflow`) + *Model Tiering*:** Soporta supervisión lote a lote o ejecución automatizada por bloques con validación JSON Schema mediante `run_workflow`, distinguiendo tareas `[TIER: MECÁNICA]` (aptas para modelos rápidos `flash`) y `[TIER: LÓGICA]`.
5. **Política `Zero-Auto-Fix` con Modelo Post-Informe de Dos Vías:** Si algún test falla al final, el agente jamás entra en bucles intentando parchear código; genera `99_Informe_Fallos_Y_Pendientes.md` y cede la decisión al humano:
   * **Vía A (Micro-Parche Quirúrgico Autorizado):** Para ajustes simples y aislados sin riesgo de efecto cascada.
   * **Vía B (Replanificación):** Para fallos de lógica o diseño, usando el informe 99 como semilla del siguiente plan.

---

## 2. Instalación Global desde este Repositorio (`skills.json`)

No necesitas copiar esta carpeta dentro de cada proyecto. Regístrala una sola vez a nivel global en tu máquina editando `~/.gemini/config/skills.json` (en Windows: `C:\Users\<tu-usuario>\.gemini\config\skills.json`):

```json
{
  "entries": [
    {
      "path": "~/Documents/Skills/Skills-David"
    }
  ]
}
```

Con esta configuración, cualquier `git pull` en este repositorio actualizará instantáneamente la skill para todos tus proyectos.

*(Alternativa opcional por proyecto en Windows sin privilegios de administrador)*:
```powershell
cmd /c mklink /J "C:\ruta\proyecto\.agents\skills\Product-Manager-OpenSpec" "C:\ruta\Skills-David\Product-Manager-OpenSpec"
```

---

## 3. Arquitectura Recomendada en 3 Capas (Metodología vs. Stack vs. Proyecto)

Para reutilizar estándares entre proyectos sin romper desarrollos que ya están a mitad de camino:

| Capa | Qué contiene | Dónde vive |
| :--- | :--- | :--- |
| **1. Metodología (`product-manager-openspec`)** | Orquestación, contratos, lotes paralelos y auditoría (agnóstica del stack). | **Repositorio Global (`Skills-David`)** |
| **2. Estándares y Especialistas de Stack** | Reglas de formato (ej. Allman/Clean Code) y skills por tecnología (ej. Spring Boot, React, Python). | **Repositorio Global** *(con posibilidad de copia/override local en `.agents/` si un proyecto antiguo necesita congelar una versión)* |
| **3. Mapa Vivo del Proyecto (`project-navigation`)** | Inventario real de carpetas, entidades, endpoints y dominio de *ese* repositorio concreto. | **Local en cada Proyecto (`.agents/skills/`)** — Prevalece siempre sobre las rutas por defecto de las skills globales |

---

## 4. Estructura de la Skill

```text
Product-Manager-OpenSpec/
├── SKILL.md                                    # Índice maestro y las 8 Leyes OpenSpec
├── README.md                                   # Guía de instalación y arquitectura
├── references/                                 # Manuales cargados bajo demanda según la etapa
│   ├── 01-discovery-and-research.md            # Autodetección, exploradores paralelos y Blast Radius
│   ├── 02-atomic-plan-architecture.md          # Contratos, lotes sin colisión y Model Tiering
│   ├── 03-execution-and-escalation.md          # Ejecución (subagentes / run_workflow) y Modelo de 2 Vías
│   └── 04-subagent-prompt-templates.md         # Plantillas agnósticas de prompts + script base run_workflow
├── resources/                                  # Plantillas Markdown para inicializar planes
│   ├── template-humans.md                      # Resumen ejecutivo exclusivo para el humano
│   ├── template-master-backlog.md              # Fuente única de estado [ ] / [x] por Lotes Paralelos
│   ├── template-contracts.md                   # Contratos globales inmutables
│   ├── template-phase-spec.md                  # Especificación técnica inmutable por fase
│   └── template-error-report.md                # Informe 99 Zero-Auto-Fix con recomendación Vía A / Vía B
└── scripts/                                    # Utilidades deterministas en PowerShell 5.1+ (UTF-8 sin BOM)
    ├── init-openspec-plan.ps1                  # Crea la carpeta y plantillas de un nuevo plan
    ├── validate-openspec-plan.ps1              # Audita leyes, integridad 1:1 y cero colisiones intra-lote
    ├── get-next-atomic-task.ps1                # Devuelve el siguiente lote con StartLine/EndLine (soporta -AsJson)
    └── complete-openspec-batch.ps1             # Marca atómicamente con [x] las tareas completadas de un lote
```

---

## 5. Cómo Usar la Skill en Cualquier Proyecto

1. Abre tu proyecto en Antigravity y pide al agente:
   > *"Usa la skill `product-manager-openspec` para planificar `<funcionalidad o mejoras>`."*
2. El Manager investigará en paralelo, te consultará cualquier decisión de diseño abierta, generará la subcarpeta del plan validada con `validate-openspec-plan.ps1` y se detendrá presentándote **`Humans.md`** antes de escribir una sola línea de código.
