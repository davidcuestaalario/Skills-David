param
(
    [Parameter( Mandatory = $true )]
    [string]$BacklogPath,

    [Parameter( Mandatory = $false )]
    [switch]$AsJson
)

# --------------------------------------- #
# -- Resolución de Rutas               -- #
# --------------------------------------- #

$ErrorActionPreference = "Stop"

if( Test-Path $BacklogPath -PathType Container )
{
    $PlanDir = $BacklogPath
    $BacklogPath = Join-Path $BacklogPath "00_Backlog_Maestro.md"
}
else
{
    $PlanDir = Split-Path -Parent $BacklogPath
}

if( -not ( Test-Path $BacklogPath ) )
{
    Write-Host "[ERROR] No se encontró el archivo de backlog en: $BacklogPath" -ForegroundColor Red
    exit 1
}

# -------------------------------------------------------- #
# -- 1. Indexar Rangos de Líneas (StartLine/EndLine)    -- #
# -------------------------------------------------------- #

$IndiceLineasTareas = @{}
$FicherosFase = Get-ChildItem -Path $PlanDir -Filter "Fase_*.md" -File -ErrorAction SilentlyContinue

foreach( $lFase in $FicherosFase )
{
    $lLineasFase = [System.IO.File]::ReadAllLines( $lFase.FullName , [System.Text.Encoding]::UTF8 )
    $lInicios = New-Object System.Collections.Generic.List[PSCustomObject]

    for( $idx = 0; $idx -lt $lLineasFase.Count; $idx++ )
    {
        $lLin = $lLineasFase[$idx]
        if( $lLin -match '^##\s+Tarea\s+([A-Za-z0-9]+\.[A-Za-z0-9]+)\b(.*)$' )
        {
            $lCod = $Matches[1]
            $lRestoCabecera = $Matches[2]
            $lTier = "LOGICA"
            if( $lRestoCabecera -match '(?i)\[TIER:\s*MEC[ÁA]NICA\]' ){ $lTier = "MECANICA"; }

            $lInicios.Add( [PSCustomObject]@{
                Id        = $lCod
                StartLine = $idx + 1
                Tier      = $lTier
            } )
        }
    }

    for( $k = 0; $k -lt $lInicios.Count; $k++ )
    {
        $lActual = $lInicios[$k]
        $lEndLine = $lLineasFase.Count
        if( $k -lt ( $lInicios.Count - 1 ) )
        {
            $lEndLine = $lInicios[$k + 1].StartLine - 1
            while( $lEndLine -gt $lActual.StartLine -and ( $lLineasFase[$lEndLine - 1].Trim() -eq "" -or $lLineasFase[$lEndLine - 1].Trim() -eq "---" ) )
            {
                $lEndLine--
            }
        }

        $IndiceLineasTareas[$lActual.Id] = [PSCustomObject]@{
            PhaseFile = $lFase.Name
            PhasePath = $lFase.FullName
            StartLine = $lActual.StartLine
            EndLine   = $lEndLine
            Tier      = $lActual.Tier
        }
    }
}

# --------------------------------------- #
# -- 2. Análisis de Progreso y Lotes   -- #
# --------------------------------------- #

$Lineas = [System.IO.File]::ReadAllLines( $BacklogPath , [System.Text.Encoding]::UTF8 )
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
                $lTaskId = ""
                if( $lTextoTarea -match 'Tarea\s+([A-Za-z0-9]+\.[A-Za-z0-9]+)\b' )
                {
                    $lTaskId = $Matches[1]
                }

                $lUbicacion = $null
                if( $lTaskId -ne "" -and $IndiceLineasTareas.ContainsKey( $lTaskId ) )
                {
                    $lUbicacion = $IndiceLineasTareas[$lTaskId]
                }

                $lTierDetectado = "LOGICA"
                if( $lTextoTarea -match '(?i)\[TIER:\s*MEC[ÁA]NICA\]' )
                {
                    $lTierDetectado = "MECANICA"
                }
                elseif( $null -ne $lUbicacion )
                {
                    $lTierDetectado = $lUbicacion.Tier
                }

                $TareaEnCurso = [PSCustomObject]@{
                    TaskId    = $lTaskId
                    Titulo    = $lTextoTarea
                    Tier      = $lTierDetectado
                    PhaseFile = if( $null -ne $lUbicacion ){ $lUbicacion.PhaseFile } else { "" }
                    StartLine = if( $null -ne $lUbicacion ){ $lUbicacion.StartLine } else { 0 }
                    EndLine   = if( $null -ne $lUbicacion ){ $lUbicacion.EndLine } else { 0 }
                    Detalles  = New-Object System.Collections.Generic.List[string]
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
# -- 3. Salida JSON o Consola          -- #
# --------------------------------------- #

$Porcentaje = 0
if( $TotalTareas -gt 0 )
{
    $Porcentaje = [math]::Round( ( $Completadas / $TotalTareas ) * 100 , 1 )
}

if( $AsJson )
{
    $lPayload = [PSCustomObject]@{
        completed       = $Completadas
        total           = $TotalTareas
        progressPct     = $Porcentaje
        allDone         = ( -not $LoteObjetivoEncontrado )
        activeBlock     = $BloqueObjetivo
        activeBatch     = $LoteObjetivo
        tasks           = $TareasDelLote
    }
    $lPayload | ConvertTo-Json -Depth 5
    exit 0
}

Write-Host "==========================================================" -ForegroundColor Cyan
Write-Host " ESTADO DEL BACKLOG OPENSPEC v2.0 (EJECUCIÓN POR LOTES)" -ForegroundColor Cyan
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
    if( $lItem.PhaseFile -ne "" )
    {
        Write-Host "      - Lectura Quirúrgica: $($lItem.PhaseFile) (StartLine: $($lItem.StartLine), EndLine: $($lItem.EndLine)) | Tier: $($lItem.Tier)" -ForegroundColor Magenta
    }
    foreach( $lDet in $lItem.Detalles )
    {
        Write-Host "      - $lDet" -ForegroundColor Gray
    }
    $Indice++
}

exit 0
