param
(
    [Parameter( Mandatory = $true )]
    [string]$BacklogPath,

    [Parameter( Mandatory = $false )]
    [string[]]$Tasks = @(),

    [Parameter( Mandatory = $false )]
    [switch]$CompleteCurrentBatch
)

# --------------------------------------- #
# -- Resolución de Ruta y Codificación -- #
# --------------------------------------- #

$ErrorActionPreference = "Stop"
$Utf8NoBom = New-Object System.Text.UTF8Encoding( $false )

if( Test-Path $BacklogPath -PathType Container )
{
    $BacklogPath = Join-Path $BacklogPath "00_Backlog_Maestro.md"
}

if( -not ( Test-Path $BacklogPath ) )
{
    Write-Host "[ERROR] No se encontró el archivo de backlog en: $BacklogPath" -ForegroundColor Red
    exit 1
}

# Normalizar lista de IDs si se pasaron separados por comas (ej. "2.9,2.10,3.1")
$IdsObjetivo = New-Object System.Collections.Generic.HashSet[string]
foreach( $lEntrada in $Tasks )
{
    foreach( $lToken in ( $lEntrada -split ',' ) )
    {
        $lLimpio = ( $lToken.Trim() -replace '^(?i)Tarea\s+' , '' ).Trim()
        if( $lLimpio -ne "" ){ [void]$IdsObjetivo.Add( $lLimpio ); }
    }
}

if( $IdsObjetivo.Count -eq 0 -and -not $CompleteCurrentBatch )
{
    Write-Host "[ERROR] Debes indicar -Tasks '1.1,1.2' o activar el switch -CompleteCurrentBatch." -ForegroundColor Red
    exit 1
}

# --------------------------------------- #
# -- Lectura y Detección de Lote Activo -- #
# --------------------------------------- #

$Lineas = [System.IO.File]::ReadAllLines( $BacklogPath , [System.Text.Encoding]::UTF8 )

if( $CompleteCurrentBatch )
{
    $lBloqueActual = ""
    $lLoteActual = ""
    $lEncontrado = $false
    $lBloqueObj = ""
    $lLoteObj = ""

    foreach( $lLin in $Lineas )
    {
        if( $lLin -match '^###\s+(.+)$' ){ $lBloqueActual = $Matches[1].Trim(); continue; }
        if( $lLin -match '^####\s+(.+)$' ){ $lLoteActual = $Matches[1].Trim(); continue; }

        if( $lLin -match '^\s*-\s*\[\s\]\s*\*\*Tarea\s+([A-Za-z0-9]+\.[A-Za-z0-9]+)\b' )
        {
            $lIdDetectado = $Matches[1]
            if( -not $lEncontrado )
            {
                $lEncontrado = $true
                $lBloqueObj = $lBloqueActual
                $lLoteObj = $lLoteActual
            }

            if( $lBloqueActual -eq $lBloqueObj -and $lLoteActual -eq $lLoteObj -and $IdsObjetivo.Count -lt 4 )
            {
                [void]$IdsObjetivo.Add( $lIdDetectado )
            }
        }
    }
}

# --------------------------------------- #
# -- Actualización Atómica de [ ]->[x] -- #
# --------------------------------------- #

$MarcadasAhora = New-Object System.Collections.Generic.List[string]
$TotalTareas = 0
$TotalCompletadas = 0

for( $i = 0; $i -lt $Lineas.Count; $i++ )
{
    $lLin = $Lineas[$i]
    if( $lLin -match '^(\s*-\s*\[)([ xX])(\]\s*\*\*Tarea\s+([A-Za-z0-9]+\.[A-Za-z0-9]+)\b.*)$' )
    {
        $lPrefijo = $Matches[1]
        $lEstado = $Matches[2]
        $lSufijo = $Matches[3]
        $lCod = $Matches[4]
        $TotalTareas++

        if( $IdsObjetivo.Contains( $lCod ) -and $lEstado -eq ' ' )
        {
            $Lineas[$i] = "${lPrefijo}x${lSufijo}"
            $MarcadasAhora.Add( "Tarea $lCod" )
            $TotalCompletadas++
        }
        elseif( $lEstado -match '[xX]' )
        {
            $TotalCompletadas++
        }
    }
}

[System.IO.File]::WriteAllLines( $BacklogPath , $Lineas , $Utf8NoBom )

$Porcentaje = 0
if( $TotalTareas -gt 0 )
{
    $Porcentaje = [math]::Round( ( $TotalCompletadas / $TotalTareas ) * 100 , 1 )
}

Write-Host "[OK] Tareas marcadas como completadas [x] ($($MarcadasAhora.Count)): $( $MarcadasAhora -join ', ' )" -ForegroundColor Green
Write-Host "[PROGRESO] $TotalCompletadas / $TotalTareas tareas completadas ($Porcentaje%)" -ForegroundColor Cyan
exit 0
