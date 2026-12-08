# Backlog Maestro OpenSpec — {{NOMBRE_DEL_PLAN}}

> **Instrucción para Subagentes Programadores:** No leas `Humans.md` ni edites este fichero (`00_Backlog_Maestro.md`). Lee únicamente `01_Contratos_Globales.md` y la sección de tu tarea asignada dentro de `Fase_X_<Nombre>.md`. No ejecutes compilaciones ni tests por tu cuenta; al guardar tus ficheros asignados, finaliza tu turno devolviendo el bloque `[OPENSPEC_STATUS: COMPLETED]`. El Manager marcará `[x]` al cierre de cada lote.

---

## 1. Perfil y Recursos Detectados del Proyecto

| Recurso del Proyecto | Ruta / Comando en este Repositorio |
| :--- | :--- |
| **Skill de Navegación (Mapa de Código)** | `<Ej. .agents/skills/project-navigation/SKILL.md>` |
| **Skill de Dominio de Negocio** | `<Ej. .agents/skills/finanzas-domain/SKILL.md>` |
| **Reglas Globales de Estilo y Formato** | `<Ej. .agents/rules/global-coding-standards.md>` |
| **Guía Especialista Backend** | `<Ej. .agents/workflows/crear-endpoint-spring.md>` |
| **Guía Especialista Frontend** | `<Ej. .agents/workflows/crear-componente-react.md>` |
| **Comando Único de Batería de Tests Backend (Solo al Final)** | `<Ej. .\test-backend.ps1>` |
| **Comando Único de Verificación Frontend (Solo al Final)** | `<Ej. npm --prefix .\frontend-finanzas run build>` |

---

## 2. Índice de Documentos del Plan

1. **[01_Contratos_Globales.md](./01_Contratos_Globales.md)** $\rightarrow$ Firmas exactas de métodos, estructuras de DTOs/JSON, rutas REST y Props React.
2. **[Fase_1_Nombre.md](./Fase_1_Nombre.md)** $\rightarrow$ <Descripción breve de la Fase 1>.
3. **[Fase_2_Nombre.md](./Fase_2_Nombre.md)** $\rightarrow$ <Descripción breve de la Fase 2>.

---

## 3. Checklist Global Organizado por Lotes Paralelos

### BLOQUE 1: Lotes Paralelos de Implementación (Código de Producción y Datos — Sin Compilar)

#### Lote 1 (Paralelo — Modelos y DTOs Base Independientes)
- [ ] **Tarea 1.1 — [BACK-MODEL] <Título corto de la tarea>** ([Fase 1](./Fase_1_Nombre.md))
  - *Ficheros:* `<ruta/fichero1>`, `<ruta/fichero2>`
- [ ] **Tarea 2.1 — [BACK-DTO] <Título corto de la tarea>** ([Fase 2](./Fase_2_Nombre.md))
  - *Ficheros:* `<ruta/fichero3>`

#### Lote 2 (Paralelo — Servicios y Componentes Base)
- [ ] **Tarea 1.2 — [BACK-SERVICE] <Título corto de la tarea>** ([Fase 1](./Fase_1_Nombre.md))
  - *Ficheros:* `<ruta/Servicio.java>`
- [ ] **Tarea 2.2 — [FRONT-UI] <Título corto de la tarea>** ([Fase 2](./Fase_2_Nombre.md))
  - *Ficheros:* `<ruta/Componente.jsx>`, `<ruta/Componente.css>`

---

### BLOQUE 2: Lotes Paralelos de Escritura de Tests Unitarios (Solo Escritura — Sin Ejecutar Tests)

#### Lote 3 (Paralelo — Escritura de Tests Unitarios)
- [ ] **Tarea 1.3 — [BACK-TEST] Tests Unitarios de `<NombreClase1>`** ([Fase 1](./Fase_1_Nombre.md))
  - *Ficheros:* `<ruta/Servicio1Test.java>`
- [ ] **Tarea 2.3 — [BACK-TEST] Tests Unitarios de `<NombreClase2>`** ([Fase 2](./Fase_2_Nombre.md))
  - *Ficheros:* `<ruta/Servicio2Test.java>`

---

### BLOQUE 3: Cierre Documental y Verificación Global Única (`Zero-Fix Policy`)

#### Lote Final (Secuencial — Documentación + Compilación/Tests Únicos al Final)
- [ ] **Tarea F.1 — [DOCS] Actualización del Mapa de Navegación del Proyecto**
  - *Ficheros:* `<ruta-skill-navegacion>`
- [ ] **Tarea F.2 — [VERIFY-FINAL] Compilación Global, Ejecución de Batería de Tests y Generación de `99_Informe_Fallos_Y_Pendientes.md` (Si hay fallos, prohibido parchear)**
  - *Ficheros:* `99_Informe_Fallos_Y_Pendientes.md` *(solo si se detectan errores)*
