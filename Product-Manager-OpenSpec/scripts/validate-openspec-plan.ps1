param
(
    [Parameter( Mandatory = $true )]
    [string]$PlanDir
)

# ------------------------------- #
# -- Configuración y Utilidades -- #
# ------------------------------- #

$ErrorActionPreference = "Stop"
$Errores = New-Object System.Collections.Generic.List[string]
$Advertencias = New-Object System.Collections.Generic.List[string]

function Normalize-OpenSpecFilePath
(
    [string]$pRawPath
)
{
    $lClean = $pRawPath.Trim().Trim( '`' ).Trim()
    $lClean = $lClean -replace '\\' , '/'
    $lClean = $lClean -replace '^\./' , ''
    return $lClean.ToLowerInvariant()
}

function Test-IsTestFile
(
    [string]$pNormPath
)
{
    if( $pNormPath -match '(^|/)(src/test|test|tests|__tests__|spec|cypress|e2e)/' ){ return $true; }
    if( $pNormPath -match '(test|tests|it)\.(java|kt|cs|groovy|scala)$' ){ return $true; }
    if( $pNormPath -match '(_test\.go|_test\.py|_test\.rs)$' ){ return $true; }
    if( $pNormPath -match '(^|/)test_[^/]+\.py$' ){ return $true; }
    if( $pNormPath -match '\.(test|spec)\.(js|jsx|ts|tsx|mjs|cjs|vue)$' ){ return $true; }
    return $false
}

function Test-IsFrontFile
(
    [string]$pNormPath
)
{
    if( $pNormPath -match '\.(md|json|csv|txt|yml|yaml)$' ){ return $false; }
    if( $pNormPath -match '(^|/)(frontend[^/]*|client|web|ui|src/componentes|src/components|src/views|src/pages)/' ){ return $true; }
    if( $pNormPath -match '\.(jsx|tsx|vue|svelte|css|scss|sass|less)$' ){ return $true; }
    return $false
}

function Test-IsBackFile
(
    [string]$pNormPath
)
{
    if( $pNormPath -match '\.(md|json|csv|txt|yml|yaml)$' ){ return $false; }
    if( $pNormPath -match '(^|/)(backend[^/]*|server|api|src/main/java|src/test/java)/' ){ return $true; }
    if( $pNormPath -match '\.(java|kt|cs|go|rs|py|rb|php|sql)$' ){ return $true; }
    return $false
}

function Test-IsCodeFile
(
    [string]$pNormPath
)
{
    return ( $pNormPath -match '\.(java|kt|cs|go|rs|py|rb|php|sql|js|jsx|ts|tsx|mjs|cjs|vue|svelte|css|scss|sass|less)$' )
}

Write-Host "==========================================================" -ForegroundColor Cyan
Write-Host " AUDITORÍA DETERMINISTA DE PLAN OPENSPEC v2.0" -ForegroundColor Cyan
Write-Host " Directorio: $PlanDir" -ForegroundColor Cyan
Write-Host "==========================================================" -ForegroundColor Cyan

if( -not ( Test-Path $PlanDir ) )
{
    Write-Host "[ERROR FATAL] No existe el directorio del plan: $PlanDir" -ForegroundColor Red
    exit 1
}

# -------------------------------------------- #
# -- 1. Verificación de Ficheros Base       -- #
# -------------------------------------------- #

$FicherosObligatorios = @( "Humans.md" , "00_Backlog_Maestro.md" , "01_Contratos_Globales.md" )

foreach( $lFichero in $FicherosObligatorios )
{
    $lRuta = Join-Path $PlanDir $lFichero
    if( -not ( Test-Path $lRuta ) ){ $Errores.Add( "Falta el fichero obligatorio: $lFichero" ); }
}

$FicherosFase = Get-ChildItem -Path $PlanDir -Filter "Fase_*.md" -File | Sort-Object Name
if( $FicherosFase.Count -eq 0 )
{
    $Errores.Add( "No se encontró ningún fichero de especificación de fase (Fase_X_Nombre.md)." )
}

# ---------------------------------------------------- #
# -- 2. Prohibición de Código Fuente en el Plan     -- #
# ---------------------------------------------------- #

$TodosLosMd = Get-ChildItem -Path $PlanDir -Filter "*.md" -File
$PatronCodigoProhibido = '(?im)^```\s*(java|kotlin|javascript|js|jsx|typescript|ts|tsx|css|scss|sass|less|html|vue|svelte|sql|python|py|csharp|cs|c|cpp|c\+\+|go|rust|rs|php|ruby|rb|swift)\b'

foreach( $lDoc in $TodosLosMd )
{
    # El informe post-ejecución 99_Informe_* no es parte de la planificación previa
    if( $lDoc.Name -match '^99_Informe_' ){ continue; }

    $lContenido = [System.IO.File]::ReadAllText( $lDoc.FullName , [System.Text.Encoding]::UTF8 )

    if( $lContenido -match '\{\{NOMBRE_DEL_PLAN\}\}|\{\{NUMERO_FASE\}\}|\{\{NOMBRE_FASE\}\}|\{\{CAPA\}\}' )
    {
        $Errores.Add( "[$($lDoc.Name)] Contiene marcadores de plantilla sin rellenar ({{...}})." )
    }

    if( $lContenido -match $PatronCodigoProhibido )
    {
        $lLenguajeDetectado = $Matches[1]
        $Errores.Add( "[$($lDoc.Name)] VIOLACIÓN LEY 1: Se detectó un bloque de código fuente prohibido ($lLenguajeDetectado). El Planificador no puede escribir código fuente." )
    }
}

# ---------------------------------------------------- #
# -- 3. Auditoría e Indexado de Tareas en Fases     -- #
# ---------------------------------------------------- #

$MapaTareasFases = @{}
$TotalTareasFases = 0

foreach( $lFase in $FicherosFase )
{
    $lTextoFase = [System.IO.File]::ReadAllText( $lFase.FullName , [System.Text.Encoding]::UTF8 )
    $lBloquesTarea = [regex]::Split( $lTextoFase , '(?m)^##\s+Tarea\s+' )

    if( $lBloquesTarea.Count -le 1 )
    {
        $Errores.Add( "[$($lFase.Name)] No contiene ninguna sección con formato '## Tarea X.Y'." )
        continue
    }

    for( $i = 1; $i -lt $lBloquesTarea.Count; $i++ )
    {
        $TotalTareasFases++
        $lBloque = $lBloquesTarea[$i]
        $lPrimeraLinea = ( $lBloque -split "`r?`n" )[0].Trim()
        $lIdCompleto = "Tarea $lPrimeraLinea"

        $lCodigoTarea = $null
        if( $lPrimeraLinea -match '^([A-Za-z0-9]+\.[A-Za-z0-9]+)\b' )
        {
            $lCodigoTarea = $Matches[1]
        }
        else
        {
            $Errores.Add( "[$($lFase.Name) -> $lIdCompleto] El identificador de tarea no cumple el patrón 'X.Y' (ej. Tarea 1.1)." )
        }

        # -- Validar los 5 campos obligatorios -- #
        if( $lBloque -notmatch '(?i)Cu[áa]ndo' ){ $Errores.Add( "[$($lFase.Name) -> $lIdCompleto] Falta el campo obligatorio 'Cuándo (Lote y Dependencias)'." ); }
        if( $lBloque -notmatch '(?i)Ficheros en [ÁA]mbito' ){ $Errores.Add( "[$($lFase.Name) -> $lIdCompleto] Falta el campo obligatorio 'Ficheros en Ámbito (Scope Lock)'." ); }
        if( $lBloque -notmatch '(?i)Qu[ée]\s*\(' ){ $Errores.Add( "[$($lFase.Name) -> $lIdCompleto] Falta el campo obligatorio 'Qué (Objetivo Funcional)'." ); }
        if( $lBloque -notmatch '(?i)C[óo]mo\s*\(' ){ $Errores.Add( "[$($lFase.Name) -> $lIdCompleto] Falta el campo obligatorio 'Cómo (Especificación Técnica)'." ); }
        if( $lBloque -notmatch '(?i)Verificaci[óo]n Determinista' ){ $Errores.Add( "[$($lFase.Name) -> $lIdCompleto] Falta el campo obligatorio 'Verificación Determinista'." ); }

        # -- Extraer ficheros en ámbito de escritura -- #
        $lMatchesAccion = [regex]::Matches( $lBloque , '\[(CREAR|MODIFICAR|ELIMINAR)\]\s+`?([^`\r\n\*]+)`?' )
        $lListaFicherosTarea = New-Object System.Collections.Generic.List[string]

        foreach( $lM in $lMatchesAccion )
        {
            $lRutaBruta = $lM.Groups[2].Value.Trim()
            if( $lRutaBruta -match '^<' ){ continue; }
            $lNorm = Normalize-OpenSpecFilePath -pRawPath $lRutaBruta
            if( $lNorm -ne "" -and -not $lListaFicherosTarea.Contains( $lNorm ) )
            {
                $lListaFicherosTarea.Add( $lNorm )
            }
        }

        if( $lMatchesAccion.Count -eq 0 )
        {
            $Advertencias.Add( "[$($lFase.Name) -> $lIdCompleto] No declara ficheros con etiqueta explícita [CREAR], [MODIFICAR] o [ELIMINAR]." )
        }
        elseif( $lListaFicherosTarea.Count -gt 2 )
        {
            $Advertencias.Add( "[$($lFase.Name) -> $lIdCompleto] Declara $($lListaFicherosTarea.Count) ficheros en ámbito (el límite orientativo es <= 2 ficheros)." )
        }

        # -- Auditar mezcla Front/Back y Producción/Test multi-lenguaje -- #
        $lTocaBack = $false
        $lTocaFront = $false
        $lTocaProd = $false
        $lTocaTest = $false

        foreach( $lFich in $lListaFicherosTarea )
        {
            if( Test-IsBackFile -pNormPath $lFich ){ $lTocaBack = $true; }
            if( Test-IsFrontFile -pNormPath $lFich ){ $lTocaFront = $true; }

            if( Test-IsCodeFile -pNormPath $lFich )
            {
                if( Test-IsTestFile -pNormPath $lFich ){ $lTocaTest = $true; }
                else{ $lTocaProd = $true; }
            }
        }

        if( $lTocaBack -and $lTocaFront )
        {
            $Errores.Add( "[$($lFase.Name) -> $lIdCompleto] VIOLACIÓN DE ATOMICIDAD: Mezcla ficheros de Backend y Frontend en la misma tarea." )
        }

        if( $lTocaProd -and $lTocaTest )
        {
            $Errores.Add( "[$($lFase.Name) -> $lIdCompleto] VIOLACIÓN DE ATOMICIDAD: Mezcla ficheros de Producción y Tests Unitarios en la misma tarea." )
        }

        if( $null -ne $lCodigoTarea )
        {
            if( $MapaTareasFases.ContainsKey( $lCodigoTarea ) )
            {
                $Errores.Add( "ID de tarea duplicado en ficheros de fase: 'Tarea $lCodigoTarea' aparece en '$($MapaTareasFases[$lCodigoTarea].Fase)' y en '$($lFase.Name)'." )
            }
            else
            {
                $MapaTareasFases[$lCodigoTarea] = [PSCustomObject]@{
                    Id       = $lCodigoTarea
                    Fase     = $lFase.Name
                    Titulo   = $lIdCompleto
                    Ficheros = $lListaFicherosTarea
                    EsTest   = $lTocaTest
                    EsProd   = $lTocaProd
                }
            }
        }
    }
}

# ------------------------------------------------------------------ #
# -- 4. Auditoría de 00_Backlog_Maestro.md y Lotes Paralelos      -- #
# ------------------------------------------------------------------ #

$RutaBacklog = Join-Path $PlanDir "00_Backlog_Maestro.md"
if( Test-Path $RutaBacklog )
{
    $lLineasBacklog = [System.IO.File]::ReadAllLines( $RutaBacklog , [System.Text.Encoding]::UTF8 )
    $lTareasEnBacklog = @{}
    $lLotesMap = [ordered]@{}
    $lBloqueActual = "Sin Bloque"
    $lLoteActual = "Sin Lote"
    $lOrdenLote = 0

    foreach( $lLinea in $lLineasBacklog )
    {
        if( $lLinea -match '^###\s+(.+)$' )
        {
            $lBloqueActual = $Matches[1].Trim()
            continue
        }

        if( $lLinea -match '^####\s+(.+)$' )
        {
            $lOrdenLote++
            $lLoteActual = $Matches[1].Trim()
            $lClaveLote = "${lOrdenLote}::${lLoteActual}"
            $lLotesMap[$lClaveLote] = [PSCustomObject]@{
                Nombre  = $lLoteActual
                Bloque  = $lBloqueActual
                Tareas  = New-Object System.Collections.Generic.List[PSCustomObject]
            }
            continue
        }

        if( $lLinea -match '^\s*-\s*\[([ xX])\]\s*\*\*Tarea\s+([A-Za-z0-9]+\.[A-Za-z0-9]+)\b(.*)$' )
        {
            $lEstadoCheck = $Matches[1]
            $lCod = $Matches[2]
            $lCompletada = ( $lEstadoCheck -match '[xX]' )

            if( $lTareasEnBacklog.ContainsKey( $lCod ) )
            {
                $Errores.Add( "[00_Backlog_Maestro.md] La 'Tarea $lCod' está listada más de una vez en el checklist." )
            }
            else
            {
                $lTareasEnBacklog[$lCod] = $true
            }

            if( -not $MapaTareasFases.ContainsKey( $lCod ) )
            {
                $Errores.Add( "[00_Backlog_Maestro.md] La 'Tarea $lCod' figura en el Backlog Maestro pero no existe su sección '## Tarea $lCod' en ningún fichero Fase_*.md." )
            }

            $lClaveActiva = "${lOrdenLote}::${lLoteActual}"
            if( -not $lLotesMap.Contains( $lClaveActiva ) )
            {
                $lLotesMap[$lClaveActiva] = [PSCustomObject]@{
                    Nombre  = $lLoteActual
                    Bloque  = $lBloqueActual
                    Tareas  = New-Object System.Collections.Generic.List[PSCustomObject]
                }
            }

            $lLotesMap[$lClaveActiva].Tareas.Add( [PSCustomObject]@{
                Id         = $lCod
                Completada = $lCompletada
            } )
        }
    }

    if( $lTareasEnBacklog.Count -eq 0 )
    {
        $Errores.Add( "[00_Backlog_Maestro.md] No contiene tareas en formato checklist '- [ ] **Tarea X.Y ...**'." )
    }

    # -- Verificar tareas definidas en Fases que hayan sido olvidadas en el Backlog -- #
    foreach( $lCodFase in $MapaTareasFases.Keys )
    {
        if( -not $lTareasEnBacklog.ContainsKey( $lCodFase ) )
        {
            $Errores.Add( "[00_Backlog_Maestro.md] Falta incluir la 'Tarea $lCodFase' (definida en $($MapaTareasFases[$lCodFase].Fase)) dentro del Backlog Maestro." )
        }
    }

    # -- Auditar Colisiones Intra-Lote, Tamaño de Lote y Sequential Edit Drift -- #
    $lHistorialFicherosPorLote = @{}

    foreach( $lClave in $lLotesMap.Keys )
    {
        $lInfoLote = $lLotesMap[$lClave]
        if( $lInfoLote.Tareas.Count -eq 0 ){ continue; }

        # Ignorar Lote 0 / Bloque 0 de histórico ya completado en planes reorganizados
        $lEsHistorico = ( $lInfoLote.Bloque -match '(?i)BLOQUE\s+0' -or $lInfoLote.Nombre -match '(?i)^Lote\s+0\b' )
        if( $lEsHistorico ){ continue; }

        if( $lInfoLote.Tareas.Count -gt 4 )
        {
            $Errores.Add( "[00_Backlog_Maestro.md -> $($lInfoLote.Nombre)] Contiene $($lInfoLote.Tareas.Count) tareas. El máximo permitido por Lote Paralelo es 4 tareas para evitar saturación." )
        }

        $lFicherosEnEsteLote = @{}

        foreach( $lItemTarea in $lInfoLote.Tareas )
        {
            $lCodT = $lItemTarea.Id
            if( -not $MapaTareasFases.ContainsKey( $lCodT ) ){ continue; }
            $lMeta = $MapaTareasFases[$lCodT]

            # Auditar orden de bloques (Tests colados en Bloque 1 de Producción)
            if( $lMeta.EsTest -and $lInfoLote.Bloque -match '(?i)BLOQUE\s+1\b' )
            {
                $Errores.Add( "[00_Backlog_Maestro.md -> $($lInfoLote.Nombre)] 'Tarea $lCodT' es una tarea de Tests Unitarios pero está ubicada en el BLOQUE 1 (Implementación). Muévela al BLOQUE 2." )
            }

            foreach( $lFich in $lMeta.Ficheros )
            {
                if( $lFich -match '99_informe_' ){ continue; }

                # 1. Colisión mortal dentro del mismo lote paralelo
                if( $lFicherosEnEsteLote.ContainsKey( $lFich ) )
                {
                    $lOtraTarea = $lFicherosEnEsteLote[$lFich]
                    $Errores.Add( "[COLISIÓN INTRA-LOTE en '$($lInfoLote.Nombre)'] Las tareas 'Tarea $lOtraTarea' y 'Tarea $lCodT' modifican el mismo fichero '$lFich' en paralelo. Sepáralas en lotes distintos." )
                }
                else
                {
                    $lFicherosEnEsteLote[$lFich] = $lCodT
                }

                # 2. Registro para Sequential Edit Drift entre lotes distintos
                if( -not $lHistorialFicherosPorLote.ContainsKey( $lFich ) )
                {
                    $lHistorialFicherosPorLote[$lFich] = New-Object System.Collections.Generic.List[string]
                }
                $lEtiquetaAparicion = "$($lInfoLote.Nombre) (Tarea $lCodT)"
                if( -not $lHistorialFicherosPorLote[$lFich].Contains( $lEtiquetaAparicion ) )
                {
                    $lHistorialFicherosPorLote[$lFich].Add( $lEtiquetaAparicion )
                }
            }
        }
    }

    foreach( $lFicheroMulti in $lHistorialFicherosPorLote.Keys )
    {
        if( $lHistorialFicherosPorLote[$lFicheroMulti].Count -gt 1 )
        {
            $lListaApariciones = $lHistorialFicherosPorLote[$lFicheroMulti] -join " -> "
            $Advertencias.Add( "[EDICIÓN MULTI-LOTE] '$lFicheroMulti' se modifica en varios lotes ($lListaApariciones). Asegúrate de que cada subagente lea el estado previo en disco antes de editar." )
        }
    }
}

# ---------------------------------------------------- #
# -- 5. Reporte Final                               -- #
# ---------------------------------------------------- #

Write-Host "`nTareas atómicas auditadas en fases: $TotalTareasFases" -ForegroundColor White

if( $Advertencias.Count -gt 0 )
{
    Write-Host "`n--- ADVERTENCIAS ($($Advertencias.Count)) ---" -ForegroundColor Yellow
    foreach( $lAdv in $Advertencias )
    {
        Write-Host " [!] $lAdv" -ForegroundColor Yellow
    }
}

if( $Errores.Count -gt 0 )
{
    Write-Host "`n--- ERRORES BLOQUEANTES DE VALIDACIÓN ($($Errores.Count)) ---" -ForegroundColor Red
    foreach( $lErr in $Errores )
    {
        Write-Host " [X] $lErr" -ForegroundColor Red
    }
    Write-Host "`n[FALLO] Corrige los errores antes de presentar Humans.md al Humano Decisor." -ForegroundColor Red
    exit 1
}

Write-Host "`n[OK] El plan cumple todas las leyes OpenSpec v2.0 (0 colisiones de lote, integridad 1:1). Listo para presentar Humans.md." -ForegroundColor Green
exit 0
