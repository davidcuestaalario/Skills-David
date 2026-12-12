# Profesor OpenSpec Skill (`profesor-openspec`)

Skill modular para Antigravity diseñada para dirigir **planes de estudio técnicos a largo plazo ("1 Chat = 1 Lección")** y construir de forma incremental una **biblioteca de referencia rápida (notas atómicas interconectadas) en Obsidian**, aplicando el paradigma **OpenSpec** (Manager pedagógico en modelo pesado + scripts deterministas en PowerShell + subagentes especialistas `flash` con *File Scope Lock* + auditoría anti-tochacos y sanitización para GitHub).

---

## 1. Filosofía de Diseño

1. **Un Chat por Lección (Cero degradación de contexto):** Toda la memoria a largo plazo reside en disco dentro de la carpeta del curso en Obsidian (`00_Plan_De_Estudios_Y_Progreso.md` y `01_Mapa_Arquitectonico_Sanitizado.md`). Puedes cerrar un chat, tardar tres días en hacer las prácticas y abrir otro chat nuevo para corregir: el Profesor retoma exactamente donde lo dejaste.
2. **Cuaderno de Borrador vs. Biblioteca Limpia:**
   * `Clases/`: Cuadernos de estudio interactivos con fuentes verificadas, ejercicios prácticos tipo ticket de soporte y **Misiones de Reconocimiento para las horas de estudio en el trabajo**.
   * `Apuntes/`: Micro-notas atómicas definitivas ($\le 85$ líneas, lectura en 1–2 minutos), creadas **únicamente cuando ya has comprendido la lección**.
3. **Enfoque Mantenedor de Framework ("Bajo el Capó"):** Separa siempre **(1) Estándar puro**, **(2) Mecanismo interno del motor** (proxies, reflexión, inyección, filtros, plugins) y **(3) Espejo `FWK-Spring` $\leftrightarrow$ `FWK-JEE`**.
4. **Sanitización Automática para GitHub:** `audit-vault.ps1` verifica que ningún apunte supere el límite anti-tochaco, que los `[[wikilinks]]` estén bien formados y que no se cuele accidentalmente información corporativa sensible antes de hacer `git push`.

---

## 2. Registro Global en Antigravity

Al estar dentro de `C:\Users\david\Documents\GitHub\Skills-David` y tener esa ruta registrada en `C:\Users\david\.gemini\config\skills.json`:

```json
{
  "entries": [
    {
      "path": "~/Documents/GitHub/Skills-David"
    }
  ]
}
```

La skill `profesor-openspec` está disponible automáticamente en **cualquier conversación y workspace**.

> **Recomendación de Workspace al estudiar:** Abre directamente `C:\Users\david\Documents\GitHub\Apuntes-Obsidian` como proyecto/workspace en Antigravity cuando inicies tus chats de estudio. Así tanto el Manager como los subagentes `flash` operan a máxima velocidad dentro del sandbox nativo.

---

## 3. Cómo usarla en tu día a día (Los 3 comandos habituales)

### A) Empezar la siguiente lección (Chat nuevo con modelo pesado, ej. Carbon)
> *"Usa `profesor-openspec` sobre `Java-Backend-Enterprise` para empezar la siguiente lección del plan."*
*(O indica una lección específica: "...para dar la Lección 2.1 de Seguridad").*

### B) Corregir un cuaderno que ya has rellenado a tu ritmo
> *"Usa `profesor-openspec` en `Java-Backend-Enterprise` para revisar mis respuestas de `Clase_01_...md`."*

### C) Modo SOS / Post-Mortem tras una incidencia dura en el trabajo
> *"Usa `profesor-openspec` en modo SOS sobre `Java-Backend-Enterprise`: hoy en el trabajo tuvimos una incidencia con [explicado con tus palabras], ayúdame a entender qué pasó por debajo y regístralo."*
