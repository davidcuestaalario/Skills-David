# Contratos Globales Inmutables — {{NOMBRE_DEL_PLAN}}

> **Regla de Oro para Subagentes:** Los nombres de clases, métodos, propiedades JSON/DTO, rutas REST y props definidos en este documento son **inmutables**. Ningún subagente programador puede cambiar ni abreviar un nombre por su cuenta. Si detectas una incompatibilidad, detente y consulta al Product Manager.

---

## 1. Contratos de Modelos de Datos y DTOs (Backend)

### 1.1. `<NombreClaseDTO>` (`<paquete.exacto.dto>`)
- **Propósito:** <Qué representa este objeto de transferencia>.
- **Anotaciones requeridas:** `<Ej. @Data, @Builder, @NoArgsConstructor, @AllArgsConstructor>`
- **Propiedades exactas:**
  | Nombre del Campo | Tipo Exacto | Restricciones / Escala / Valor por Defecto |
  | :--- | :--- | :--- |
  | `<nombreCampo1>` | `<String / BigDecimal / List<...>>` | `<Ej. Escala 2, RoundingMode.HALF_UP>` |
  | `<nombreCampo2>` | `<Integer / LocalDate>` | `<Ej. Puede ser null si no hay filtro>` |

---

## 2. Contratos de Firmas de Repositorios y Servicios (Backend)

### 2.1. `<NombreClaseService>` (`<paquete.exacto.service>`)
- **Método:** `<nombreMetodoExacto>`
  - **Parámetros de Entrada:** `(<Tipo1> pParametro1, <Tipo2> pParametro2)`
  - **Tipo de Retorno:** `<TipoRetornoExacto>`
  - **Excepciones / Casos Límite:** `<Ej. Lanza IllegalArgumentException si la suma supera 100.00>`

---

## 3. Contratos de Endpoints REST (Comunicación Back $\leftrightarrow$ Front)

| Controlador | Método HTTP y Ruta Exacta | Parámetros (`Query` / `Path` / `Body`) | Respuesta HTTP y Tipo Retorno |
| :--- | :--- | :--- | :--- |
| `<NombreController>` | `<GET / POST / PUT> /api/...` | `Query: pAnioInicio (Integer, opc)` | `200 OK -> ResumenDTO` |

---

## 4. Contratos de Frontend (Custom Hooks, Contextos y Props de Componentes)

### 4.1. Hook `<useNombreHook>` (`<ruta/exacta/useNombreHook.js>`)
- **Parámetros que recibe:** `(<pParam1>)`
- **Objeto exacto que retorna:**
  - `datos`: `<Array / Object — estructura esperada>`
  - `loading`: `boolean`
  - `error`: `string | null`
  - `<handleAccion>`: `function(pArg1) -> Promise<void>`

### 4.2. Componente `<NombreComponente>` (`<ruta/exacta/NombreComponente.jsx>`)
- **Props exactas que recibe:**
  - `<prop1>`: `<tipo y propósito>`
  - `<prop2>`: `<callback y argumentos que envía>`
