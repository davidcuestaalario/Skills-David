param
(
    [Parameter( Mandatory = $true )]
    [string]$PlanDir,

    [Parameter( Mandatory = $true )]
    [string]$PlanName,

    [Parameter( Mandatory = $false )]
    [int]$NumPhases = 2
)

# ------------------------- #
# -- Rutas y Codificación -- #
# ------------------------- #

$ErrorActionPreference = "Stop"
$Utf8NoBom = New-Object System.Text.UTF8Encoding( $false )
$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$ResourcesDir = Join-Path ( Split-Path -Parent $ScriptDir ) "resources"

if( -not ( Test-Path $PlanDir ) )
{
    New-Item -ItemType Directory -Path $PlanDir -Force | Out-Null
    Write-Host "[OK] Carpeta del plan creada en: $PlanDir" -ForegroundColor Green
}

# ------------------------ #
# -- Función de Copiado -- #
# ------------------------ #

function Copy-OpenSpecTemplate
(
    [string]$pTemplateFile,
    [string]$pDestFile,
    [string]$pPhaseNum = "1",
    [string]$pPhaseName = "Fase 1"
)
{
    $lTemplatePath = Join-Path $ResourcesDir $pTemplateFile
    $lDestPath = Join-Path $PlanDir $pDestFile

    if( Test-Path $lDestPath )
    {
        Write-Host "[OMITIDO] Ya existe: $pDestFile" -ForegroundColor Yellow
        return
    }

    $lContent = [System.IO.File]::ReadAllText( $lTemplatePath , [System.Text.Encoding]::UTF8 )
    $lContent = $lContent.Replace( "{{NOMBRE_DEL_PLAN}}" , $PlanName )
    $lContent = $lContent.Replace( "{{NUMERO_FASE}}" , $pPhaseNum )
    $lContent = $lContent.Replace( "{{NOMBRE_FASE}}" , $pPhaseName )

    [System.IO.File]::WriteAllText( $lDestPath , $lContent , $Utf8NoBom )
    Write-Host "[CREADO] $pDestFile" -ForegroundColor Cyan
}

# ------------------------------- #
# -- Generación de Documentos  -- #
# ------------------------------- #

Copy-OpenSpecTemplate -pTemplateFile "template-humans.md" -pDestFile "Humans.md"
Copy-OpenSpecTemplate -pTemplateFile "template-master-backlog.md" -pDestFile "00_Backlog_Maestro.md"
Copy-OpenSpecTemplate -pTemplateFile "template-contracts.md" -pDestFile "01_Contratos_Globales.md"

for( $i = 1; $i -le $NumPhases; $i++ )
{
    $lPhaseFileName = "Fase_${i}_Especificacion.md"
    Copy-OpenSpecTemplate -pTemplateFile "template-phase-spec.md" -pDestFile $lPhaseFileName -pPhaseNum "$i" -pPhaseName "Fase $i"
}

Write-Host "`n[COMPLETADO] Estructura OpenSpec inicializada correctamente en UTF-8 sin BOM para '$PlanName'." -ForegroundColor Green
