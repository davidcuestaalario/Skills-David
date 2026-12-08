param
(
    [Parameter( Mandatory = $true )]
    [string]$BaseDir,

    [Parameter( Mandatory = $true )]
    [string]$Ticker,

    [Parameter( Mandatory = $true )]
    [string]$CompanyName,

    [ValidateSet( "US" , "EU" , "OTHER" )]
    [string]$Market = "US",

    [string]$Currency = ""
)

$ErrorActionPreference = "Stop"

$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$SkillRoot = Split-Path -Parent $ScriptDir
$ResourcesDir = Join-Path $SkillRoot "resources"

$TickerClean = ( $Ticker.Trim().ToUpper() -replace '[^A-Z0-9\.-]' , '' )
$YearMonth = Get-Date -Format "yyyy-MM"
$FechaHoy = Get-Date -Format "yyyy-MM-dd"

if( [string]::IsNullOrWhiteSpace( $Currency ) )
{
    $Currency = if( $Market -eq "EU" ){ "EUR" } else { "USD" }
}

$AnalysisDir = Join-Path $BaseDir ( "${TickerClean}_${YearMonth}" )

Write-Host "==========================================================" -ForegroundColor Cyan
Write-Host " INICIALIZACION DE ANALISIS — EQUITY RESEARCH OPENSPEC" -ForegroundColor Cyan
Write-Host " Empresa : $CompanyName ($TickerClean)" -ForegroundColor White
Write-Host " Carpeta : $AnalysisDir" -ForegroundColor White
Write-Host "==========================================================" -ForegroundColor Cyan

# Crear arbol de directorios
$SubDirs = @(
    $AnalysisDir,
    ( Join-Path $AnalysisDir "00_Inputs" ),
    ( Join-Path $AnalysisDir "00_Inputs\indexed" ),
    ( Join-Path $AnalysisDir "00_Inputs\extractos" ),
    ( Join-Path $AnalysisDir "Borradores" ),
    ( Join-Path $AnalysisDir "Charts" )
)

foreach( $lDir in $SubDirs )
{
    if( -not ( Test-Path $lDir ) )
    {
        New-Item -ItemType Directory -Path $lDir -Force | Out-Null
    }
}

# Copiar e inicializar plantillas base
$Plantillas = @{
    "template-humans.md"         = "Humans.md"
    "template-master-backlog.md" = "00_Backlog_Maestro.md"
    "template-fact-sheet.md"     = "01_Fact_Sheet_Financiero.md"
    "template-final-report.md"   = "03_Sintesis_Y_Veredicto.md"
}

foreach( $lSrcName in $Plantillas.Keys )
{
    $lSrcPath = Join-Path $ResourcesDir $lSrcName
    $lDstPath = Join-Path $AnalysisDir $Plantillas[$lSrcName]

    if( Test-Path $lDstPath )
    {
        Write-Host "[SKIP] Ya existe: $($Plantillas[$lSrcName])" -ForegroundColor Yellow
        continue
    }

    $lContenido = Get-Content -Path $lSrcPath -Raw -Encoding UTF8
    $lContenido = $lContenido.Replace( "{{COMPANY_NAME}}" , $CompanyName )
    $lContenido = $lContenido.Replace( "{{TICKER}}" , $TickerClean )
    $lContenido = $lContenido.Replace( "{{FECHA}}" , $FechaHoy )
    $lContenido = $lContenido.Replace( "{{YYYY_MM}}" , $YearMonth )
    $lContenido = $lContenido.Replace( "{{MARKET}}" , $Market )
    $lContenido = $lContenido.Replace( "{{CURRENCY}}" , $Currency )

    [System.IO.File]::WriteAllText( $lDstPath , $lContenido , ( New-Object System.Text.UTF8Encoding( $false ) ) )
    Write-Host "[OK] Creado: $($Plantillas[$lSrcName])" -ForegroundColor Green
}

Write-Host "`n[LISTO] Carpeta de analisis inicializada en: $AnalysisDir" -ForegroundColor Green
exit 0
