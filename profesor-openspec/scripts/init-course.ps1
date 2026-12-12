param
(
    [Parameter( Mandatory = $true )]
    [string]$CourseDir,

    [Parameter( Mandatory = $false )]
    [string]$CourseTitle = "Java Backend Enterprise (Spring & JEE)"
)

$ErrorActionPreference = "Stop"
$Utf8NoBom = New-Object System.Text.UTF8Encoding( $false )
$FechaHoy = ( Get-Date ).ToString( "yyyy-MM-dd" )
$SkillRoot = Split-Path -Parent $PSScriptRoot
$ResourcesDir = Join-Path $SkillRoot "resources"

Write-Host "==========================================================" -ForegroundColor Cyan
Write-Host " INICIALIZADOR DE CURSO PROFESOR OPENSPEC" -ForegroundColor Cyan
Write-Host " Destino: $CourseDir" -ForegroundColor Cyan
Write-Host "==========================================================" -ForegroundColor Cyan

$Subcarpetas = @(
    "Apuntes",
    "Apuntes/01_Configuracion_Y_Despliegues",
    "Apuntes/02_Seguridad",
    "Apuntes/03_Core_Spring_Vs_JEE",
    "Apuntes/04_REST_Y_SOAP",
    "Apuntes/05_Kafka_Y_Eventos",
    "Apuntes/06_Debugging_Y_Testing",
    "Clases",
    "PostMortems",
    "Labs"
)

if( -not ( Test-Path $CourseDir ) )
{
    New-Item -ItemType Directory -Path $CourseDir -Force | Out-Null
}

foreach( $lSub in $Subcarpetas )
{
    $lPath = Join-Path $CourseDir $lSub
    if( -not ( Test-Path $lPath ) )
    {
        New-Item -ItemType Directory -Path $lPath -Force | Out-Null
        Write-Host "[CREADO] Directorio: $lSub" -ForegroundColor Green
    }
}

$PlanPath = Join-Path $CourseDir "00_Plan_De_Estudios_Y_Progreso.md"
if( -not ( Test-Path $PlanPath ) )
{
    $lTpl = [System.IO.File]::ReadAllText( ( Join-Path $ResourcesDir "template-study-plan.md" ) , [System.Text.Encoding]::UTF8 )
    $lTpl = $lTpl.Replace( "{{TITULO_CURSO}}" , $CourseTitle ).Replace( "{{FECHA}}" , $FechaHoy )
    [System.IO.File]::WriteAllText( $PlanPath , $lTpl , $Utf8NoBom )
    Write-Host "[CREADO] 00_Plan_De_Estudios_Y_Progreso.md" -ForegroundColor Green
}

$MapaPath = Join-Path $CourseDir "01_Mapa_Arquitectonico_Sanitizado.md"
if( -not ( Test-Path $MapaPath ) )
{
    $lTplMapa = [System.IO.File]::ReadAllText( ( Join-Path $ResourcesDir "template-arch-map.md" ) , [System.Text.Encoding]::UTF8 )
    $lTplMapa = $lTplMapa.Replace( "{{TITULO_CURSO}}" , $CourseTitle ).Replace( "{{FECHA}}" , $FechaHoy )
    [System.IO.File]::WriteAllText( $MapaPath , $lTplMapa , $Utf8NoBom )
    Write-Host "[CREADO] 01_Mapa_Arquitectonico_Sanitizado.md" -ForegroundColor Green
}

$BasePath = Join-Path $CourseDir "Tablero_Conocimientos.base"
if( -not ( Test-Path $BasePath ) )
{
    $lBaseYaml = @"
filters:
  and:
    - 'file.ext == "md"'
    - 'file.folder.startsWith(this.file.folder)'

properties:
  note.bloque:
    displayName: "Bloque"
  note.nivel:
    displayName: "Nivel"
  note.estado:
    displayName: "Estado"
  note.fwk:
    displayName: "Frameworks"
  note.leccion_origen:
    displayName: "Leccion Origen"
  note.actualizado:
    displayName: "Actualizado"
  note.leccion_id:
    displayName: "ID"
  note.estado_clase:
    displayName: "Estado Clase"

views:
  - type: table
    name: "Biblioteca de Apuntes"
    filters:
      and:
        - 'tipo == "apunte"'
    groupBy:
      property: bloque
      direction: ASC
    sort:
      - property: bloque
        direction: ASC
      - property: file.name
        direction: ASC
    order:
      - file.name
      - bloque
      - nivel
      - fwk
      - estado
      - leccion_origen
      - actualizado

  - type: kanban
    name: "Mapa por Bloques"
    filters:
      and:
        - 'tipo == "apunte"'
    groupBy:
      property: note.bloque
      direction: ASC
    groupOrder:
      - 01-configuracion
      - 02-seguridad
      - 03-core-spring-jee
      - 04-rest-soap
      - 05-kafka
      - 06-debugging-testing
    order:
      - file.name
      - nivel
      - fwk

  - type: table
    name: "Cuadernos de Clase"
    filters:
      and:
        - 'tipo == "cuaderno-clase"'
    sort:
      - property: leccion_id
        direction: ASC
    order:
      - file.name
      - leccion_id
      - estado_clase
      - fecha_inicio

  - type: table
    name: "Post-Mortems SOS"
    filters:
      and:
        - 'tipo == "postmortem"'
    sort:
      - property: fecha
        direction: DESC
    order:
      - file.name
      - bloque
      - fwk
      - fecha
"@
    [System.IO.File]::WriteAllText( $BasePath , $lBaseYaml , $Utf8NoBom )
    Write-Host "[CREADO] Tablero_Conocimientos.base" -ForegroundColor Green
}

Write-Host "[OK] Curso inicializado correctamente." -ForegroundColor Cyan
