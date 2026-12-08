param
(
    [Parameter( Mandatory = $true )]
    [string]$AnalysisDir
)

$ErrorActionPreference = "Stop"
$Errores = New-Object System.Collections.Generic.List[string]
$Advertencias = New-Object System.Collections.Generic.List[string]

Write-Host "==========================================================" -ForegroundColor Cyan
Write-Host " VALIDACION DETERMINISTA DEL PLAN (PRE-PAUSA #1)" -ForegroundColor Cyan
Write-Host " Directorio: $AnalysisDir" -ForegroundColor Cyan
Write-Host "==========================================================" -ForegroundColor Cyan

if( -not ( Test-Path $AnalysisDir ) )
{
    Write-Host "[ERROR FATAL] No existe el directorio: $AnalysisDir" -ForegroundColor Red
    exit 1
}

# 1. Ficheros obligatorios del plan
$Obligatorios = @( "Humans.md" , "00_Backlog_Maestro.md" , "01_Fact_Sheet_Financiero.md" )
foreach( $lFile in $Obligatorios )
{
    $lPath = Join-Path $AnalysisDir $lFile
    if( -not ( Test-Path $lPath ) )
    {
        $Errores.Add( "Falta el fichero obligatorio: $lFile" )
    }
    else
    {
        $lText = Get-Content -Path $lPath -Raw -Encoding UTF8
        if( $lText -match '\{\{[A-Z0-9_]+\}\}' )
        {
            $Errores.Add( "[$lFile] Contiene marcadores de plantilla sin rellenar ($($Matches[0]))." )
        }
        if( $lText -match '(?i)\b\d+[\.,]?\d*\s*billones\b' )
        {
            $Errores.Add( "[$lFile] Posible falso amigo detectado ('billones'). Usa millones o 'USD X,XB (miles de millones)'." )
        }
    }
}

# 2. Verificar extractos e insumos de Etapa 0-1
$ExtractosDir = Join-Path $AnalysisDir "00_Inputs\extractos"
if( Test-Path $ExtractosDir )
{
    $Extractos = Get-ChildItem -Path $ExtractosDir -Filter "*.md" -File
    if( $Extractos.Count -eq 0 )
    {
        $Advertencias.Add( "No se encontraron ficheros en 00_Inputs/extractos/. Verifica que la Etapa 1 (Extractores) se haya ejecutado." )
    }
}
else
{
    $Advertencias.Add( "No existe la carpeta 00_Inputs/extractos/." )
}

$FinJson = Join-Path $AnalysisDir "01_financials.json"
if( -not ( Test-Path $FinJson ) )
{
    $Advertencias.Add( "No existe 01_financials.json (si el analisis es 100% manual sin Python, asegurate de que 01_Fact_Sheet_Financiero.md tenga todas las tablas completas)." )
}

# 3. Verificar estructura de lotes en 00_Backlog_Maestro.md
$BacklogPath = Join-Path $AnalysisDir "00_Backlog_Maestro.md"
if( Test-Path $BacklogPath )
{
    $lBacklog = Get-Content -Path $BacklogPath -Raw -Encoding UTF8
    $lCheckboxes = [regex]::Matches( $lBacklog , '(?m)^\s*-\s*\[[ xX]\]\s*\*\*Tarea\s+' )
    if( $lCheckboxes.Count -lt 7 )
    {
        $Errores.Add( "[00_Backlog_Maestro.md] Se esperaban al menos 7 tareas en formato '- [ ] **Tarea X.Y ...**' (encontradas: $($lCheckboxes.Count))." )
    }
    if( $lBacklog -notmatch '(?m)^####\s+Lote\s+' )
    {
        $Errores.Add( "[00_Backlog_Maestro.md] Falta la organizacion en lotes ('#### Lote X: ...')." )
    }
}

# 4. Reporte final
if( $Advertencias.Count -gt 0 )
{
    Write-Host "`n--- ADVERTENCIAS ($($Advertencias.Count)) ---" -ForegroundColor Yellow
    foreach( $lAdv in $Advertencias ){ Write-Host " [!] $lAdv" -ForegroundColor Yellow }
}

if( $Errores.Count -gt 0 )
{
    Write-Host "`n--- ERRORES ($($Errores.Count)) ---" -ForegroundColor Red
    foreach( $lErr in $Errores ){ Write-Host " [X] $lErr" -ForegroundColor Red }
    Write-Host "`n[FALLO] Corrige los errores antes de presentar Humans.md (Pausa #1)." -ForegroundColor Red
    exit 1
}

Write-Host "`n[OK] Plan valido. Listo para presentar Humans.md al Humano (Pausa #1)." -ForegroundColor Green
exit 0
