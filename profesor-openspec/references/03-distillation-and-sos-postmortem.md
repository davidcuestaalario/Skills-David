# Anexo 3: Destilación a Biblioteca Limpia (`Apuntes/`), Cierre y Modo SOS / Post-Mortem

> **Cuándo leer este anexo:**
> * **Etapa 4:** Justo después de dar por superada una lección en Etapa 3.
> * **Modo SOS / Post-Mortem:** Cuando el alumno abre un chat para destripar una incidencia real, un error de configuración/seguridad o un stacktrace/log visto en el trabajo.

---

## Parte A — Etapa 4: Destilación de Micro-Notas Atómicas y Cierre

El objetivo es transformar lo aprendido en **notas de referencia rápida (lectura en 1–2 minutos, $\le 85$ líneas)** dentro de `Apuntes/`, conectadas con el resto de la bóveda mediante `[[wikilinks]]`.

### Paso 1: Actualizar `01_Mapa_Arquitectonico_Sanitizado.md` (Manager)
Si durante la lección o en la Misión de Reconocimiento surgieron nuevos detalles sobre cómo operan `FWK-Spring` o `FWK-JEE` (o testing/pipelines/seguridad), edita `01_Mapa_Arquitectonico_Sanitizado.md` añadiendo la equivalencia de forma **100% sanitizada** (cero nombres propios de empresa, paquetes internos reales o URLs privadas).

### Paso 2: Planificar las Micro-Notas a Destilar (Entre 1 y 4 notas por lección)
* Divide la lección en **conceptos atómicos reutilizables** (ej. en lugar de un mega-fichero `Todo sobre Maven y Entornos.md`, diseña `Maven settings.xml y Repositorios.md`, `Ciclo de Vida y Clasificadores Maven.md` y `Externalizacion de Propiedades por Entorno.md`).
* Revisa la lista de notas ya existentes devuelta por `get-study-status.ps1`:
  * Si ya existe una nota para ese concepto exacto, la misión del subagente será **enriquecerla/actualizarla** sin romper el límite de 85 líneas.
  * Si es nueva, elige su subcarpeta temática dentro de `Apuntes/` (ej. `01_Configuracion_Y_Despliegues/`, `02_Seguridad/`, `03_Core_Spring_Vs_JEE/`, `04_REST_Y_SOAP/`, `05_Kafka_Y_Eventos/`, `06_Debugging_Y_Testing/`).

### Paso 3: Lanzar Lote Paralelo de `Note-Cartographer` (`Model: "flash"`)
* Lee la **Plantilla 4** de [04-subagent-prompt-templates.md](./04-subagent-prompt-templates.md) y [05-obsidian-and-pedagogy-standards.md](./05-obsidian-and-pedagogy-standards.md).
* Lanza **un subagente `Note-Cartographer` por cada fichero `.md` destino** (*File Scope Lock* estricto: `1 Subagente = 1 Nota`, cero colisiones).
* Pásale a cada subagente el **listado de notas existentes + las notas hermanas de este mismo lote** para que inserte `[[wikilinks]]` cruzados exactos desde el primer día.

### Paso 4: Auditoría Determinista Obligatoria (`audit-vault.ps1`)
Cuando todos los `Note-Cartographer` devuelvan `[OPENSPEC_STATUS: COMPLETED]`, ejecuta:

```powershell
powershell -ExecutionPolicy Bypass -File "<ruta-skill>/scripts/audit-vault.ps1" -CourseDir "<ruta-curso>"
```

* Si `audit-vault.ps1` reporta **errores** (nota $> 90$ líneas, frontmatter inválido, pipe `|` sin escapar dentro de un `[[wikilink\|alias]]` en una tabla, marcador `{{...}}` o **alerta de término corporativo no sanitizado**), corrige quirúrgicamente el fichero afectado y vuelve a lanzar `audit-vault.ps1` hasta obtener `0 errores`.

### Paso 5: Cerrar Lección en el Plan Maestro (`complete-lesson.ps1`)
```powershell
powershell -ExecutionPolicy Bypass -File "<ruta-skill>/scripts/complete-lesson.ps1" -CourseDir "<ruta-curso>" -LessonId "<ID>" -NotesCreated "<Nota 1>,<Nota 2>"
```

Despide la sesión listando enlaces clicables `file:///` a las micro-notas creadas en `Apuntes/` e indicando cuál es la siguiente lección recomendada para el próximo chat.

---

## Parte B — Modo SOS / Post-Mortem de Incidencia o Log

Cuando el alumno viene con un fuego o curiosidad puntual del trabajo (*"Hoy falló X y no entendí nada"*, *"¿Cómo se lee este tipo de error?"*):

1. **Seguridad y Sanitización Primero:** Si el alumno menciona por accidente en el chat algún identificador interno de empresa, **jamás lo reproduzcas en ningún archivo `.md`**. Tradúcelo mentalmente e inmediatamente a nombres genéricos (`com.empresa.fwk`, `AppPedidos`, `INC-2026-XX`).
2. **Ejecuta `get-study-status.ps1`** y lee `00_Plan_De_Estudios_Y_Progreso.md` + `01_Mapa_Arquitectonico_Sanitizado.md` para contextualizar el stack.
3. **Autopsia Pedagógica en el Chat (Manager):**
   * Si faltan 1–2 datos clave para entender el fallo, pregúntalos primero de forma concisa.
   * Explica qué ocurrió siguiendo una **Autopsia en 4 pasos**:
     1. **Traducción humana del síntoma / traza de log** (enseñando a leer la traza desde el `Caused by:` más profundo hacia arriba y explicando qué son proxies/filtros intermedios).
     2. **Mecanismo real bajo el capó** (las 3 Capas: Estándar $\rightarrow$ Motor Spring/JEE/WebLogic/Maven $\rightarrow$ Wrapper del Framework).
     3. **Por qué funcionó la solución aplicada** (evitando "recetas mágicas").
     4. **Checklist de Diagnóstico Rápido** para la próxima vez que vea un síntoma parecido (dónde mirar en menos de 3 minutos).
4. **Registro Persistente (Para que el aprendizaje no se pierda en el chat):**
   * Crea un registro breve y sanitizado en `PostMortems/PM_<YYYY-MM-DD>_<Slug>.md` usando `resources/template-incident-postmortem.md`.
   * Si el caso destapó un concepto reutilizable de alto valor que aún no está en `Apuntes/`, lanza 1 subagente `Note-Cartographer` (`flash`) para crear su chuleta atómica.
   * Si reveló un agujero importante en la base del alumno, añade una nota o marca `[!]` en la lección correspondiente de `00_Plan_De_Estudios_Y_Progreso.md`.
   * Ejecuta siempre `audit-vault.ps1` antes de dar por cerrado el Post-Mortem.
