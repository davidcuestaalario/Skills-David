# Anexo 1: Arranque, Calibración y Preparación de la Lección (Etapas 0, 1 y 2)

> **Cuándo leer este anexo:** Al iniciar un chat en **Modo Nueva Lección** (Etapas 0, 1 y 2).

---

## Etapa 0: Ingesta Determinista de Estado (0 Tokens de Exploración Manual)

1. **Localizar la carpeta del curso en Obsidian:**
   * Por defecto en la bóveda del usuario: `C:\Users\david\Documents\GitHub\Apuntes-Obsidian\<NombreCurso>` (ej. `Java-Backend-Enterprise`). Si el workspace abierto ya es la carpeta del curso o la bóveda, usa su ruta absoluta.
2. **Ejecutar el script de estado:**
   ```powershell
   powershell -ExecutionPolicy Bypass -File "<ruta-skill>/scripts/get-study-status.ps1" -CourseDir "<ruta-curso>"
   ```
   Este script te devuelve en un solo paso:
   * Lecciones en curso (`[~]`) o pendientes de refuerzo (`[!]`).
   * Siguiente lección recomendada (`[ ]`).
   * **Candidato de Repaso Espaciado** (una lección ya consolidada `[x]`, si existe al menos una).
   * **Catálogo exacto de notas existentes** en `Apuntes/` (nombres sin `.md` listos para `[[wikilinks]]`).
3. **Lectura focalizada del Manager:**
   * Lee `00_Plan_De_Estudios_Y_Progreso.md` y `01_Mapa_Arquitectonico_Sanitizado.md`.
   * **PROHIBIDO** abrir decenas de ficheros antiguos de `Clases/` o `Apuntes/`.

---

## Etapa 1 — PAUSA #1: Repaso Espaciado + Calibración Rápida

Antes de invocar a cualquier subagente, conversa directamente con el alumno en un mensaje breve y directo que contenga:

1. **Propuesta de Lección Activa:** Confirma qué lección toca abordar hoy (o la que haya pedido el alumno). Si había una lección previa a medias (`[~]`), pregúntale si prefiere retomarla/corregirla o abrir la nueva.
2. **Pregunta Relámpago de Calentamiento (Solo si ya hay $\ge 1$ lección consolidada `[x]`):**
   * Plantea **1 sola pregunta corta de situación práctica** sobre el candidato de repaso espaciado devuelto por `get-study-status.ps1` (pensada para responderse en 2–3 líneas).
3. **Mini-Diagnóstico de Calibración (2 o 3 preguntas cortas):**
   * ¿Qué te suena o qué crees saber ya sobre los conceptos de esta lección?
   * ¿Qué ficheros, anotaciones, herramientas o errores relacionados con esto has visto en el trabajo (`FWK-Spring` / `FWK-JEE`, pipelines, logs o incidencias)?

> **DETENTE AQUÍ** y espera la respuesta del alumno. No lances subagentes todavía.

---

## Etapa 2: Preparación OpenSpec del Material y Cuaderno de Clase

En cuanto el alumno responda a la calibración:

1. **Comentar brevemente el calentamiento (si lo hubo):** En 2–3 líneas, confirma si acertó la pregunta de repaso espaciado o aclara el matiz clave.
2. **Inicializar el fichero del cuaderno y marcar `[~]` en el Plan:**
   ```powershell
   powershell -ExecutionPolicy Bypass -File "<ruta-skill>/scripts/init-lesson.ps1" -CourseDir "<ruta-curso>" -LessonId "<ID>" -Slug "<Slug_Descriptivo>"
   ```
   *(El script devuelve la ruta exacta creada, ej. `Clases/Clase_01_1_Maven_Ciclo_Vida_Y_Settings.md`).*
3. **Leer [04-subagent-prompt-templates.md](./04-subagent-prompt-templates.md)** y lanzar la orquestación de preparación:
   * **Paso 2A — Subagente `Scout` (`Model: "flash"`):**
     * Misión cerrada: Auditar posibles huecos previos contra `roadmap.sh` / estándares oficiales y curar **entre 2 y 4 recursos de altísima calidad verificados con `search_web`** (aplicando la **Regla Bilingüe Asimétrica**: textos ES/EN traducibles; vídeos con prioridad estricta a Español, o Inglés solo si es una referencia extraordinaria).
     * *File Scope Lock:* Escribe únicamente `Clases/_scout_Clase_<XX>.md`.
   * **Paso 2B — Lote Paralelo de Construcción (`Model: "flash"`):**
     Una vez que `Scout` devuelve `[OPENSPEC_STATUS: COMPLETED]`, el Manager lee `Clases/_scout_Clase_<XX>.md`, diseña las directrices pedagógicas exactas adaptadas a las respuestas de calibración del alumno y lanza en paralelo (sin colisión de archivos):
     1. **Subagente `Workbook-Builder` (`Model: "flash"`):** Rellena el cuaderno completo en `Clases/Clase_<XX>_<Slug>.md` respetando la estructura de `template-lesson-workbook.md`:
        * Explicación base en **3 Capas** (Estándar $\rightarrow$ Cómo funciona un Framework por dentro $\rightarrow$ Tabla espejo `FWK-Spring` vs `FWK-JEE`).
        * Guía de estudio de las fuentes verificadas por `Scout` (indicando exactamente qué sección o minutos mirar).
        * **3 Retos de Consolidación** con bloques `> [TU RESPUESTA]:` vacíos listos para rellenar en Obsidian:
          * *Reto 1 (Técnica Feynman / Simulacro de Ticket de Soporte)*
          * *Reto 2 (Caza del Bug / Lectura de Configuración o Log)*
          * *Reto 3 (Pregunta "Bajo el Capó" sobre diseño interno del Framework)*
        * **Misión de Reconocimiento en el Trabajo (15–20 min)** con pasos concretos en IntelliJ/entorno (buscar clase/anotación, `Find Usages`, dónde poner el breakpoint, qué mirar sin sacar ningún archivo corporativo) y su hueco `> [HALLAZGOS EN EL TRABAJO (CON TUS PALABRAS)]:`.
     2. **Subagente `Lab-Builder` (`Model: "flash"`, OPCIONAL — solo cuando la práctica local en casa aporte valor claro):** Crea en `Labs/Lab_<XX>_<Slug>/` un micro-proyecto Java/Maven mínimo y autocontenido (con un `README.md` de 20 líneas y un hueco/TODO claro para experimentar) verificando que estructura y sintaxis sean válidas.
   * **Limpieza opcional:** Una vez generado el cuaderno y verificado que incorpora las fuentes de `Scout`, puedes eliminar el archivo temporal `Clases/_scout_Clase_<XX>.md` (o conservarlo si aporta referencias extra, pero `Clases/` queda más limpio eliminando `_scout_*`).

---

## PAUSA #2: Entrega al Alumno para Estudio Asíncrono

Presenta al alumno un resumen muy conciso en el chat con:
1. Enlace clicable `file:///` al cuaderno `Clases/Clase_<XX>_<Slug>.md` (y a `Labs/Lab_<XX>_<Slug>/` si se creó laboratorio).
2. Orden recomendado para atacar el cuaderno a su ritmo (ej. *"1º Lee el bloque de 3 capas (5 min), 2º Mira las 2 fuentes guiadas, 3º Rellena los 3 retos en Obsidian y, si mañana tienes hueco en la oficina, haz la Misión de Reconocimiento"*).
3. Recordatorio de cómo continuar: *"Cuando termines de rellenar tus respuestas en el `.md`, vuelve a este chat (o abre uno nuevo con `profesor-openspec`) y dime: 'Revisa mi cuaderno de la Clase <ID>'"*.
