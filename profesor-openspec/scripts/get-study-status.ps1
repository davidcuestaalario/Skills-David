param
(
    [Parameter( Mandatory = $true )]
    [string]$CourseDir
)

$ErrorActionPreference = "Stop"
$PlanPath = Join-Path $CourseDir "00_Plan_De_Estudios_Y_Progreso.md"

if( -not ( Test-Path $PlanPath ) )
{
    Write-Host "[ERROR] No se encuentra 00_Plan_De_Estudios_Y_Progreso.md en: $CourseDir" -ForegroundColor Red
    exit 1
}

$Lineas = [System.IO.File]::ReadAllLines( $PlanPath , [System.Text.Encoding]::UTF8 )
$EmDash = [char]0x2014
$EnDash = [char]0x2013
$PatronLeccion = "^\s*-\s*\[([ ~x!])\]\s*\*\*[^*]*?([0-9]+\.[0-9]+)\*\*\s*(?:$EmDash|$EnDash|--|-)\s*(.+)$"

$Consolidadas = New-Object System.Collections.Generic.List[PSObject]
$EnCurso = New-Object System.Collections.Generic.List[PSObject]
$Reforzar = New-Object System.Collections.Generic.List[PSObject]
$Pendientes = New-Object System.Collections.Generic.List[PSObject]
$BloqueActual = "General"

foreach( $lLinea in $Lineas )
{
    if( $lLinea -match '^###\s+(.+)$' )
    {
        $BloqueActual = $Matches[1].Trim()
        continue
    }

    if( $lLinea -match $PatronLeccion )
    {
        $lMarca = $Matches[1]
        $lId = $Matches[2]
        $lResto = $Matches[3].Trim()
        $lTituloLimpio = ( $lResto -replace '\s*\*\([^)]*\)\*\s*$' , '' ).Trim()

        $lObj = [PSCustomObject]@{
            Id     = $lId
            Estado = $lMarca
            Titulo = $lTituloLimpio
            Raw    = $lResto
            Bloque = $BloqueActual
        }

        switch( $lMarca )
        {
            "x" { $Consolidadas.Add( $lObj ) }
            "~" { $EnCurso.Add( $lObj ) }
            "!" { $Reforzar.Add( $lObj ) }
            default { $Pendientes.Add( $lObj ) }
        }
    }
}

$Total = $Consolidadas.Count + $EnCurso.Count + $Reforzar.Count + $Pendientes.Count

Write-Host "==========================================================" -ForegroundColor Cyan
Write-Host " ESTADO DEL PLAN DE ESTUDIOS (PROFESOR OPENSPEC)" -ForegroundColor Cyan
Write-Host "==========================================================" -ForegroundColor Cyan
Write-Host "Total Lecciones : $Total"
Write-Host "Consolidadas [x]: $($Consolidadas.Count)" -ForegroundColor Green
Write-Host "En curso     [~]: $($EnCurso.Count)" -ForegroundColor Yellow
Write-Host "Reforzar     [!]: $($Reforzar.Count)" -ForegroundColor Magenta
Write-Host "Pendientes   [ ]: $($Pendientes.Count)"

if( $EnCurso.Count -gt 0 )
{
    Write-Host "`n--- LECCION(ES) ACTUALMENTE EN CURSO [~] ---" -ForegroundColor Yellow
    foreach( $lItem in $EnCurso )
    {
        Write-Host "  * [$($lItem.Id)] $($lItem.Raw) ($($lItem.Bloque))"
    }
}

if( $Reforzar.Count -gt 0 )
{
    Write-Host "`n--- LECCION(ES) MARCADAS PARA REFORZAR [!] ---" -ForegroundColor Magenta
    foreach( $lItem in $Reforzar )
    {
        Write-Host "  * [$($lItem.Id)] $($lItem.Raw) ($($lItem.Bloque))"
    }
}

Write-Host "`n--- SIGUIENTE LECCION RECOMENDADA ---" -ForegroundColor Cyan
if( $Reforzar.Count -gt 0 )
{
    $lSig = $Reforzar[0]
    Write-Host "  -> [PRIORIDAD REFUERZO] Leccion $($lSig.Id): $($lSig.Titulo) [$($lSig.Bloque)]"
}
elseif( $Pendientes.Count -gt 0 )
{
    $lSig = $Pendientes[0]
    Write-Host "  -> Leccion $($lSig.Id): $($lSig.Titulo) [$($lSig.Bloque)]"
}
else
{
    Write-Host "  -> Plan completado al 100%."
}

Write-Host "`n--- CANDIDATO PARA PREGUNTA DE REPASO ESPACIADO ---" -ForegroundColor Cyan
if( $Consolidadas.Count -eq 0 )
{
    Write-Host "  -> Ninguno todavia (0 lecciones consolidadas; omite la pregunta de repaso espaciado)."
}
elseif( $Consolidadas.Count -eq 1 )
{
    Write-Host "  -> Leccion $($Consolidadas[0].Id): $($Consolidadas[0].Titulo)"
}
else
{
    $lPoolCount = $Consolidadas.Count - 1
    $lIndex = ( Get-Date ).DayOfYear % $lPoolCount
    $lCand = $Consolidadas[$lIndex]
    Write-Host "  -> Leccion $($lCand.Id): $($lCand.Titulo)"
}

$ApuntesDir = Join-Path $CourseDir "Apuntes"
Write-Host "`n--- CATALOGO DE WIKILINKS EXISTENTES EN Apuntes/ ---" -ForegroundColor Cyan
if( Test-Path $ApuntesDir )
{
    $Notas = Get-ChildItem -Path $ApuntesDir -Filter "*.md" -Recurse -File | Sort-Object FullName
    if( $Notas.Count -eq 0 )
    {
        Write-Host "  (Biblioteca Apuntes/ vacia todavia)"
    }
    else
    {
        foreach( $lNota in $Notas )
        {
            $lRelFolder = $lNota.DirectoryName.Substring( $ApuntesDir.Length ).TrimStart( '\' , '/' )
            Write-Host "  * [[$($lNota.BaseName)]]  ($lRelFolder)"
        }
    }
}

$ClasesDir = Join-Path $CourseDir "Clases"
if( Test-Path $ClasesDir )
{
    $Cuadernos = Get-ChildItem -Path $ClasesDir -Filter "Clase_*.md" -File | Sort-Object Name
    if( $Cuadernos.Count -gt 0 )
    {
        Write-Host "`n--- CUADERNOS EN Clases/ ---" -ForegroundColor Cyan
        foreach( $lCuad in $Cuadernos )
        {
            Write-Host "  * $($lCuad.Name)"
        }
    }
}
