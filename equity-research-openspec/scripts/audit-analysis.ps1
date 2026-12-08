param
(
    [Parameter( Mandatory = $true )]
    [string]$AnalysisDir
)

$ErrorActionPreference = "Stop"
$Criticos = New-Object System.Collections.Generic.List[string]
$Advertencias = New-Object System.Collections.Generic.List[string]
$GapsEncontrados = 0

Write-Host "==========================================================" -ForegroundColor Cyan
Write-Host " AUDITORIA DETERMINISTA FINAL (ETAPA 4C)" -ForegroundColor Cyan
Write-Host " Directorio: $AnalysisDir" -ForegroundColor Cyan
Write-Host "==========================================================" -ForegroundColor Cyan

if( -not ( Test-Path $AnalysisDir ) )
{
    Write-Host "[ERROR FATAL] No existe el directorio: $AnalysisDir" -ForegroundColor Red
    exit 1
}

$BorradoresDir = Join-Path $AnalysisDir "Borradores"
$ChartsDir = Join-Path $AnalysisDir "Charts"

# 1. Verificar existencia de los 7 capitulos obligatorios
$CapsEsperados = @(
    "Cap_00_Modelo_Negocio.md",
    "Cap_01_Auditoria_Cuantitativa.md",
    "Cap_02_Solvencia_Balance.md",
    "Cap_03_Foso_Competitivo.md",
    "Cap_04_Capital_Allocation_Directiva.md",
    "Cap_05_Riesgos_PreMortem.md",
    "Cap_06_Valoracion.md"
)

foreach( $lCap in $CapsEsperados )
{
    $lCapPath = Join-Path $BorradoresDir $lCap
    if( -not ( Test-Path $lCapPath ) )
    {
        $Criticos.Add( "Falta el borrador obligatorio: Borradores/$lCap" )
        continue
    }

    $lText = Get-Content -Path $lCapPath -Raw -Encoding UTF8

    # Placeholders sin rellenar
    if( $lText -match '\{\{[A-Z0-9_]+\}\}' )
    {
        $Criticos.Add( "[$lCap] Contiene marcador de plantilla sin rellenar: $($Matches[0])" )
    }

    # Falso amigo 'billones' con numero (ej. 84.3 billones, $10 billones)
    if( $lText -match '(?i)(USD|\$|EUR)?\s*\d+[\.,]?\d*\s*billones\b' )
    {
        $Criticos.Add( "[$lCap] FALSO AMIGO DETECTADO ('$($Matches[0])'). Prohibido usar 'billones' para miles de millones." )
    }

    # Comprobar presencia minima de citas de fuente [...]
    $lCitas = [regex]::Matches( $lText , '\[[^\]]{3,80}\]' )
    if( $lCitas.Count -lt 3 )
    {
        $Advertencias.Add( "[$lCap] Baja densidad de citas de fuente detectada ($($lCitas.Count) referencias entre corchetes)." )
    }

    # Contar gaps explicitos
    $lGaps = [regex]::Matches( $lText , '(?i)Dato no disponible en la documentaci.+n oficial' )
    $GapsEncontrados += $lGaps.Count

    # Verificar que las imagenes referenciadas existen en Charts/
    $lImgs = [regex]::Matches( $lText , '!\[[^\]]*\]\(([^)]+)\)' )
    foreach( $lImg in $lImgs )
    {
        $lImgRel = $lImg.Groups[1].Value.Trim()
        $lImgName = Split-Path -Leaf $lImgRel
        $lChartCandidate = Join-Path $ChartsDir $lImgName
        if( -not ( Test-Path $lChartCandidate ) )
        {
            $Advertencias.Add( "[$lCap] Referencia a grafico inexistente en Charts/: $lImgRel" )
        }
    }
}

# 2. Comprobar requisitos estructurales clave por capitulo
$Cap3Path = Join-Path $BorradoresDir "Cap_03_Foso_Competitivo.md"
if( Test-Path $Cap3Path )
{
    $lCap3 = Get-Content -Path $Cap3Path -Raw -Encoding UTF8
    if( $lCap3 -notmatch '(?i)Mapa Competitivo' )
    {
        $Advertencias.Add( "[Cap_03_Foso_Competitivo.md] No se detecto la subseccion obligatoria 'Mapa Competitivo'." )
    }
}

$Cap6Path = Join-Path $BorradoresDir "Cap_06_Valoracion.md"
if( Test-Path $Cap6Path )
{
    $lCap6 = Get-Content -Path $Cap6Path -Raw -Encoding UTF8
    if( $lCap6 -notmatch '(?i)DCF' -or $lCap6 -notmatch '(?i)Sensibilidad|WACC' )
    {
        $Advertencias.Add( "[Cap_06_Valoracion.md] Verifica que incluya las tablas de DCF y matriz de sensibilidad WACC." )
    }
}

# 3. Revisar informe final si ya fue ensamblado
$InformesFinales = Get-ChildItem -Path $AnalysisDir -Filter "Informe_Final_*.md" -File -ErrorAction SilentlyContinue
foreach( $lInf in $InformesFinales )
{
    $lInfText = Get-Content -Path $lInf.FullName -Raw -Encoding UTF8
    if( $lInfText -match '\{\{[A-Z0-9_]+\}\}' )
    {
        $Criticos.Add( "[$($lInf.Name)] Contiene marcador sin rellenar: $($Matches[0])" )
    }
    if( $lInfText -match '(?i)(USD|\$|EUR)?\s*\d+[\.,]?\d*\s*billones\b' )
    {
        $Criticos.Add( "[$($lInf.Name)] FALSO AMIGO DETECTADO ('$($Matches[0])')." )
    }
}

# 4. Reporte final
Write-Host "`nMenciones 'Dato no disponible en la documentacion oficial': $GapsEncontrados" -ForegroundColor White

if( $Advertencias.Count -gt 0 )
{
    Write-Host "`n--- ADVERTENCIAS ($($Advertencias.Count)) ---" -ForegroundColor Yellow
    foreach( $lAdv in $Advertencias ){ Write-Host " [!] $lAdv" -ForegroundColor Yellow }
}

if( $Criticos.Count -gt 0 )
{
    Write-Host "`n--- ERRORES CRITICOS ($($Criticos.Count)) ---" -ForegroundColor Red
    foreach( $lCrit in $Criticos ){ Write-Host " [X] $lCrit" -ForegroundColor Red }
    Write-Host "`n[BLOQUEADO] Existen errores criticos. Documentar en 99_Informe_Auditoria_Y_Gaps.md antes de ensamblar." -ForegroundColor Red
    exit 1
}

Write-Host "`n[OK] Auditoria determinista superada (0 errores criticos)." -ForegroundColor Green
exit 0
