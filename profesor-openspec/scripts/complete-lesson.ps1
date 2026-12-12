param
(
    [Parameter( Mandatory = $true )]
    [string]$CourseDir,

    [Parameter( Mandatory = $true )]
    [string]$LessonId,

    [Parameter( Mandatory = $false )]
    [string]$NotesCreated = "",

    [Parameter( Mandatory = $false )]
    [ValidateSet( "consolidado" , "reforzar" )]
    [string]$Status = "consolidado"
)

$ErrorActionPreference = "Stop"
$Utf8NoBom = New-Object System.Text.UTF8Encoding( $false )
$FechaHoy = ( Get-Date ).ToString( "yyyy-MM-dd" )
$PlanPath = Join-Path $CourseDir "00_Plan_De_Estudios_Y_Progreso.md"

if( -not ( Test-Path $PlanPath ) )
{
    Write-Host "[ERROR] No existe $PlanPath" -ForegroundColor Red
    exit 1
}

$Marca = if( $Status -eq "consolidado" ){ "x" } else { "!" }
$Etiqueta = if( $Status -eq "consolidado" ){ "Consolidada $FechaHoy" } else { "Reforzar $FechaHoy" }

$NotasFormateadas = ""
if( -not [string]::IsNullOrWhiteSpace( $NotesCreated ) )
{
    $ListaLinks = New-Object System.Collections.Generic.List[string]
    foreach( $lItem in $NotesCreated.Split( ',' ) )
    {
        $lTrim = $lItem.Trim()
        if( $lTrim ){ $ListaLinks.Add( "[[$lTrim]]" ) }
    }
    if( $ListaLinks.Count -gt 0 )
    {
        $NotasFormateadas = " | Apuntes: " + ( $ListaLinks -join ", " )
    }
}

$Lineas = [System.IO.File]::ReadAllLines( $PlanPath , [System.Text.Encoding]::UTF8 )
$EmDash = [char]0x2014
$EnDash = [char]0x2013
$EscapedId = [regex]::Escape( $LessonId.Trim() )
$PatronTarget = "^(\s*-\s*)\[[ ~x!]\](\s*\*\*[^*]*?$EscapedId\*\*\s*(?:$EmDash|$EnDash|--|-)\s*)(.+)$"

$Encontrado = $false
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
        $lTituloLimpio = ( $lResto -replace '\s*\*\([^)]*\)\*\s*$' , '' ).Trim()
        $Lineas[$i] = "${lPrefijo}[${Marca}]${lMedio}${lTituloLimpio} *(${Etiqueta}${NotasFormateadas})*"
        $Encontrado = $true
    }
}

if( -not $Encontrado )
{
    Write-Host "[ERROR] No se encontro la Leccion $LessonId en 00_Plan_De_Estudios_Y_Progreso.md" -ForegroundColor Red
    exit 1
}

[System.IO.File]::WriteAllLines( $PlanPath , $Lineas , $Utf8NoBom )

# Actualizar frontmatter del cuaderno correspondiente si existe y limpiar temporales _scout_
$ClasesDir = Join-Path $CourseDir "Clases"
if( Test-Path $ClasesDir )
{
    $IdParts = $LessonId.Trim().Split( '.' )
    $PaddedPrefix = if( $IdParts.Count -ge 2 ){ "Clase_{0:D2}_{1}_*" -f [int]$IdParts[0], $IdParts[1] } else { "Clase_$($LessonId.Trim())_*" }
    $Cuadernos = Get-ChildItem -Path $ClasesDir -Filter $PaddedPrefix -File
    foreach( $lCuad in $Cuadernos )
    {
        $lTexto = [System.IO.File]::ReadAllText( $lCuad.FullName , [System.Text.Encoding]::UTF8 )
        $lNuevoEstado = if( $Status -eq "consolidado" ){ "consolidada" } else { "reforzar" }
        $lTexto = $lTexto -replace '(?m)^estado_clase:\s*\S+' , "estado_clase: $lNuevoEstado"
        [System.IO.File]::WriteAllText( $lCuad.FullName , $lTexto , $Utf8NoBom )
    }

    Get-ChildItem -Path $ClasesDir -Filter "_scout_*" -File -ErrorAction SilentlyContinue | Remove-Item -Force
}

Write-Host "[OK] Leccion $LessonId actualizada a [$Marca] en 00_Plan_De_Estudios_Y_Progreso.md" -ForegroundColor Green
