param
(
    [Parameter( Mandatory = $true )]
    [string]$PlanDir
)

# ------------------------------- #
# -- Configuración y Variables -- #
# ------------------------------- #

$ErrorActionPreference = "Stop"
$Errores = New-Object System.Collections.Generic.List[string]
$Advertencias = New-Object System.Collections.Generic.List[string]

Write-Host "==========================================================" -ForegroundColor Cyan
Write-Host " AUDITORÍA DETERMINISTA DE PLAN OPENSPEC" -ForegroundColor Cyan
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

$FicherosFase = Get-ChildItem -Path $PlanDir -Filter "Fase_*.md" -File
if( $FicherosFase.Count -eq 0 )
{
    $Errores.Add( "No se encontró ningún fichero de especificación de fase (Fase_X_Nombre.md)." )
}

# ---------------------------------------------------- #
# -- 2. Prohibición de Código Fuente en Documentos  -- #
# ---------------------------------------------------- #

$TodosLosMd = Get-ChildItem -Path $PlanDir -Filter "*.md" -File
$PatronCodigoProhibido = '(?im)^```\s*(java|javascript|js|jsx|ts|tsx|css|html|sql|python|csharp|c\+\+|go|rust)\b'

foreach( $lDoc in $TodosLosMd )
{
    $lContenido = Get-Content -Path $lDoc.FullName -Raw -Encoding UTF8

    if( $lContenido -match '\{\{NOMBRE_DEL_PLAN\}\}|\{\{NUMERO_FASE\}\}' )
    {
        $Errores.Add( "[$($lDoc.Name)] Contiene marcadores de plantilla sin rellenar ({{...}})." )
    }

    if( $lContenido -match $PatronCodigoProhibido )
    {
        $lLenguajeDetectado = $Matches[1]
        $Errores.Add( "[$($lDoc.Name)] VIOLACION LEY 1: Se detecto un bloque de codigo fuente prohibido ($lLenguajeDetectado). El Planificador no puede escribir codigo fuente." )
    }
}

# ---------------------------------------------------- #
# -- 3. Auditoria de Tareas Atomicas en Fases       -- #
# ---------------------------------------------------- #

$TotalTareasFases = 0

foreach( $lFase in $FicherosFase )
{
    $lTextoFase = Get-Content -Path $lFase.FullName -Raw -Encoding UTF8
    $lBloquesTarea = [regex]::Split( $lTextoFase , '(?m)^##\s+Tarea\s+' )

    if( $lBloquesTarea.Count -le 1 )
    {
        $Errores.Add( "[$($lFase.Name)] No contiene ninguna seccion con formato '## Tarea X.Y'." )
        continue
    }

    for( $i = 1; $i -lt $lBloquesTarea.Count; $i++ )
    {
        $TotalTareasFases++
        $lBloque = $lBloquesTarea[$i]
        $lPrimeraLinea = ( $lBloque -split "`r?`n" )[0].Trim()
        $lIdTarea = "Tarea $lPrimeraLinea"

        # -- Validar los 5 campos obligatorios (compatible con UTF-8/ANSI) -- #
        if( $lBloque -notmatch '(?i)Cu.+ndo' ){ $Errores.Add( "[$($lFase.Name) -> $lIdTarea] Falta el campo obligatorio 'Cuando (Orden y Dependencias)'." ); }
        if( $lBloque -notmatch '(?i)Ficheros en .+mbito' ){ $Errores.Add( "[$($lFase.Name) -> $lIdTarea] Falta el campo obligatorio 'Ficheros en Ambito (Scope Lock)'." ); }
        if( $lBloque -notmatch '(?i)Qu.+\s*\(' ){ $Errores.Add( "[$($lFase.Name) -> $lIdTarea] Falta el campo obligatorio 'Que (Objetivo Funcional)'." ); }
        if( $lBloque -notmatch '(?i)C.+mo\s*\(' ){ $Errores.Add( "[$($lFase.Name) -> $lIdTarea] Falta el campo obligatorio 'Como (Especificacion Tecnica)'." ); }
        if( $lBloque -notmatch '(?i)Verificaci.+n Determinista' ){ $Errores.Add( "[$($lFase.Name) -> $lIdTarea] Falta el campo obligatorio 'Verificacion Determinista'." ); }

        # -- Auditar numero de ficheros y mezcla Front/Back -- #
        $lMatchesAccion = [regex]::Matches( $lBloque , '\[(CREAR|MODIFICAR|ELIMINAR)\]\s+`?([^`\r\n]+)`?' )
        $lNumFicheros = $lMatchesAccion.Count

        if( $lNumFicheros -eq 0 )
        {
            $Advertencias.Add( "[$($lFase.Name) -> $lIdTarea] No declara ficheros con etiqueta explícita [CREAR], [MODIFICAR] o [ELIMINAR]." )
        }
        elseif( $lNumFicheros -gt 2 )
        {
            $Advertencias.Add( "[$($lFase.Name) -> $lIdTarea] Declara $lNumFicheros ficheros en ámbito (el límite orientativo es <= 2 ficheros). Verifica que sea estrictamente necesario." )
        }

        $lTocaBack = $false
        $lTocaFront = $false
        $lTocaProd = $false
        $lTocaTest = $false

        foreach( $lMatch in $lMatchesAccion )
        {
            $lRutaFichero = $lMatch.Groups[2].Value.Trim()
            if( $lRutaFichero -match '(?i)(backend|src/main/java|src/test/java|\.java$)' ){ $lTocaBack = $true; }
            if( $lRutaFichero -match '(?i)(frontend|src/componentes|\.jsx$|\.css$)' ){ $lTocaFront = $true; }
            if( $lRutaFichero -match '(?i)(src/test/|Test\.java$|\.test\.js$|\.spec\.js$)' ){ $lTocaTest = $true; }
            elseif( $lRutaFichero -match '(?i)(src/main/|\.java$|\.jsx$|\.js$)' ){ $lTocaProd = $true; }
        }

        if( $lTocaBack -and $lTocaFront )
        {
            $Errores.Add( "[$($lFase.Name) -> $lIdTarea] VIOLACIÓN DE ATOMICIDAD: Mezcla ficheros de Backend y Frontend en la misma tarea." )
        }

        if( $lTocaProd -and $lTocaTest )
        {
            $Errores.Add( "[$($lFase.Name) -> $lIdTarea] VIOLACIÓN DE ATOMICIDAD: Mezcla ficheros de Producción y Tests Unitarios en la misma tarea. Los tests deben ir en una tarea independiente." )
        }
    }
}

# ---------------------------------------------------- #
# -- 4. Verificación del Backlog Maestro            -- #
# ---------------------------------------------------- #

$RutaBacklog = Join-Path $PlanDir "00_Backlog_Maestro.md"
if( Test-Path $RutaBacklog )
{
    $lTextoBacklog = Get-Content -Path $RutaBacklog -Raw -Encoding UTF8
    $lCheckboxes = [regex]::Matches( $lTextoBacklog , '(?m)^\s*-\s*\[[ xX]\]\s*\*\*Tarea\s+' )
    if( $lCheckboxes.Count -eq 0 )
    {
        $Errores.Add( "[00_Backlog_Maestro.md] No contiene tareas en formato checklist '- [ ] **Tarea X.Y ...**'." )
    }
    elseif( $TotalTareasFases -gt 0 -and $lCheckboxes.Count -ne $TotalTareasFases )
    {
        $Advertencias.Add( "Desfase de conteo: 00_Backlog_Maestro.md lista $($lCheckboxes.Count) tareas, mientras que los ficheros Fase_*.md definen $TotalTareasFases tareas." )
    }
}

# ---------------------------------------------------- #
# -- 5. Reporte Final                               -- #
# ---------------------------------------------------- #

Write-Host "`nTareas atómicas analizadas en fases: $TotalTareasFases" -ForegroundColor White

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
    Write-Host "`n--- ERRORES DE VALIDACIÓN ($($Errores.Count)) ---" -ForegroundColor Red
    foreach( $lErr in $Errores )
    {
        Write-Host " [X] $lErr" -ForegroundColor Red
    }
    Write-Host "`n[FALLO] Corrige los errores antes de presentar el plan al Humano Decisor." -ForegroundColor Red
    exit 1
}

Write-Host "`n[OK] El plan cumple todas las leyes de validación OpenSpec. Listo para presentar Humans.md al Humano." -ForegroundColor Green
exit 0
