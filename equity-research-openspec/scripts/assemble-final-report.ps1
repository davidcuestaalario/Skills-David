param
(
    [Parameter( Mandatory = $true )]
    [string]$AnalysisDir,

    [string]$SynthesisFile = "03_Sintesis_Y_Veredicto.md",

    [string]$OutFileName = ""
)

$ErrorActionPreference = "Stop"

Write-Host "==========================================================" -ForegroundColor Cyan
Write-Host " ENSAMBLADO DETERMINISTA DE INFORME FINAL OPENSPEC" -ForegroundColor Cyan
Write-Host " Directorio: $AnalysisDir" -ForegroundColor Cyan
Write-Host "==========================================================" -ForegroundColor Cyan

if( -not ( Test-Path $AnalysisDir ) )
{
    Write-Host "[ERROR FATAL] No existe el directorio: $AnalysisDir" -ForegroundColor Red
    exit 1
}

$SynthesisPath = if( [System.IO.Path]::IsPathRooted( $SynthesisFile ) ){ $SynthesisFile } else { Join-Path $AnalysisDir $SynthesisFile }
if( -not ( Test-Path $SynthesisPath ) )
{
    Write-Host "[ERROR FATAL] Falta el fichero de sintesis del Manager: $SynthesisPath" -ForegroundColor Red
    Write-Host "Crea primero 03_Sintesis_Y_Veredicto.md a partir de resources/template-final-report.md." -ForegroundColor Yellow
    exit 1
}

if( [string]::IsNullOrWhiteSpace( $OutFileName ) )
{
    $FolderLeaf = Split-Path -Leaf $AnalysisDir
    $OutFileName = "Informe_Final_${FolderLeaf}.md"
}
$OutPath = Join-Path $AnalysisDir $OutFileName
$BorradoresDir = Join-Path $AnalysisDir "Borradores"

$MapaCapitulos = @{
    "<!-- INJECT_CAP_0 -->" = "Cap_00_Modelo_Negocio.md"
    "<!-- INJECT_CAP_1 -->" = "Cap_01_Auditoria_Cuantitativa.md"
    "<!-- INJECT_CAP_2 -->" = "Cap_02_Solvencia_Balance.md"
    "<!-- INJECT_CAP_3 -->" = "Cap_03_Foso_Competitivo.md"
    "<!-- INJECT_CAP_4 -->" = "Cap_04_Capital_Allocation_Directiva.md"
    "<!-- INJECT_CAP_5 -->" = "Cap_05_Riesgos_PreMortem.md"
    "<!-- INJECT_CAP_6 -->" = "Cap_06_Valoracion.md"
}

$Documento = Get-Content -Path $SynthesisPath -Raw -Encoding UTF8

foreach( $lMarker in $MapaCapitulos.Keys )
{
    $lCapName = $MapaCapitulos[$lMarker]
    $lCapPath = Join-Path $BorradoresDir $lCapName

    if( -not ( Test-Path $lCapPath ) )
    {
        Write-Host "[ERROR] Falta el borrador obligatorio: $lCapPath" -ForegroundColor Red
        exit 1
    }

    if( -not $Documento.Contains( $lMarker ) )
    {
        Write-Host "[ERROR] El fichero $SynthesisFile no contiene el marcador $lMarker" -ForegroundColor Red
        exit 1
    }

    $lCapText = Get-Content -Path $lCapPath -Raw -Encoding UTF8

    # 1. Limpiar cualquier bloque accidental [OPENSPEC_STATUS: ...] al final del fichero
    $lCapText = [regex]::Replace( $lCapText , '(?ms)^\s*\[OPENSPEC_STATUS:.*$' , '' ).Trim()

    # 2. Normalizar rutas relativas de graficos: ../Charts/foo.png o ./Charts/foo.png -> Charts/foo.png
    $lCapText = $lCapText.Replace( "](../Charts/" , "](Charts/" ).Replace( "](./Charts/" , "](Charts/" )

    $Documento = $Documento.Replace( $lMarker , $lCapText )
    Write-Host "[OK] Inyectado integramente: $lCapName" -ForegroundColor Green
}

# Verificar que no queden marcadores de plantilla ni de inyeccion
if( $Documento -match '\{\{[A-Z0-9_]+\}\}' )
{
    Write-Host "[ERROR] Quedan placeholders sin rellenar en el documento ensamblado: $($Matches[0])" -ForegroundColor Red
    exit 1
}

if( $Documento -match '<!--\s*INJECT_CAP_\d+\s*-->' )
{
    Write-Host "[ERROR] Quedan marcadores de capitulo sin inyectar: $($Matches[0])" -ForegroundColor Red
    exit 1
}

[System.IO.File]::WriteAllText( $OutPath , ( $Documento.Trim() + "`r`n" ) , ( New-Object System.Text.UTF8Encoding( $false ) ) )
Write-Host "`n[EXITO] Informe Final ensamblado sin perdida de texto en: $OutPath" -ForegroundColor Green
exit 0
