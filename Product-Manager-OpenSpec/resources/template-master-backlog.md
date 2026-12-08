# Backlog Maestro OpenSpec — {{NOMBRE_DEL_PLAN}}

> **ÚNICA FUENTE DE ESTADO DEL PLAN:** Este documento es el único lugar donde se registra el avance (`[ ]` -> `[x]`).
> **Instrucción para Subagentes Programadores:** No leas `Humans.md` ni edites este fichero (`00_Backlog_Maestro.md`). Lee únicamente `01_Contratos_Globales.md`, las reglas/guías del proyecto y el rango de líneas de tu tarea asignada en `Fase_X_<Nombre>.md`. No ejecutes compilaciones ni tests por tu cuenta; al guardar tus ficheros asignados, finaliza tu turno devolviendo `[OPENSPEC_STATUS: COMPLETED]`.

---

## 1. Perfil y Recursos Detectados del Proyecto

| Recurso del Proyecto | Ruta / Comando en este Repositorio |
| :--- | :--- |
| **Skill de Navegación (Mapa de Código Local)** | `<Ej. .agents/skills/project-navigation/SKILL.md>` |
| **Skill de Dominio de Negocio (Opcional)** | `<Ej. .agents/skills/nombre-dominio/SKILL.md o N/A>` |
| **Reglas Globales de Estilo y Formato** | `<Ej. .agents/rules/coding-standards.md o skill global>` |
| **Guía / Skill Especialista Backend** | `<Ej. ruta a skill/workflow de Backend o N/A>` |
| **Guía / Skill Especialista Frontend** | `<Ej. ruta a skill/workflow de Frontend o N/A>` |
| **Comando Único de Batería de Tests (Solo al Final)** | `<Ej. pytest / npm test / .\test-backend.ps1 / go test ./...>` |
| **Comando Único de Compilación / Build (Solo al Final)** | `<Ej. npm run build / cargo check / mvn test-compile>` |

---

## 2. Índice de Documentos del Plan

1. **[01_Contratos_Globales.md](./01_Contratos_Globales.md)** -> Firmas exactas, esquemas de datos/DTOs, rutas de integración y contratos de UI/estado.
2. **[Fase_1_Especificacion.md](./Fase_1_Especificacion.md)** -> <Descripción breve de la Fase 1>.
3. **[Fase_2_Especificacion.md](./Fase_2_Especificacion.md)** -> <Descripción breve de la Fase 2>.

---

## 3. Checklist Global Organizado por Lotes Paralelos

### BLOQUE 1: Lotes Paralelos de Implementación (Código de Producción y Datos — Sin Compilar)

#### Lote 1 (Paralelo — Modelos y Contratos de Datos Base Disjuntos)
- [ ] **Tarea 1.1 — [BACK-MODEL] [TIER: MECÁNICA] <Título corto de la tarea>** ([Fase 1](./Fase_1_Especificacion.md))
  - *Ficheros:* `<ruta/relativa/Modelo1.ext>`, `<ruta/relativa/Repositorio1.ext>`
- [ ] **Tarea 2.1 — [FRONT-STATE] [TIER: MECÁNICA] <Título corto de la tarea>** ([Fase 2](./Fase_2_Especificacion.md))
  - *Ficheros:* `<ruta/relativa/contextoOStore.ext>`

#### Lote 2 (Paralelo — Lógica de Negocio y Componentes Visuales)
- [ ] **Tarea 1.2 — [BACK-SERVICE] [TIER: LÓGICA] <Título corto de la tarea>** ([Fase 1](./Fase_1_Especificacion.md))
  - *Ficheros:* `<ruta/relativa/Servicio1.ext>`
- [ ] **Tarea 2.2 — [FRONT-UI] [TIER: LÓGICA] <Título corto de la tarea>** ([Fase 2](./Fase_2_Especificacion.md))
  - *Ficheros:* `<ruta/relativa/Componente.ext>`, `<ruta/relativa/ComponenteStyle.ext>`

---

### BLOQUE 2: Lotes Paralelos de Escritura de Tests Unitarios (Solo Escritura — Sin Ejecutar Runner)

#### Lote 3 (Paralelo — Escritura de Tests Nuevos y Adaptación de Mocks Legados)
- [ ] **Tarea 1.3 — [BACK-TEST] [TIER: LÓGICA] Tests Unitarios de `<Servicio1>`** ([Fase 1](./Fase_1_Especificacion.md))
  - *Ficheros:* `<ruta/relativa/Servicio1Test.ext>`
- [ ] **Tarea 2.3 — [FRONT-TEST] [TIER: LÓGICA] Tests Unitarios de `<ComponenteOStore>`** ([Fase 2](./Fase_2_Especificacion.md))
  - *Ficheros:* `<ruta/relativa/Componente.test.ext>`

---

### BLOQUE 3: Cierre Documental y Verificación Global Única (`Zero-Auto-Fix`)

#### Lote Final (Secuencial — Documentación + Compilación/Tests Únicos al Final)
- [ ] **Tarea 2.4 — [DOCS] [TIER: MECÁNICA] Actualización del Mapa de Navegación del Proyecto** ([Fase 2](./Fase_2_Especificacion.md))
  - *Ficheros:* `<ruta-skill-navegacion>`
- [ ] **Tarea 2.5 — [VERIFY-FINAL] [TIER: LÓGICA] Compilación Global Única, Batería de Tests y Generación de `99_Informe_Fallos_Y_Pendientes.md` (Zero-Auto-Fix)** ([Fase 2](./Fase_2_Especificacion.md))
  - *Ficheros:* `99_Informe_Fallos_Y_Pendientes.md` *(solo si se detectan fallos)*
