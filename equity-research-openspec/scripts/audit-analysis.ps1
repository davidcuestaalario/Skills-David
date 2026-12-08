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

# Subsecciones obligatorias por capitulo para garantizar 100% de comparabilidad estructural
$SubseccionesObligatorias = @{
    "Cap_00_Modelo_Negocio.md"               = @( "0.1" , "0.2" , "0.3" , "0.4" )
    "Cap_01_Auditoria_Cuantitativa.md"       = @( "1.1" , "1.2" , "1.3" , "1.4" , "1.5" )
    "Cap_02_Solvencia_Balance.md"            = @( "2.1" , "2.2" , "2.3" , "2.4" )
    "Cap_03_Foso_Competitivo.md"             = @( "3.1" , "3.2" , "3.3" )
    "Cap_04_Capital_Allocation_Directiva.md" = @( "4.1" , "4.2" , "4.3" , "4.4" )
    "Cap_05_Riesgos_PreMortem.md"            = @( "5.1" , "5.2" , "5.3" , "5.4" )
    "Cap_06_Valoracion.md"                   = @( "6.1" , "6.2" , "6.3" , "6.4" , "6.5" , "6.6" )
}

foreach( $lCap in ( $SubseccionesObligatorias.Keys | Sort-Object ) )
{
    $lCapPath = Join-Path $BorradoresDir $lCap
    if( -not ( Test-Path $lCapPath ) )
    {
        $Criticos.Add( "Falta el borrador obligatorio: Borradores/$lCap" )
        continue
    }

    $lText = Get-Content -Path $lCapPath -Raw -Encoding UTF8

    # 1. Placeholders sin rellenar
    if( $lText -match '\{\{[A-Z0-9_]+\}\}' )
    {
        $Criticos.Add( "[$lCap] Contiene marcador de plantilla sin rellenar: $($Matches[0])" )
    }

    # 2. Bloque de protocolo [OPENSPEC_STATUS] infiltrado por error dentro del archivo
    if( $lText -match '\[OPENSPEC_STATUS:' )
    {
        $Criticos.Add( "[$lCap] Contiene marca '[OPENSPEC_STATUS:' infiltrada dentro del Markdown (debe ir solo en el mensaje del subagente)." )
    }

    # 3. Falso amigo 'billones' con numero (ej. 84.3 billones, $10 billones)
    if( $lText -match '(?i)(USD|\$|EUR)?\s*\d+[\.,]?\d*\s*billones\b' )
    {
        $Criticos.Add( "[$lCap] FALSO AMIGO DETECTADO ('$($Matches[0])'). Prohibido usar 'billones' para miles de millones." )
    }

    # 4. Verificar subsecciones numeradas obligatorias (### X.Y)
    foreach( $lSub in $SubseccionesObligatorias[$lCap] )
    {
        $lSubEsc = [regex]::Escape( $lSub )
        if( $lText -notmatch "(?m)^###\s+${lSubEsc}\b" )
        {
            $Criticos.Add( "[$lCap] Falta la subseccion estructural obligatoria '### $lSub' (rompe la comparabilidad entre empresas)." )
        }
    }

    # 5. Contar SOLO citas reales [Fuente...], excluyendo enlaces Markdown [texto](url), imagenes ![alt](url) y checkboxes [x]
    $lTextoSinImgsLinks = [regex]::Replace( $lText , '!?\[[^\]]*\]\([^)]+\)' , '' )
    $lCitas = [regex]::Matches( $lTextoSinImgsLinks , '\[(?![ xX]\])[^\]]{3,90}\]' )
    if( $lCitas.Count -lt 3 )
    {
        $Advertencias.Add( "[$lCap] Baja densidad de citas reales de fuente ($($lCitas.Count) citas entre corchetes tras excluir links/imagenes)." )
    }

    # 6. Contar gaps explicitos
    $lGaps = [regex]::Matches( $lText , '(?i)Dato no disponible en la documentaci.+n oficial' )
    $GapsEncontrados += $lGaps.Count

    # 7. Verificar imagenes referenciadas y su existencia en Charts/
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

# 8. Comprobar requisitos especificos de contenido
$Cap3Path = Join-Path $BorradoresDir "Cap_03_Foso_Competitivo.md"
if( Test-Path $Cap3Path )
{
    $lCap3 = Get-Content -Path $Cap3Path -Raw -Encoding UTF8
    if( $lCap3 -notmatch '(?i)Mapa Competitivo' -or $lCap3 -notmatch '(?m)^\|.+\|.+\|' )
    {
        $Advertencias.Add( "[Cap_03_Foso_Competitivo.md] Verifica que incluya la tabla Markdown de 'Mapa Competitivo'." )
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

# 9. Revisar informe final si ya fue ensamblado
$InformesFinales = Get-ChildItem -Path $AnalysisDir -Filter "Informe_Final_*.md" -File -ErrorAction SilentlyContinue
foreach( $lInf in $InformesFinales )
{
    $lInfText = Get-Content -Path $lInf.FullName -Raw -Encoding UTF8
    if( $lInfText -match '\{\{[A-Z0-9_]+\}\}|<!--\s*INJECT_CAP_' )
    {
        $Criticos.Add( "[$($lInf.Name)] Contiene marcador sin rellenar o sin inyectar: $($Matches[0])" )
    }
    if( $lInfText -match '(?i)(USD|\$|EUR)?\s*\d+[\.,]?\d*\s*billones\b' )
    {
        $Criticos.Add( "[$($lInf.Name)] FALSO AMIGO DETECTADO ('$($Matches[0])')." )
    }
    if( $lInfText -match '\]\(\.\./Charts/' )
    {
        $Criticos.Add( "[$($lInf.Name)] Contiene ruta rota '../Charts/' en la raiz (ejecuta assemble-final-report.ps1 para normalizar a 'Charts/')." )
    }
}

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
