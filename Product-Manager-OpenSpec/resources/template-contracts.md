# Contratos Globales Inmutables — {{NOMBRE_DEL_PLAN}}

> **Regla de Oro para Subagentes:** Los nombres de módulos, clases, funciones, propiedades, tipos, rutas de API, tokens de estilo y props definidos en este documento son **100% inmutables**. Ningún subagente programador puede renombrar, abreviar ni alterar una firma por su cuenta. Si detectas una incompatibilidad insalvable, detente y emite `[OPENSPEC_STATUS: BLOCKED]`.

---

## 1. Contratos de Modelos de Datos, Tipos y Esquemas (DTOs / JSON / Entidades)

### 1.1. `<NombreEstructuraODTO>` (`<ruta.o.modulo.exacto>`)
- **Propósito:** <Qué representa esta estructura de datos>.
- **Decoradores / Metadatos requeridos:** `<Según el stack del proyecto, o N/A>`
- **Propiedades exactas:**
  | Nombre del Campo | Tipo Exacto | Restricciones / Nulabilidad / Valor por Defecto |
  | :--- | :--- | :--- |
  | `<nombreCampo1>` | `<TipoExacto1>` | `<Ej. Obligatorio, precisión decimal o valor inicial>` |
  | `<nombreCampo2>` | `<TipoExacto2>` | `<Ej. Opcional / null cuando no aplica filtro>` |

---

## 2. Contratos de Firmas de Módulos, Repositorios y Servicios + Radio de Impacto

### 2.1. `<NombreServicioOModulo>` (`<ruta.o.modulo.exacto>`)
- **Función / Método:** `<nombreExacto>`
  - **Parámetros de Entrada:** `(<param1>: <Tipo1>, <param2>: <Tipo2>)`
  - **Tipo de Retorno:** `<TipoRetornoExacto>`
  - **Sobrecarga / Retrocompatibilidad:** `<Indicar si se mantiene firma anterior delegando en la nueva>`
  - **Excepciones / Casos Límite:** `<Comportamiento exacto ante nulos, vacíos o errores de validación>`
  - **Consumidores y Mocks Afectados (*Blast Radius*):** `<Lista de clases o tests legados que invocan/mockean este método>`

---

## 3. Contratos de Integración (Endpoints HTTP / Eventos / CLI / IPC)

| Módulo / Controlador | Verbo y Ruta / Canal Exacto | Entrada (`Query` / `Path` / `Body`) | Respuesta Exitosa y Errores |
| :--- | :--- | :--- | :--- |
| `<NombreControlador>` | `<GET / POST / PUT / DELETE> /ruta/...` | `<Parámetros y tipos exactos>` | `<200 OK -> TipoDTO / 400 Bad Request>` |

---

## 4. Contratos de Interfaz, Estado y Estilos (Hooks, Stores, Tokens y Props)

### 4.1. Hook / Store / Contexto `<nombreHookOStore>` (`<ruta/exacta/archivo.ext>`)
- **Parámetros de entrada:** `(<param1>)`
- **Estructura exacta expuesta:**
  - `datos`: `<Tipo / forma exacta>`
  - `loading`: `boolean`
  - `error`: `string | null`
  - `<accion>`: `function(<args>) -> Promise<TipoRetorno>`

### 4.2. Componente / Vista `<NombreComponente>` (`<ruta/exacta/NombreComponente.ext>`)
- **Props exactas aceptadas:**
  - `<prop1>`: `<tipo, obligatoriedad y propósito>`
  - `<onEvento>`: `<firma exacta del callback>`
