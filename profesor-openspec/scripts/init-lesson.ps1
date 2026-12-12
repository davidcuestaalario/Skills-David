param
(
    [Parameter( Mandatory = $true )]
    [string]$CourseDir,

    [Parameter( Mandatory = $true )]
    [string]$LessonId,

    [Parameter( Mandatory = $true )]
    [string]$Slug,

    [Parameter( Mandatory = $false )]
    [switch]$Force
)

$ErrorActionPreference = "Stop"
$Utf8NoBom = New-Object System.Text.UTF8Encoding( $false )
$FechaHoy = ( Get-Date ).ToString( "yyyy-MM-dd" )
$SkillRoot = Split-Path -Parent $PSScriptRoot
$TemplateWorkbook = Join-Path ( Join-Path $SkillRoot "resources" ) "template-lesson-workbook.md"
$PlanPath = Join-Path $CourseDir "00_Plan_De_Estudios_Y_Progreso.md"
$ClasesDir = Join-Path $CourseDir "Clases"

if( -not ( Test-Path $PlanPath ) )
{
    Write-Host "[ERROR] No existe $PlanPath" -ForegroundColor Red
    exit 1
}

if( -not ( Test-Path $ClasesDir ) )
{
    New-Item -ItemType Directory -Path $ClasesDir -Force | Out-Null
}

$CleanSlug = ( $Slug.Trim() -replace '[^A-Za-z0-9_-]' , '_' ) -replace '_+' , '_'
$IdParts = $LessonId.Trim().Split( '.' )
if( $IdParts.Count -ge 2 )
{
    $PaddedId = "{0:D2}_{1}" -f [int]$IdParts[0], $IdParts[1]
}
else
{
    $PaddedId = $LessonId.Trim().Replace( '.' , '_' )
}

$WorkbookBaseName = "Clase_${PaddedId}_${CleanSlug}"
$WorkbookFileName = "${WorkbookBaseName}.md"
$WorkbookPath = Join-Path $ClasesDir $WorkbookFileName

$Lineas = [System.IO.File]::ReadAllLines( $PlanPath , [System.Text.Encoding]::UTF8 )
$EmDash = [char]0x2014
$EnDash = [char]0x2013
$EscapedId = [regex]::Escape( $LessonId.Trim() )
$PatronTarget = "^(\s*-\s*)\[[ ~x!]\](\s*\*\*[^*]*?$EscapedId\*\*\s*(?:$EmDash|$EnDash|--|-)\s*)(.+)$"

$Encontrado = $false
$TituloLimpio = ""

for( $i = 0; $i -lt $Lineas.Count; $i++ )
{
    if( $Lineas[$i] -match '^actualizado:\s*' )
    {
        $Lineas[$i] = "actualizado: $FechaHoy"
    }
    elseif( $Lineas[$i] -match $PatronTarget )
    {
        $lPrefijo = $Matches[1]
        $lMedio = $Matches[2]
        $lResto = $Matches[3].Trim()
        $TituloLimpio = ( $lResto -replace '\s*\*\([^)]*\)\*\s*$' , '' ).Trim()
        $Lineas[$i] = "${lPrefijo}[~]${lMedio}${TituloLimpio} *(En curso: [[${WorkbookBaseName}]])*"
        $Encontrado = $true
    }
}

if( -not $Encontrado )
{
    Write-Host "[ERROR] No se encontro la Leccion $LessonId en 00_Plan_De_Estudios_Y_Progreso.md" -ForegroundColor Red
    exit 1
}

if( ( -not ( Test-Path $WorkbookPath ) ) -or $Force )
{
    $lTpl = [System.IO.File]::ReadAllText( $TemplateWorkbook , [System.Text.Encoding]::UTF8 )
    $lTpl = $lTpl.Replace( "{{LESSON_ID}}" , $LessonId.Trim() ).Replace( "{{TITULO_LECCION}}" , $TituloLimpio ).Replace( "{{FECHA}}" , $FechaHoy )
    [System.IO.File]::WriteAllText( $WorkbookPath , $lTpl , $Utf8NoBom )
    Write-Host "[CREADO] Cuaderno inicializado: $WorkbookPath" -ForegroundColor Green
}
else
{
    Write-Host "[EXISTENTE] Se conserva cuaderno previo sin sobrescribir: $WorkbookPath" -ForegroundColor Yellow
}

[System.IO.File]::WriteAllLines( $PlanPath , $Lineas , $Utf8NoBom )
Write-Host "[ACTUALIZADO] Leccion $LessonId marcada como [~] En curso en 00_Plan_De_Estudios_Y_Progreso.md" -ForegroundColor Cyan
Write-Host "WORKBOOK_PATH=$WorkbookPath"
