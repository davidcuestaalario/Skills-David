# Anexo 5: Estándares Editoriales de Obsidian, Pedagogía 3 Capas y Sanitización GitHub

> **Propósito de este anexo:** Definir las reglas de formato Obsidian Flavored Markdown, tamaño atómico, selección de fuentes y sanitización que deben cumplir todos los subagentes y que audita determinísticamente `scripts/audit-vault.ps1`.

---

## 1. Regla Anti-Tochaco (Referencia Rápida vs. Enciclopedia Infinita)

* **En `Apuntes/` (Biblioteca Limpia):**
  * **1 Fichero = 1 Concepto Atómico.** Si un tema tiene tres piezas distintas (ej. `Active Directory (LDAP/Kerberos)`, `ADFS / IdP y Emisión de Tokens OAuth2`, `Flujo Client Credentials vs ROPC`), son **tres micro-notas distintas** enlazadas entre sí con `[[wikilinks]]`, jamás un monolito de 400 líneas.
  * **Extensión objetivo:** **45 a 85 líneas totales** (incluyendo frontmatter YAML). El script `audit-vault.ps1` lanza error si una nota de `Apuntes/` supera las **90 líneas**.
  * **Estilo de redacción:** Directo al grano, pensado para que tu "yo del futuro" lo abra en mitad de una incidencia y entienda el concepto o encuentre la propiedad/causa del fallo en **menos de 90 segundos**.
* **En `Clases/` (Cuaderno de Trabajo):**
  * Puede ser más extenso (120–250 líneas) porque incluye la explicación guiada de 3 capas, las fuentes comentadas, los 3 ejercicios prácticos con huecos de respuesta, la misión para el trabajo y la corrección posterior del Profesor.

---

## 2. Convenciones de Obsidian Flavored Markdown y Bases (`.base`)

1. **Frontmatter YAML Obligatorio en `Apuntes/`** (alimenta automáticamente `Tablero_Conocimientos.base`):
   ```yaml
   ---
   tipo: apunte
   bloque: 01-configuracion
   estado: consolidado
   nivel: base
   fwk:
     - estandar
     - fwk-spring
     - fwk-jee
   leccion_origen: "[[Clase_01_1_Maven_Ciclo_Vida_Y_Settings]]"
   actualizado: 2026-12-12
   tags:
     - backend/configuracion
   aliases: []
   ---
   ```
   * Valores válidos para `bloque`: `01-configuracion`, `02-seguridad`, `03-core-spring-jee`, `04-rest-soap`, `05-kafka`, `06-debugging-testing`.
   * Valores válidos para `nivel`: `base`, `intermedio`, `internals`.
   * Valores válidos para `estado`: `consolidado`, `repasar`.
2. **Enlaces Internos (`[[wikilinks]]`) vs. Enlaces Externos:**
   * Para conectar notas dentro de la bóveda usa **siempre** `[[Nombre Exacto del Fichero]]` o `[[Nombre Exacto del Fichero|texto visible]]`. Obsidian resuelve por nombre de fichero sin importar la subcarpeta.
   * **REGLA CRÍTICA EN TABLAS MARKDOWN:** Dentro de una celda de tabla Markdown, el separador de alias `|` **debe escaparse con barra invertida**: `[[Maven settings.xml\|settings.xml]]`. Si escribes `|` sin escapar, rompes las columnas de la tabla.
   * Deja siempre una línea en blanco antes de cualquier tabla Markdown o bloque de código.
   * Para URLs web externas usa enlaces estándar `[Título de la fuente](https://...)`.
3. **Callouts de Obsidian recomendados:**
   * `> [!abstract] En 1 frase` $\rightarrow$ Definición ultra-condensada al inicio de cada apunte.
   * `> [!tip] Bajo el capó (Cómo lo hace el Framework)` $\rightarrow$ Mecanismo interno real (proxies, reflexión, CDI, filtros).
   * `> [!warning] Trampa habitual en soporte / incidencias` $\rightarrow$ Causa raíz típica de errores (401/403, Classpath, XML/anotaciones).
4. **Diagramas Mermaid seguros:**
   * Usa `flowchart TD`, `flowchart LR` o `sequenceDiagram`.
   * Pon siempre entre comillas dobles cualquier etiqueta de nodo que contenga paréntesis, corchetes, dos puntos o barras: `A["App Cliente (FWK-Spring)"] --> B["IdP / STS (OAuth2)"]`.

---

## 3. Pedagogía "Bajo el Capó" (Las 3 Capas Obligatorias)

Siempre que un tema toque frameworks, configuración, seguridad, APIs o mensajería:
1. **Capa 1 — El Estándar Puro:** Qué dice el protocolo o herramienta base (HTTP, OAuth2 RFC 6749, JWT RFC 7519, Maven estándar, Servlet Spec, Kafka nativo) sin mencionar todavía ningún framework corporativo.
2. **Capa 2 — La Magia Interna del Motor:** Cómo consigue Java / Spring / Jakarta EE que una simple etiqueta XML o anotación `@...` ejecute código por detrás (ej. `BeanPostProcessor`, `JdkDynamicAopProxy` / `CGLIB`, `CDI Extension` + `@Produces` + `@Qualifier`, `FilterChain`, `SOAPHandler`, generadores de código Maven en `target/generated-sources`).
3. **Capa 3 — Espejo `FWK-Spring` $\leftrightarrow$ `FWK-JEE`:** Tabla rápida comparando cómo se manifiesta ese mismo concepto en un framework basado en Spring clásico (XML + anotaciones selectivas) frente a un framework basado en Java EE (CDI/EJB/JAX-RS/JAX-WS sobre servidor de aplicaciones como WebLogic).

---

## 4. Jerarquía de Fuentes y Regla Bilingüe Asimétrica

* **Fuentes de Texto (Español o Inglés):**
  * Nivel Oro: Documentación oficial (Apache Maven, Spring Framework Reference —prestando atención a Core/XML además de Boot—, Jakarta EE / Oracle Java EE Tutorial, Confluent Kafka Docs, RFCs/OWASP) y `roadmap.sh/backend` o `roadmap.sh/java` como mapa de verificación.
  * Nivel Plata: Artículos técnicos de alta reputación pedagógica (Baeldung, Martin Fowler, Microservices.io para patrones como *Transactional Outbox*, Vlad Mihalcea para JPA).
* **Fuentes en Vídeo (YouTube / Charlas):**
  * **Prioridad 1 — Español (`[Vídeo ES]`):** Canales divulgativos rigurosos o charlas técnicas en español (ej. conferencias tipo Spring I/O en español, JBCNConf/Commit Conf en castellano, canales técnicos de arquitectura Java/Kafka/Seguridad bien valorados).
  * **Prioridad 2 — Inglés (`[Vídeo EN - Alta calidad]`):** Solo cuando explique el concepto visualmente mucho mejor que cualquier vídeo disponible en español. Avisa siempre al alumno de que está en inglés y qué tramo de minutos es el esencial.

---

## 5. Sanitización Estricta para Repositorio GitHub

La bóveda `Apuntes-Obsidian` se sincroniza con GitHub. Por seguridad profesional y cumplimiento normativo:
* **PROHIBIDO incluir:**
  * Nombres reales de la empresa empleadora del alumno o de sus proveedores/sistemas internos propietarios.
  * Paquetes Java reales de la empresa (sustituir siempre por `com.empresa.fwk`, `com.empresa.app` o `org.ejemplo`).
  * URLs de intranet, servidores internos, nombres de repositorios Nexus/Artifactory reales o colas/tópicos corporativos reales.
  * Identificadores reales de tickets de Jira corporativos o nombres y apellidos de compañeros/consultantes.
* **Nomenclatura estándar sanitizada en toda la bóveda:**
  * `FWK-Spring` (para referirse al arquetipo/framework corporativo basado en Spring clásico + XML + tests integrados).
  * `FWK-JEE` (para referirse al arquetipo/framework corporativo basado en Java EE: CDI, EJB, JAX-RS, JAX-WS sobre servidor de aplicaciones).
  * `ServidorApp (WebLogic)` / `RepoArtefactos (Artifactory/Nexus)` / `Directorio PermisosBD` (para referirse a una BD corporativa de roles/grupos de operación).
