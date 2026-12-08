param
(
    [Parameter( Mandatory = $true )]
    [string]$BacklogPath
)

# --------------------------------------- #
# -- Resolución de Ruta del Backlog    -- #
# --------------------------------------- #

$ErrorActionPreference = "Stop"

if( Test-Path $BacklogPath -PathType Container )
{
    $BacklogPath = Join-Path $BacklogPath "00_Backlog_Maestro.md"
}

if( -not ( Test-Path $BacklogPath ) )
{
    Write-Host "[ERROR] No se encontró el archivo de backlog en: $BacklogPath" -ForegroundColor Red
    exit 1
}

# --------------------------------------- #
# -- Análisis de Progreso y Lotes      -- #
# --------------------------------------- #

$Lineas = Get-Content -Path $BacklogPath -Encoding UTF8
$TotalTareas = 0
$Completadas = 0

$BloqueActual = "General"
$LoteActual = "Sin Lote Explícito"

$LoteObjetivoEncontrado = $false
$BloqueObjetivo = ""
$LoteObjetivo = ""
$TareasDelLote = New-Object System.Collections.Generic.List[PSCustomObject]
$TareaEnCurso = $null

for( $i = 0; $i -lt $Lineas.Count; $i++ )
{
    $lLinea = $Lineas[$i]

    if( $lLinea -match '^###\s+(.+)$' )
    {
        if( $LoteObjetivoEncontrado ){ $TareaEnCurso = $null; }
        $BloqueActual = $Matches[1].Trim()
        continue
    }

    if( $lLinea -match '^####\s+(.+)$' )
    {
        if( $LoteObjetivoEncontrado ){ $TareaEnCurso = $null; }
        $LoteActual = $Matches[1].Trim()
        continue
    }

    if( $lLinea -match '^\s*-\s*\[([ xX])\]\s*(.+)$' )
    {
        $lMarca = $Matches[1]
        $lTextoTarea = $Matches[2].Trim()
        $TotalTareas++

        if( $lMarca -match '[xX]' )
        {
            $Completadas++
            $TareaEnCurso = $null
        }
        else
        {
            if( -not $LoteObjetivoEncontrado )
            {
                $LoteObjetivoEncontrado = $true
                $BloqueObjetivo = $BloqueActual
                $LoteObjetivo = $LoteActual
            }

            if( $BloqueActual -eq $BloqueObjetivo -and $LoteActual -eq $LoteObjetivo -and $TareasDelLote.Count -lt 4 )
            {
                $TareaEnCurso = [PSCustomObject]@{
                    Titulo   = $lTextoTarea
                    Detalles = New-Object System.Collections.Generic.List[string]
                }
                $TareasDelLote.Add( $TareaEnCurso )
            }
            else
            {
                $TareaEnCurso = $null
            }
        }
        continue
    }

    if( $null -ne $TareaEnCurso )
    {
        if( $lLinea -match '^\s+-\s+(.+)$' )
        {
            $TareaEnCurso.Detalles.Add( $Matches[1].Trim() )
        }
        elseif( $lLinea.Trim() -eq "" -or $lLinea -match '^---' )
        {
            $TareaEnCurso = $null
        }
    }
}

# --------------------------------------- #
# -- Salida Formateada                 -- #
# --------------------------------------- #

$Porcentaje = 0
if( $TotalTareas -gt 0 )
{
    $Porcentaje = [math]::Round( ( $Completadas / $TotalTareas ) * 100 , 1 )
}

Write-Host "==========================================================" -ForegroundColor Cyan
Write-Host " ESTADO DEL BACKLOG OPENSPEC (EJECUCIÓN POR LOTES)" -ForegroundColor Cyan
Write-Host " Progreso: $Completadas / $TotalTareas tareas completadas ($Porcentaje%)" -ForegroundColor White
Write-Host "==========================================================" -ForegroundColor Cyan

if( -not $LoteObjetivoEncontrado )
{
    Write-Host "[COMPLETADO] ¡Todas las tareas del backlog están marcadas con [x]!" -ForegroundColor Green
    exit 0
}

Write-Host "`n>>> SIGUIENTE LOTE PARALELO LISTO PARA LANZAR ($($TareasDelLote.Count) tareas simultáneas):" -ForegroundColor Yellow
Write-Host "Bloque  : $BloqueObjetivo" -ForegroundColor White
Write-Host "Lote    : $LoteObjetivo`n" -ForegroundColor Cyan

$Indice = 1
foreach( $lItem in $TareasDelLote )
{
    Write-Host "  [$Indice] $($lItem.Titulo)" -ForegroundColor Green
    foreach( $lDet in $lItem.Detalles )
    {
        Write-Host "      - $lDet" -ForegroundColor Gray
    }
    $Indice++
}

exit 0
