# Anexo 2: Corrección Socrática y Refuerzo del Cuaderno (Etapa 3)

> **Cuándo leer este anexo:** Cuando el alumno indique que ya ha completado (total o parcialmente) un cuaderno `Clases/Clase_<XX>_<Slug>.md` y pida corregirlo o resolver dudas. *(Puede ocurrir en el mismo chat tras la Pausa #2 o en un chat nuevo).*

---

## 1. Principio Rector: La Corrección NUNCA se Delega a un Modelo Ligero

La evaluación pedagógica, la detección de modelos mentales erróneos sutiles y la conexión entre lo que el alumno observó en su trabajo y la arquitectura interna de Spring / Java EE **las realiza siempre el Manager directamente**.

1. Si estás en un chat recién abierto, ejecuta primero `get-study-status.ps1` y lee `00_Plan_De_Estudios_Y_Progreso.md` + `01_Mapa_Arquitectonico_Sanitizado.md`.
2. Lee completo el cuaderno relleno `Clases/Clase_<XX>_<Slug>.md` (y el código de `Labs/Lab_<XX>_<Slug>/` si el alumno tocó un laboratorio local).

---

## 2. Protocolo de Evaluación en 4 Dimensiones

Analiza cada bloque `> [TU RESPUESTA]:` y `> [HALLAZGOS EN EL TRABAJO]:` buscando:

1. **Precisión Conceptual:** ¿Distingue el mecanismo real o se queda en una palabra mágica superficial? (Ej. no basta decir *"Maven lo descarga solo"*; debe entender quién lee `settings.xml`, qué papel juega el repositorio local `.m2/repository` frente a Nexus/Artifactory y cuándo actúa un `<mirror>` o `<profile>`).
2. **Separación Estándar vs. Wrapper Corporativo:** ¿Confunde una pieza propia de su empresa con una característica nativa de Spring o Java EE? Si lo hace, acláraselo explícitamente.
3. **Traducción de los Hallazgos en el Trabajo:**
   * Si el alumno describió con sus palabras lo que vio en IntelliJ, en ficheros de configuración o en logs del trabajo:
     * Explícale **qué patrón estándar de Spring o JEE hay detrás** de eso que acaba de descubrir.
     * Extrae la enseñanza arquitectónica **totalmente sanitizada** (sin nombres de empresa, dominios ni paquetes reales) para incorporarla en `01_Mapa_Arquitectonico_Sanitizado.md`.
4. **Detección de Agujeros Ocultos (*Unknown Unknowns*):** Si una respuesta revela un hueco previo no contemplado en el temario (ej. no entiende cómo funciona el `Classpath` de Java o cómo funciona una firma asimétrica RSA en un JWT), anótalo para sugerir añadir o priorizar una micro-lección en `00_Plan_De_Estudios_Y_Progreso.md`.

---

## 3. Cómo Entregar la Corrección y Decidir el Paso Siguiente

### Caso A: Hay lagunas o errores importantes en algún punto clave
1. **En el chat:**
   * Felicita con sobriedad los puntos bien razonados (indicando *por qué* están bien).
   * Corrige de forma clara, visual (con un mini-diagrama o analogía directa) los conceptos erróneos o incompletos.
   * Responde a todas las dudas que el alumno haya dejado escritas en el cuaderno.
2. **En el cuaderno (`Clases/Clase_<XX>_<Slug>.md`):**
   * Añade al final una sección `## 🔄 Ronda de Refuerzo` con **1 o 2 micro-preguntas muy concretas** (con su hueco `> [TU RESPUESTA REFUERZO]:`) centradas exclusivamente en el punto que falló.
3. **No cierres aún la lección ni destiles a `Apuntes/`** hasta que el alumno resuelva ese micro-refuerzo (o confirme haberlo comprendido si el matiz era menor).

### Caso B: Lección comprendida y objetivos superados
1. **En el chat:** Entrega el feedback final puliendo cualquier pequeño matiz avanzado ("nivel senior / mantenedor de framework") y anuncia que la lección queda superada y pasa a destilarse en la biblioteca limpia `Apuntes/`.
2. **En el cuaderno (`Clases/Clase_<XX>_<Slug>.md`):** Añade una breve sección final `## ✅ Feedback y Cierre del Profesor` resumiendo los 3 aprendizajes clave que se lleva de la sesión.
3. **Pasa inmediatamente al [Anexo 3 (Etapa 4: Destilación y Cierre)](./03-distillation-and-sos-postmortem.md)** para actualizar `01_Mapa_Arquitectonico_Sanitizado.md`, lanzar los subagentes `Note-Cartographer` en paralelo, auditar con `audit-vault.ps1` y cerrar con `complete-lesson.ps1`.
