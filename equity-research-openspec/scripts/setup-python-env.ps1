param
(
    [switch]$ForceReinstall
)

$ErrorActionPreference = "Stop"

$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$VenvDir = Join-Path $ScriptDir ".venv"
$ReqFile = Join-Path $ScriptDir "requirements.txt"

Write-Host "==========================================================" -ForegroundColor Cyan
Write-Host " CONFIGURACION ENTORNO PYTHON — EQUITY RESEARCH OPENSPEC" -ForegroundColor Cyan
Write-Host "==========================================================" -ForegroundColor Cyan

# Detectar ejecutable real de Python (evitando el alias vacio de WindowsApps)
$PythonCmd = $null
$Candidatos = @( "py" , "python" , "python3" )

foreach( $lCand in $Candidatos )
{
    $lCmd = Get-Command $lCand -ErrorAction SilentlyContinue
    if( $null -eq $lCmd ){ continue }
    if( $lCmd.Source -like "*WindowsApps*" ){ continue }

    try
    {
        $lVer = & $lCmd.Source --version 2>&1
        if( $LASTEXITCODE -eq 0 -and $lVer -match 'Python\s+3\.' )
        {
            $PythonCmd = $lCmd.Source
            Write-Host "[OK] Python detectado: $lVer ($PythonCmd)" -ForegroundColor Green
            break
        }
    }
    catch { }
}

if( $null -eq $PythonCmd )
{
    Write-Host "[ERROR] No se encontro una instalacion real de Python 3 en el sistema." -ForegroundColor Red
    Write-Host "Instala Python 3.12 ejecutando en PowerShell:" -ForegroundColor Yellow
    Write-Host "  winget install Python.Python.3.12" -ForegroundColor White
    Write-Host "Despues cierra/reabre la terminal y vuelve a ejecutar este script." -ForegroundColor Yellow
    exit 1
}

if( $ForceReinstall -and ( Test-Path $VenvDir ) )
{
    Write-Host "[INFO] Eliminando entorno virtual previo..." -ForegroundColor Yellow
    Remove-Item -Path $VenvDir -Recurse -Force
}

if( -not ( Test-Path $VenvDir ) )
{
    Write-Host "[INFO] Creando entorno virtual en: $VenvDir" -ForegroundColor Cyan
    & $PythonCmd -m venv $VenvDir
    if( $LASTEXITCODE -ne 0 ){ throw "Fallo al crear el entorno virtual." }
}

$VenvPython = Join-Path $VenvDir "Scripts\python.exe"
$VenvPip = Join-Path $VenvDir "Scripts\pip.exe"

Write-Host "[INFO] Actualizando pip e instalando dependencias desde requirements.txt..." -ForegroundColor Cyan
& $VenvPython -m pip install --upgrade pip
& $VenvPip install -r $ReqFile
if( $LASTEXITCODE -ne 0 ){ throw "Fallo al instalar dependencias de requirements.txt." }

Write-Host "`n[OK] Entorno Python listo." -ForegroundColor Green
Write-Host "Ejecutable Python del venv: $VenvPython" -ForegroundColor White
exit 0
