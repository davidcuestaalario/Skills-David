param
(
    [Parameter( Mandatory = $true )]
    [string]$CourseDir,

    [Parameter( Mandatory = $false )]
    [int]$MaxAtomicLines = 90
)

$ErrorActionPreference = "Stop"
$Errores = New-Object System.Collections.Generic.List[string]
$Advertencias = New-Object System.Collections.Generic.List[string]

Write-Host "==========================================================" -ForegroundColor Cyan
Write-Host " AUDITORIA DETERMINISTA DE BOVEDA (PROFESOR OPENSPEC)" -ForegroundColor Cyan
Write-Host " Directorio: $CourseDir" -ForegroundColor Cyan
Write-Host "==========================================================" -ForegroundColor Cyan

if( -not ( Test-Path $CourseDir ) )
{
    Write-Host "[ERROR FATAL] No existe el directorio del curso: $CourseDir" -ForegroundColor Red
    exit 1
}

# Patrones de sanitizacion para evitar fugas corporativas accidentales en GitHub
$PatronesCorporativosProhibidos = @(
    '\bmercadona\b',
    '\bsnfram-\d+\b',
    '\bsecmng\b',
    '\bsecmeng\b',
    '\bdicfw\b',
    '\bbusintranet\d*\b',
    '\bmerca_repo\w*\b',
    '\bpepito\s+palote\b'
)

$TodosMd = Get-ChildItem -Path $CourseDir -Filter "*.md" -Recurse -File | Where-Object {
    $_.FullName -notmatch '[\\/]Labs[\\/]' -and $_.Name -notmatch '^_scout_'
}

$NombresNotasExistentes = @{}
foreach( $lDoc in $TodosMd )
{
    $NombresNotasExistentes[$lDoc.BaseName.ToLowerInvariant()] = $true
}
$BaseFile = Join-Path $CourseDir "Tablero_Conocimientos.base"
if( Test-Path $BaseFile )
{
    $NombresNotasExistentes["tablero_conocimientos.base"] = $true
    $NombresNotasExistentes["tablero_conocimientos"] = $true
}

foreach( $lDoc in $TodosMd )
{
    $lRelPath = $lDoc.FullName.Substring( $CourseDir.Length ).TrimStart( '\' , '/' )
    $lContenido = [System.IO.File]::ReadAllText( $lDoc.FullName , [System.Text.Encoding]::UTF8 )
    $lLineas = [System.IO.File]::ReadAllLines( $lDoc.FullName , [System.Text.Encoding]::UTF8 )

    # 1. Marcadores de plantilla y contratos OpenSpec filtrados
    if( $lContenido -match '\{\{[A-Z0-9_]+\}\}' )
    {
        $Errores.Add( "[$lRelPath] Contiene marcadores de plantilla sin rellenar: $($Matches[0])" )
    }
    if( $lContenido -match '\[OPENSPEC_STATUS' )
    {
        $Errores.Add( "[$lRelPath] Contiene etiqueta interna [OPENSPEC_STATUS filtrada dentro del archivo Markdown." )
    }

    # 2. Detector de fugas corporativas (Sanitizacion GitHub)
    foreach( $lPatronCorp in $PatronesCorporativosProhibidos )
    {
        if( $lContenido -imatch $lPatronCorp )
        {
            $Errores.Add( "[$lRelPath] FUGA CORPORATIVA DETECTADA (coincide con '$lPatronCorp'). Sanitiza a identificadores genericos (com.empresa.fwk, FWK-Spring, FWK-JEE, INC-001)." )
        }
    }

    # 3. Validacion de pipes sin escapar en [[wikilinks|alias]] dentro de tablas Markdown
    for( $idx = 0; $idx -lt $lLineas.Count; $idx++ )
    {
        $lRow = $lLineas[$idx]
        if( $lRow -match '^\s*\|.*\|\s*$' )
        {
            if( $lRow -match '\[\[[^\]\\|]+\|' )
            {
                $lNumLinea = $idx + 1
                $Errores.Add( "[$lRelPath : L$lNumLinea] Wikilink con alias sin escapar dentro de tabla Markdown. Usa [[Nota\|Alias]] en lugar de [[Nota|Alias]]." )
            }
        }
    }

    # 4. Reglas especificas de Biblioteca Limpia (Apuntes/)
    if( $lRelPath -match '^Apuntes[\\/]' )
    {
        if( $lLineas.Count -gt $MaxAtomicLines )
        {
            $Errores.Add( "[$lRelPath] VIOLACION ANTI-TOCHACO: Tiene $($lLineas.Count) lineas (maximo permitido: $MaxAtomicLines). Divide el concepto en micro-notas atomicas o condensa." )
        }
        elseif( $lLineas.Count -gt ( $MaxAtomicLines - 5 ) )
        {
            $Advertencias.Add( "[$lRelPath] Cerca del limite anti-tochaco ($($lLineas.Count)/$MaxAtomicLines lineas)." )
        }

        if( $lContenido -notmatch '(?s)\A---\r?\n.*?\r?\n---' )
        {
            $Errores.Add( "[$lRelPath] Falta bloque de propiedades YAML frontmatter al inicio del apunte." )
        }
        else
        {
            foreach( $lProp in @( "tipo:\s*apunte" , "bloque:\s*\S+" , "estado:\s*\S+" , "nivel:\s*\S+" , "fwk:" ) )
            {
                if( $lContenido -notmatch "(?m)^$lProp" )
                {
                    $Errores.Add( "[$lRelPath] Falta propiedad obligatoria en frontmatter YAML: $lProp" )
                }
            }
        }

        # Verificar wikilinks internos desde Apuntes/
        $lMatches = [regex]::Matches( $lContenido , '\[\[([^\]|#\\]+)' )
        foreach( $m in $lMatches )
        {
            $lTarget = $m.Groups[1].Value.Trim().ToLowerInvariant()
            if( $lTarget -and ( -not $NombresNotasExistentes.ContainsKey( $lTarget ) ) )
            {
                $Advertencias.Add( "[$lRelPath] Wikilink pendiente/huerfano: [[$($m.Groups[1].Value.Trim())]] (aun no existe fichero con ese nombre)." )
            }
        }
    }
}

Write-Host "`nArchivos auditados: $($TodosMd.Count)"
if( $Advertencias.Count -gt 0 )
{
    Write-Host "`n--- ADVERTENCIAS ($($Advertencias.Count)) ---" -ForegroundColor Yellow
    foreach( $lAdv in $Advertencias )
    {
        Write-Host "  [WARN] $lAdv" -ForegroundColor Yellow
    }
}

if( $Errores.Count -gt 0 )
{
    Write-Host "`n--- ERRORES CRITICOS ($($Errores.Count)) ---" -ForegroundColor Red
    foreach( $lErr in $Errores )
    {
        Write-Host "  [ERR]  $lErr" -ForegroundColor Red
    }
    exit 1
}

Write-Host "`n[AUDITORIA SUPERADA] 0 errores criticos. Boveda limpia, atomica y sanitizada para GitHub." -ForegroundColor Green
exit 0
