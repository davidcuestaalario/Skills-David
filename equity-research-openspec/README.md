# Equity Research OpenSpec Skill

Skill modular para Antigravity diseñada para elaborar **informes de análisis fundamental de empresas** (Quality Investing, Buy & Hold y Dividend Growth) bajo metodología **OpenSpec** (ingesta determinista + lotes paralelos de subagentes + doble control humano + auditoría final).

---

## 1. Cómo versionar esta Skill en GitLab y mantenerla sincronizada

Esta carpeta (`equity-research-openspec/`) es autónoma y puede subirse directamente a un repositorio de GitLab (sola o dentro de un repositorio centralizado de skills, p. ej. `mis-skills-antigravity/`).

### Opción A (Recomendada — Nativa de Antigravity): `skills.json`
No necesitas duplicar la skill ni crear enlaces simbólicos frágiles. Antigravity soporta `skills.json` tanto a nivel de proyecto como global:

* **A nivel de este workspace** (ya configurado en `.agents/skills.json`):
  ```json
  {
    "entries": [
      {
        "path": "Skill"
      }
    ]
  }
  ```
* **A nivel global de tu PC** (si clonas tu repo de GitLab en, por ejemplo, `C:\Users\david\Documents\gitlab-skills`):
  Crea o edita `C:\Users\david\.gemini\config\skills.json`:
  ```json
  {
    "entries": [
      {
        "path": "~/Documents/gitlab-skills"
      }
    ]
  }
  ```
  Con esto, cada `git pull` en `gitlab-skills` actualiza todas tus skills automáticamente en todos tus proyectos.

### Opción B (Alternativa en Windows sin permisos de administrador): Directory Junction
Si prefieres que aparezca físicamente dentro de `.agents/skills/`:
```powershell
cmd /c mklink /J "C:\ruta\proyecto\.agents\skills\equity-research-openspec" "C:\ruta\gitlab-skills\equity-research-openspec"
```

---

## 2. Requisitos del entorno

* **PowerShell 5.1+** (incluido en Windows): ejecuta los scripts de orquestación (`init-analysis.ps1`, `validate-analysis-plan.ps1`, `get-next-batch.ps1`, `audit-analysis.ps1`) sin dependencias externas.
* **Python 3.10+** (para descarga automática de SEC EDGAR / ESEF / `yfinance`, indexado de PDFs, cálculos financieros/DCF y gráficos `matplotlib`):
  * Si aún no tienes Python instalado en Windows:
    ```powershell
    winget install Python.Python.3.12
    ```
  * Después, inicializa el entorno virtual de la skill una sola vez:
    ```powershell
    powershell -ExecutionPolicy Bypass -File ".\scripts\setup-python-env.ps1"
    ```

---

## 3. Cómo lanzar un nuevo análisis

1. Abre una conversación con Antigravity en tu workspace de análisis.
2. (Opcional) Si tienes un Earnings Call Transcript o PDFs de una empresa europea, tenlos listos para depositarlos en `Analisis/<TICKER>_<YYYY-MM>/00_Inputs/`.
3. Pide al agente:
   > *"Usa la skill `equity-research-openspec` para analizar `<NOMBRE EMPRESA>` (`<TICKER>`)."*
4. El Manager creará la carpeta, descargará los datos oficiales disponibles, extraerá los hechos clave en paralelo y se detendrá en la **Pausa #1 (`Humans.md`)** para que valides el enfoque antes de redactar.
