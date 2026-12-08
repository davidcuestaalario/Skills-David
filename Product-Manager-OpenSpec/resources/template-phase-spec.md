# Especificación Atómica — Fase {{NUMERO_FASE}}: {{NOMBRE_FASE}}

> **Instrucción para Subagentes Programadores:** Lee únicamente la sección de la `Tarea X.Y` que te ha sido asignada y el fichero [01_Contratos_Globales.md](./01_Contratos_Globales.md). Respeta el bloqueo estricto de ámbito (*File Scope Lock*): tienes prohibido crear o editar cualquier fichero que no esté listado en tu tarea, prohibido editar `00_Backlog_Maestro.md` y prohibido ejecutar compilaciones o tests por tu cuenta. Al terminar de guardar tus archivos, responde únicamente con el bloque `[OPENSPEC_STATUS: COMPLETED]`.

---

## Tarea {{NUMERO_FASE}}.1 — [{{CAPA}}] <Título de la Tarea de Producción>

- **Estado:** - [ ] Pendiente
- **Cuándo (Lote y Dependencias):**
  - Lote asignado en Backlog: `<Lote N>`
  - Requiere tener completadas: `<Ninguna / Tarea A.B>`
- **Ficheros en Ámbito (Scope Lock — Máx. 2 ficheros orientativos):**
  - `[CREAR / MODIFICAR]` `<ruta/relativa/exacta/Fichero1.ext>`
  - `[CREAR / MODIFICAR]` `<ruta/relativa/exacta/Fichero2.ext>` *(si aplica)*
- **Qué (Objetivo Funcional):**
  - <Explicación clara y directa de qué pieza del contrato queda implementada al terminar esta tarea>.
- **Cómo (Especificación Técnica Paso a Paso — Sin Código Fuente):**
  1. <Paso 1: Qué dependencias inyectar o importar y bajo qué estructura>.
  2. <Paso 2: Qué método o componente crear/modificar, referenciando su firma exacta en `01_Contratos_Globales.md`>.
  3. <Paso 3: Reglas de negocio, fórmulas matemáticas, escalas de redondeo y tratamiento de nulos/vacíos>.
  4. <Paso 4: Reglas de formato a recordar (Estilo Allman, separadores lógicos, cero estilos inline si es CSS/React, JavaDoc/JSDoc)>.
- **Verificación Determinista:**
  - *Sin compilación intermedia:* Comprobar que los ficheros modificados respetan al 100% las firmas de `01_Contratos_Globales.md` y el estilo Allman, y finalizar el turno devolviendo el bloque estandarizado `[OPENSPEC_STATUS: COMPLETED]`.

---

## Tarea {{NUMERO_FASE}}.2 — [BACK-TEST] Tests Unitarios de `<NombreClase>` (Solo Escritura)

- **Estado:** - [ ] Pendiente
- **Cuándo (Lote y Dependencias):**
  - Lote asignado en Backlog: `<Lote de Tests M (Bloque 2)>`
  - Requiere tener completadas: `Tarea {{NUMERO_FASE}}.1`
- **Ficheros en Ámbito (Scope Lock):**
  - `[CREAR / MODIFICAR]` `<ruta/relativa/exacta/NombreClaseTest.java>`
  - *(Solo lectura)* `<ruta/relativa/exacta/NombreClase.java>`
- **Qué (Objetivo Funcional):**
  - Codificar en `<NombreClaseTest.java>` los tests unitarios sobre los caminos normales (*Happy Path*) y casos límite (*Edge Cases*) de `<NombreClase>` en aislamiento total con mocks, para que sean ejecutados al final del plan.
- **Cómo (Catálogo Exacto de Casos de Prueba a Implementar):**
  - **Mocks requeridos:** `<Repositorio1Mock, Servicio2Mock>` inyectados en `<NombreClase>` mediante `@ExtendWith(MockitoExtension.class)`.
  - **Casos de prueba obligatorios:**
    1. `<metodoProbado_CuandoEscenarioNormal_DebeResultadoEsperado>`:
       - *Arrange (Given):* <Datos fijos de entrada y configuración de `when(...).thenReturn(...)`>.
       - *Act (When):* <Llamada al método bajo prueba>.
       - *Assert (Then):* <Valor exacto esperado y verificación `verify(...)`>.
    2. `<metodoProbado_CuandoCasoLimiteONulo_DebeComportamientoDefensivoOExcepcion>`:
       - *Arrange (Given):* <Condición límite: lista vacía, parámetro nulo, división por cero o duplicado>.
       - *Act (When):* <Llamada al método bajo prueba>.
       - *Assert (Then):* <Excepción esperada o valor por defecto y verificación `verify(..., never())`>.
- **Verificación Determinista:**
  - *Sin ejecución intermedia de `mvnw test`:* Verificar que todos los imports, tipos y firmas mockeadas coinciden con `<NombreClase.java>`, guardar el archivo y finalizar el turno devolviendo el bloque estandarizado `[OPENSPEC_STATUS: COMPLETED]`.
