# Informe de Fallos y Pendientes — {{NOMBRE_DEL_PLAN}}

> **[!WARNING] POLÍTICA ZERO-FIX (SIN CORRECCIÓN EN CALIENTE)**
> Este documento ha sido generado automáticamente por el Product Manager OpenSpec al finalizar la ejecución de todas las tareas y correr la verificación global única. Siguiendo la metodología OpenSpec, **no se ha modificado ningún fichero a ciegas para intentar parchear estos fallos**. Su objetivo es que el Programador Humano analice las causas y autorice un plan específico de corrección.

---

## 1. Resumen de la Verificación Global Final

| Suite Verificada | Comando Ejecutado | Estado | Resumen de Resultados |
| :--- | :--- | :--- | :--- |
| **Frontend Build** | `<Ej. npm --prefix .\frontend-finanzas run build>` | `<✅ OK / ❌ FALLO>` | `<Ej. Compilación limpia en 3.2s>` |
| **Backend Tests** | `<Ej. .\test-backend.ps1>` | `<✅ OK / ❌ FALLO>` | `<Ej. 180 ejecutados, 178 en verde, 2 fallos>` |

---

## 2. Catálogo Conciso de Fallos Detectados

### Fallo #1: `<Nombre Corto del Error o Test Fallido>`
- **Tarea Relacionada del Plan:** `Tarea <X.Y> (<Fase_X>)`
- **Fichero y Línea del Fallo:** `[NombreArchivo.ext](file:///ruta/absoluta/NombreArchivo.ext#L120)`
- **Fichero de Producción Implicado:** `[ClaseProduccion.ext](file:///ruta/absoluta/ClaseProduccion.ext#L85)`
- **Comando Exacto para Reproducir:**
  `.\backend-finanzas\mvnw.cmd -f .\backend-finanzas\pom.xml test -Dtest=ClaseTest#nombreMetodo`
- **Error Reportado por Consola:**
  `<Resumen de 1-2 líneas del mensaje de excepción o AssertionFailedError: expected X but was Y>`
- **Causa Raíz Identificada (Diagnóstico sin tocar código):**
  <Explicación concisa en 1-2 líneas de por qué ocurre el fallo y qué habría que ajustar en el próximo plan>.
