---
tipo: mapa-arquitectonico
curso: "{{TITULO_CURSO}}"
actualizado: {{FECHA}}
tags:
  - arquitectura
---

# 🧭 Mapa Arquitectónico Sanitizado (Memoria Acumulativa entre Chats)

> [!warning] Regla de Sanitización GitHub
> Este documento actúa como memoria viva para que cada nuevo chat con `profesor-openspec` conozca cómo se traducen los estándares de la industria al entorno real de trabajo del alumno, **sin incluir jamás nombres de empresas privadas, URLs internas, credenciales, tickets reales ni paquetes propietarios** (usar siempre `com.empresa.fwk`, `FWK-Spring`, `FWK-JEE`).

---

## 1. Perfil y Contexto del Alumno
* **Rol:** Mantenedor / Soporte de Frameworks Backend (`FWK-Spring` y `FWK-JEE`).
* **Objetivo:** Dominar los cimientos y mecanismos internos ("bajo el capó") para distinguir el estándar de la industria frente a los *wrappers* corporativos, leer trazas/logs con soltura y depurar con criterio.

---

## 2. Tabla Espejo Viva: Estándar vs. `FWK-Spring` vs. `FWK-JEE`

| Capacidad / Capa | Estándar / Motor Base | En `FWK-Spring` | En `FWK-JEE` |
| :--- | :--- | :--- | :--- |
| **Contenedor IoC / DI** | Spring Core vs. Jakarta CDI/EJB | Contexto XML + `@Autowired` selectivo | `@Inject`, `@Stateless`, `@RequestScoped` |

---

## 3. Hallazgos Acumulados de las Misiones en el Trabajo
* *(El Manager añade aquí en formato limpio y genérico los patrones arquitectónicos confirmados por el alumno en sus horas de estudio).*
